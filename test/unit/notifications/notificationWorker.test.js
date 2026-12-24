import assert from 'node:assert/strict'
import { test } from 'node:test'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { sequelize } = await import('../../../src/Config/database.js')
const { default: NotificationOutbox } = await import('../../../src/models/notificationOutbox.js')
const { default: Notification } = await import('../../../src/models/notification.js')
const { processWebNotificationEvent } = await import('../../../src/modules/notifications/worker/processWebNotificationEvent.js')

const eventId = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
const orderId = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'
const firstUser = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc'
const secondUser = 'dddddddd-dddd-4ddd-8ddd-dddddddddddd'

test('worker creates one inbox item per unique recipient and a replay creates none', async t => {
  t.mock.method(NotificationOutbox, 'findByPk', async () => ({
    id: eventId, eventType: 'CUSTOMER_ORDER_DELIVERED',
    payload: { orderId, recipients: [firstUser, secondUser, firstUser] },
  }))
  const transaction = { id: 'test-transaction' }
  t.mock.method(sequelize, 'transaction', async work => work(transaction))
  const seen = new Set()
  const save = t.mock.method(Notification, 'findOrCreate', async options => {
    assert.equal(options.transaction, transaction)
    assert.equal(options.where.audience, 'USER')
    assert.equal(options.defaults.eventType, 'CUSTOMER_ORDER_DELIVERED')
    assert.deepEqual(options.defaults.data, { orderId, target: { resource: 'ORDER', id: orderId } })
    const recipientId = options.where.recipientId
    const created = !seen.has(recipientId)
    seen.add(recipientId)
    return [{ id: recipientId }, created]
  })

  assert.deepEqual(await processWebNotificationEvent({ eventId }), { recipients: 2, inboxCreated: 2 })
  assert.deepEqual(await processWebNotificationEvent({ eventId }), { recipients: 2, inboxCreated: 0 })
  assert.equal(save.mock.callCount(), 4)
})

test('worker accepts a single kitchen recipient and rejects invalid recipients before writing', async t => {
  const event = { id: eventId, eventType: 'KITCHEN_ORDER_PLACED', payload: { orderId, kitchenId: firstUser } }
  t.mock.method(NotificationOutbox, 'findByPk', async () => event)
  t.mock.method(sequelize, 'transaction', async work => work({ id: 'transaction' }))
  const save = t.mock.method(Notification, 'findOrCreate', async options => {
    assert.equal(options.where.audience, 'KITCHEN')
    assert.equal(options.where.recipientId, firstUser)
    return [{ id: 'saved' }, true]
  })
  assert.deepEqual(await processWebNotificationEvent({ eventId }), { recipients: 1, inboxCreated: 1 })

  event.payload = { orderId, recipients: ['invalid-id'] }
  await assert.rejects(processWebNotificationEvent({ eventId }), TypeError)
  event.eventType = 'ORDER_ASSIGNED'
  event.payload = { orderId, driverId: firstUser }
  await assert.rejects(processWebNotificationEvent({ eventId }), TypeError)
  assert.equal(save.mock.callCount(), 1)
})
