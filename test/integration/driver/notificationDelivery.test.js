import 'dotenv/config'
import assert from 'node:assert/strict'
import { randomUUID } from 'node:crypto'
import { test } from 'node:test'
import { sequelize } from '../../../src/Config/database.js'
import Driver from '../../../src/models/driver.js'
import NotificationOutbox from '../../../src/models/notificationOutbox.js'
import NotificationPushAttempt from '../../../src/models/notificationPushAttempt.js'
import DriverNotification from '../../../src/models/driverNotification.js'
import { recordNotificationEvent } from '../../../src/driverModule/notification/outbox/notificationOutbox.service.js'
import { relayNotificationOutboxBatch } from '../../../src/driverModule/notification/outbox/notificationOutbox.relay.js'
import { processNotificationEvent } from '../../../src/driverModule/notification/worker/processNotificationEvent.js'
import { startNotificationWorker } from '../../../workers/notification.worker.js'
import { QUEUE_NAMES, getQueue, closeQueues } from '../../../src/insfrastrucure/bullmq/index.js'

async function waitForCompletion(job) {
  const deadline = Date.now() + 15_000
  while (Date.now() < deadline) {
    const state = await job.getState()
    if (state === 'completed') return
    if (state === 'failed') throw new Error('Notification job failed')
    await new Promise(resolve => setTimeout(resolve, 50))
  }
  throw new Error('Notification job timed out')
}

