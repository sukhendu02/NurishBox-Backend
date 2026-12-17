import assert from 'node:assert/strict'
import { test } from 'node:test'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { default: Notification } = await import('../../../src/models/notification.js')
const { createNotification } = await import('../../../src/modules/notifications/service/notification.service.js')

const eventId = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
const recipientId = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'
const orderId = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc'

test('creates a user inbox item from the catalog and stores only safe target data', async t => {
  const transaction = { id: 'transaction-1' }
  const saved = { id: 'notification-1' }
  t.mock.method(Notification, 'findOrCreate', async options => {
    assert.deepEqual(options.where, { eventId, audience: 'USER', recipientId })
    assert.equal(options.transaction, transaction)
    assert.deepEqual(options.defaults, {
      eventType: 'CUSTOMER_ORDER_DELIVERED',
      title: 'Order delivered',
      body: 'Your order has been delivered.',
      data: { orderId, target: { resource: 'ORDER', id: orderId } },
    })
    return [saved, true]
  })

  const result = await createNotification({
    eventId, eventType: 'CUSTOMER_ORDER_DELIVERED', recipientId,
    payload: { orderId, customerPhone: '9000000000', title: 'untrusted text' },
  }, { transaction })
  assert.deepEqual(result, { notification: saved, created: true })
})

test('a retry returns the existing cleared notification', async t => {
  const saved = { id: 'notification-1', clearedAt: new Date() }
  t.mock.method(Notification, 'findOrCreate', async () => [saved, false])
  const result = await createNotification({
    eventId, eventType: 'KITCHEN_ORDER_PLACED', recipientId, payload: { orderId },
  })
  assert.equal(result.notification, saved)
  assert.equal(result.created, false)
})

test('rejects driver events, unknown events, and missing target IDs before a database write', async t => {
  const write = t.mock.method(Notification, 'findOrCreate', async () => assert.fail('unexpected database write'))
  for (const eventType of ['NEW_ORDER', 'ORDER_ASSIGNED', '__proto__']) {
    await assert.rejects(createNotification({ eventId, eventType, recipientId, payload: { orderId } }), TypeError)
  }
  await assert.rejects(createNotification({
    eventId, eventType: 'CUSTOMER_ORDER_PLACED', recipientId, payload: {},
  }), TypeError)
  assert.equal(write.mock.callCount(), 0)
})
