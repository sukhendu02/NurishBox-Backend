import { randomUUID } from 'node:crypto'
import { sequelize } from '../../../Config/database.js'
import NotificationOutbox from '../../../models/notificationOutbox.js'
import NotificationPushAttempt from '../../../models/notificationPushAttempt.js'
import DriverNotification from '../../../models/driverNotification.js'
import { UUID } from '../service/notificationValidation.js'
import Driver from '../../../models/driver.js'
import { getCurrentFcmToken } from '../../auth/service/driverFcmToken.service.js'
import { deliverPushAttempt } from './deliverPushAttempt.js'

const TEMPLATES = Object.freeze({
  ORDER_CANCELLED: ['Order update', 'An assigned order was cancelled.'],
  ORDER_ASSIGNED: ['Order assigned', 'An order was assigned to you.'],
  ORDER_REASSIGNED: ['Order update', 'An order assignment changed.'],
  ACCOUNT_APPROVED: ['Account approved', 'Your driver account is approved.'],
  ACCOUNT_SUSPENDED: ['Account update', 'Your driver account status changed.'],
  DOCUMENT_REJECTED: ['Document update', 'A driver document needs your attention.'],
  CASH_DEPOSIT_RECORDED: ['Cash deposit update', 'A cash deposit was recorded.'],
})

function recipientsFrom(payload) {
  if (!payload || typeof payload !== 'object' || Array.isArray(payload)) throw new TypeError('Invalid notification payload')
  const ids = payload.recipients ?? (payload.driverId ? [payload.driverId] : null)
  if (!Array.isArray(ids) || !ids.length || ids.length > 100 || ids.some(id => typeof id !== 'string' || !UUID.test(id))) {
    throw new TypeError('Invalid notification recipients')
  }
  return [...new Set(ids)]
}

function safeData(event) {
  const data = { type: event.eventType, eventId: event.id }
  for (const field of ['orderId', 'deliveryId', 'documentId', 'cashDepositId']) {
    const value = event.payload[field]
    if (value === undefined) continue
    if (typeof value !== 'string' || !UUID.test(value)) throw new TypeError(`Invalid ${field}`)
    data[field] = value
  }
  return data
}

// Inbox creation and its independent dedupe marker commit together.
async function ensureInboxItem(event, driverId, data, transaction) {
  await NotificationPushAttempt.findOrCreate({
    where: { eventId: event.id, driverId },
    defaults: { status: 'PENDING' },
    transaction,
  })
  const attempt = await NotificationPushAttempt.findOne({
    where: { eventId: event.id, driverId }, transaction, lock: transaction.LOCK.UPDATE,
  })
  if (attempt.inboxCreatedAt) return { created: false, attemptId: attempt.id }

  const id = randomUUID()
  await DriverNotification.findOrCreate({
    where: { driverId, eventId: event.id },
    defaults: {
      id, type: event.eventType,
      title: TEMPLATES[event.eventType][0], body: TEMPLATES[event.eventType][1],
      data: { ...data, notificationId: id },
    },
    transaction,
  })
  await attempt.update({ inboxCreatedAt: new Date(),
    status: process.env.PUSH_ENABLED === 'true' ? 'PENDING' : 'SUPPRESSED' }, { transaction })
  return { created: true, attemptId: attempt.id }
}

async function sendPersistentAttempt(attemptId, send) {
  return deliverPushAttempt(NotificationPushAttempt, attemptId, async (attempt, transaction) => {
    const driver = await Driver.findByPk(attempt.driverId, { transaction })
    const token = getCurrentFcmToken(driver)
    if (!token || ['SUSPENDED', 'INACTIVE'].includes(driver.status)) return { outcome: 'SKIPPED' }
    const item = await DriverNotification.findOne({ where: {
      eventId: attempt.eventId, driverId: attempt.driverId,
    }, transaction })
    if (!item) return { outcome: 'SKIPPED' }
    return {
      identity: { driverId: driver.id, token, sessionVersion: driver.sessionVersion },
      message: { token, title: item.title, body: item.body, data: item.data,
        channelId: 'updates', priority: 'normal', ttlMs: 60 * 60 * 1000 },
    }
  }, { send })
}

export async function processNotificationEvent({ eventId }, { send } = {}) {
  if (typeof eventId !== 'string' || !UUID.test(eventId)) throw new TypeError('Invalid notification event ID')
  const event = await NotificationOutbox.findByPk(eventId)
  if (!event) throw new Error('Notification outbox event missing')
  if (!TEMPLATES[event.eventType]) throw new TypeError(`Unsupported notification event type: ${event.eventType}`)
  const recipients = recipientsFrom(event.payload)
  const data = safeData(event)

  const { created, attemptIds } = await sequelize.transaction(async transaction => {
    let count = 0
    const ids = []
    for (const driverId of recipients) {
      const result = await ensureInboxItem(event, driverId, data, transaction)
      if (result.created) count++
      ids.push(result.attemptId)
    }
    return { created: count, attemptIds: ids }
  })
  if (process.env.PUSH_ENABLED === 'true') {
    let firstError
    for (const attemptId of attemptIds) {
      try { await sendPersistentAttempt(attemptId, send) }
      catch (error) { firstError ??= error }
    }
    if (firstError) throw firstError
  }
  console.info(JSON.stringify({ event: 'notification_event_processed', eventType: event.eventType, recipients: recipients.length, inboxCreated: created }))
  return { recipients: recipients.length, inboxCreated: created }
}