test('outbox retries publishing and worker keeps a cleared inbox item cleared on replay', async () => {
  const priorPush = process.env.PUSH_ENABLED
  process.env.PUSH_ENABLED = 'false'
  const driverId = randomUUID()
  let eventId = randomUUID()
  const mobile = `9${Math.floor(Math.random() * 1_000_000_000).toString().padStart(9, '0')}`
  let handle
  let job
  let leasedEventId
  let sentEventId
  let invalidEventId
  let retryEventId
  let racedEventId
  try {
    await sequelize.authenticate()
    await Driver.create({ id: driverId, name: 'Notification test', mobile })
    await sequelize.transaction(async transaction => {
      await recordNotificationEvent({
        eventType: 'ORDER_CANCELLED',
        payload: { driverId, orderId: randomUUID() },
        dedupeKey: `notification-test-${eventId}`,
      }, { transaction }).then(row => { eventId = row.id })
    })

    const failed = await relayNotificationOutboxBatch({ onlyEventId: eventId, enqueue: async () => { throw new Error('Redis unavailable') } })
    assert.equal(failed.failed, 1)
    let event = await NotificationOutbox.findByPk(eventId)
    assert.equal(event.status, 'PENDING')
    assert.equal(event.attempts, 1)

    await event.update({ nextAttemptAt: new Date(Date.now() - 1000) })
    handle = await startNotificationWorker()
    const published = await relayNotificationOutboxBatch({ onlyEventId: eventId })
    assert.equal(published.published, 1)
    const queue = await getQueue(QUEUE_NAMES.notification)
    job = await queue.getJob(eventId)
    assert.ok(job)
    await waitForCompletion(job)

    event = await NotificationOutbox.findByPk(eventId)
    assert.equal(event.status, 'PUBLISHED')
    const attempt = await NotificationPushAttempt.findOne({ where: { eventId, driverId } })
    assert.equal(attempt.status, 'SUPPRESSED')
    assert.ok(attempt.inboxCreatedAt)
    assert.equal(await DriverNotification.count({ where: { driverId, eventId } }), 1)

    await DriverNotification.destroy({ where: { driverId } })
    const replay = await processNotificationEvent({ eventId })
    assert.equal(replay.inboxCreated, 0)
    assert.equal(await DriverNotification.count({ where: { driverId, eventId } }), 0)

    // A relay that died after claiming a row leaves an expired lease to recover.
    leasedEventId = randomUUID()
    await NotificationOutbox.create({
      id: leasedEventId, eventType: 'ORDER_CANCELLED', payload: { driverId },
      dedupeKey: `notification-lease-test-${leasedEventId}`,
      status: 'PROCESSING', attempts: 1,
      leaseOwner: 'stopped-relay', leaseUntil: new Date(Date.now() - 1000),
    })
    let enqueued = 0
    const recovered = await relayNotificationOutboxBatch({
      onlyEventId: leasedEventId,
      enqueue: async () => { enqueued++ },
    })
    assert.equal(recovered.published, 1)
    assert.equal(enqueued, 1)
    const recoveredEvent = await NotificationOutbox.findByPk(leasedEventId)
    assert.equal(recoveredEvent.status, 'PUBLISHED')
    assert.equal(recoveredEvent.attempts, 2)
    assert.equal(recoveredEvent.leaseOwner, null)

    // Exercise the enabled sender with an injected transport; no network send occurs.
    process.env.PUSH_ENABLED = 'true'
    await Driver.update({ status: 'ACTIVE', sessionVersion: 2,
      fcmToken: 'fake-current-session-token', fcmSessionVersion: 2 }, { where: { id: driverId } })
    sentEventId = randomUUID()
    await NotificationOutbox.create({ id: sentEventId, eventType: 'ORDER_ASSIGNED',
      payload: { driverId, orderId: randomUUID() }, dedupeKey: `notification-send-test-${sentEventId}` })
    let sends = 0
    await processNotificationEvent({ eventId: sentEventId }, { send: async message => {
      sends++
      assert.equal(message.token, 'fake-current-session-token')
      assert.equal(message.channelId, 'updates')
      assert.equal(message.priority, 'normal')
      assert.equal(message.data.eventId, sentEventId)
      assert.ok(message.data.notificationId)
      return 'mock-fcm-message-id'
    } })
    await processNotificationEvent({ eventId: sentEventId }, { send: async () => assert.fail('sent event must not replay') })
    assert.equal(sends, 1)
    assert.equal((await NotificationPushAttempt.findOne({ where: { eventId: sentEventId, driverId } })).status, 'SENT')
    assert.equal(await DriverNotification.count({ where: { eventId: sentEventId, driverId } }), 1)

    invalidEventId = randomUUID()
    await NotificationOutbox.create({ id: invalidEventId, eventType: 'DOCUMENT_REJECTED',
      payload: { driverId }, dedupeKey: `notification-invalid-token-test-${invalidEventId}` })
    await processNotificationEvent({ eventId: invalidEventId }, { send: async () => {
      throw Object.assign(new Error('invalid token'), { code: 'messaging/registration-token-not-registered' })
    } })
    assert.equal((await NotificationPushAttempt.findOne({ where: { eventId: invalidEventId, driverId } })).status, 'FAILED')
    assert.equal((await Driver.findByPk(driverId)).fcmToken, null)
    assert.equal(await DriverNotification.count({ where: { eventId: invalidEventId, driverId } }), 1)

    await Driver.update({ fcmToken: 'fake-current-session-token-2', fcmSessionVersion: 2 }, { where: { id: driverId } })
    retryEventId = randomUUID()
    await NotificationOutbox.create({ id: retryEventId, eventType: 'ORDER_ASSIGNED',
      payload: { driverId }, dedupeKey: `notification-retry-test-${retryEventId}` })
    await assert.rejects(processNotificationEvent({ eventId: retryEventId }, { send: async () => {
      throw Object.assign(new Error('server unavailable'), { code: 'messaging/server-unavailable' })
    } }), { code: 'messaging/server-unavailable' })
    const retryAttempt = await NotificationPushAttempt.findOne({ where: { eventId: retryEventId, driverId } })
    assert.equal(retryAttempt.status, 'RETRYABLE')
    assert.equal(await DriverNotification.count({ where: { eventId: retryEventId, driverId } }), 1)
    await retryAttempt.update({ nextAttemptAt: new Date(Date.now() - 1000) })
    await processNotificationEvent({ eventId: retryEventId }, { send: async () => 'mock-fcm-message-id' })
    assert.equal((await NotificationPushAttempt.findByPk(retryAttempt.id)).status, 'SENT')
    assert.equal(await DriverNotification.count({ where: { eventId: retryEventId, driverId } }), 1)

    racedEventId = randomUUID()
    await NotificationOutbox.create({ id: racedEventId, eventType: 'ORDER_ASSIGNED',
      payload: { driverId }, dedupeKey: `notification-token-race-test-${racedEventId}` })
    await processNotificationEvent({ eventId: racedEventId }, { send: async () => {
      await Driver.update({ fcmToken: 'replacement-current-session-token', fcmSessionVersion: 2 }, { where: { id: driverId } })
      throw Object.assign(new Error('old token invalid'), { code: 'messaging/registration-token-not-registered' })
    } })
    assert.equal((await Driver.findByPk(driverId)).fcmToken, 'replacement-current-session-token')
  } finally {
    if (handle) await handle.close()
    if (job) { try { await job.remove() } catch { /* Preserve original failure. */ } }
    await NotificationPushAttempt.destroy({ where: { eventId } })
    await DriverNotification.destroy({ where: { eventId } })
    await NotificationOutbox.destroy({ where: { id: eventId } })
    if (leasedEventId) await NotificationOutbox.destroy({ where: { id: leasedEventId } })
    for (const id of [sentEventId, invalidEventId, retryEventId, racedEventId].filter(Boolean)) {
      await NotificationPushAttempt.destroy({ where: { eventId: id } })
      await DriverNotification.destroy({ where: { eventId: id } })
      await NotificationOutbox.destroy({ where: { id } })
    }
    await Driver.destroy({ where: { id: driverId } })
    await closeQueues()
    await sequelize.close()
    if (priorPush === undefined) delete process.env.PUSH_ENABLED
    else process.env.PUSH_ENABLED = priorPush
  }
})
