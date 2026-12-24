import assert from 'node:assert/strict'
import { test } from 'node:test'
import { Op } from 'sequelize'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { default: Notification } = await import('../../../src/models/notification.js')
const service = await import('../../../src/modules/notifications/service/notificationInbox.service.js')
const { default: routes } = await import('../../../src/modules/notifications/routes/notificationInbox.routes.js')
const { default: customerRoutes } = await import('../../../src/modules/notifications/routes/customerNotificationInbox.routes.js')
const customer = await import('../../../src/modules/notifications/controller/customerNotificationInbox.controller.js')
const kitchenId = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
const otherKitchenId = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'
const firstId = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc'
const secondId = 'dddddddd-dddd-4ddd-8ddd-dddddddddddd'
const createdAt = new Date('2026-12-16T10:00:00.000Z')

const row = id => ({
  id, eventType: 'KITCHEN_ORDER_PLACED', title: 'New order', body: 'A new order is ready to review.',
  data: { orderId: firstId }, readAt: null, createdAt,
})

test('kitchen inbox routes require kitchen authentication', () => {
  for (const path of ['/', '/unread-count', '/:id/read']) {
    const route = routes.stack.find(layer => layer.route?.path === path)?.route
    assert.ok(route)
    assert.equal(route.stack[0].handle.name, 'kitchenAuth')
  }
})

test('list scopes pages and unread count to the authenticated kitchen', async t => {
  const find = t.mock.method(Notification, 'findAll', async query => {
    assert.deepEqual(query.where, { audience: 'KITCHEN', recipientId: kitchenId, clearedAt: null })
    assert.deepEqual(query.order, [['createdAt', 'DESC'], ['id', 'DESC']])
    assert.equal(query.limit, 2)
    return [row(firstId), row(secondId)]
  })
  const count = t.mock.method(Notification, 'count', async query => {
    assert.deepEqual(query.where, { audience: 'KITCHEN', recipientId: kitchenId, clearedAt: null, readAt: null })
    return 4
  })
  const result = await service.listInboxNotifications('KITCHEN', kitchenId, { limit: '1' })
  assert.equal(result.items.length, 1)
  assert.equal(result.items[0].id, firstId)
  assert.equal(result.unreadCount, 4)
  assert.ok(result.nextCursor)
  assert.equal(find.mock.callCount(), 1)
  assert.equal(count.mock.callCount(), 1)

  find.mock.mockImplementation(async query => {
    assert.equal(query.where.recipientId, kitchenId)
    assert.equal(query.where[Op.or][1].id[Op.lt], firstId)
    return []
  })
  assert.equal((await service.listInboxNotifications('KITCHEN', kitchenId, { before: result.nextCursor })).items.length, 0)
})

test('mark read updates only an owned visible notification and is safe to repeat', async t => {
  const saved = { ...row(firstId), readAt: null }
  const update = t.mock.method(Notification, 'update', async (values, options) => {
    assert.deepEqual(options.where, {
      audience: 'KITCHEN', recipientId: kitchenId, clearedAt: null, id: firstId, readAt: null,
    })
    saved.readAt ||= values.readAt
    return [1]
  })
  t.mock.method(Notification, 'findOne', async query => {
    assert.equal(query.where.recipientId, kitchenId)
    return saved
  })
  const first = await service.markInboxNotificationRead('KITCHEN', kitchenId, firstId)
  const replay = await service.markInboxNotificationRead('KITCHEN', kitchenId, firstId)
  assert.ok(first.readAt)
  assert.equal(replay.readAt, first.readAt)
  assert.equal(update.mock.callCount(), 2)
})

test('foreign notifications return 404 and bad IDs or cursors make no writes', async t => {
  const update = t.mock.method(Notification, 'update', async (_values, options) => {
    assert.equal(options.where.recipientId, otherKitchenId)
    return [0]
  })
  t.mock.method(Notification, 'findOne', async () => null)
  await assert.rejects(service.markInboxNotificationRead('KITCHEN', otherKitchenId, firstId), { statusCode: 404 })
  await assert.rejects(service.markInboxNotificationRead('KITCHEN', kitchenId, 'bad'), { statusCode: 400 })
  await assert.rejects(service.listInboxNotifications('KITCHEN', kitchenId, { before: 'bad' }), { statusCode: 400 })
  await assert.rejects(service.listInboxNotifications('KITCHEN', kitchenId, { limit: '101' }), { statusCode: 400 })
  assert.equal(update.mock.callCount(), 1)
})

const response = () => ({
  status(code) { assert.equal(code, 200); return this },
  json(body) { this.body = body },
})
const customerScope = { audience: 'USER', recipientId: kitchenId, clearedAt: null }

test('customer inbox routes require customer authentication', () => {
  for (const path of ['/', '/unread-count', '/:id/read', '/read-all']) {
    const route = customerRoutes.stack.find(layer => layer.route?.path === path)?.route
    assert.ok(route)
    assert.equal(route.stack[0].handle.name, 'authenticate')
  }
})

test('customer listing and count are scoped to the signed-in user and support unread filtering', async t => {
  t.mock.method(Notification, 'findAll', async query => {
    assert.deepEqual(query.where, { ...customerScope, readAt: null })
    return [{ ...row(firstId), eventType: 'CUSTOMER_ORDER_PLACED' }]
  })
  t.mock.method(Notification, 'count', async query => {
    assert.deepEqual(query.where, { ...customerScope, readAt: null })
    return 3
  })
  const req = { user: { id: kitchenId }, query: { unreadOnly: 'true', userId: otherKitchenId } }
  const list = response()
  await customer.listCustomerNotifications(req, list)
  assert.equal(list.body.items[0].eventType, 'CUSTOMER_ORDER_PLACED')
  assert.equal(list.body.unreadCount, 3)
  const count = response()
  await customer.getCustomerUnreadCount(req, count)
  assert.deepEqual(count.body, { success: true, unreadCount: 3 })
  await assert.rejects(service.listInboxNotifications('USER', kitchenId, { unreadOnly: 'invalid' }), { statusCode: 400 })
})

test('customer read actions return the current count and update only their own visible inbox', async t => {
  const saved = { ...row(firstId), eventType: 'CUSTOMER_ORDER_PLACED' }
  const update = t.mock.method(Notification, 'update', async (values, options) => {
    assert.deepEqual(options.where, update.mock.callCount() === 0
      ? { ...customerScope, id: firstId, readAt: null }
      : { ...customerScope, readAt: null })
    saved.readAt ||= values.readAt
    return [1]
  })
  t.mock.method(Notification, 'findOne', async query => {
    assert.deepEqual(query.where, { ...customerScope, id: firstId })
    return saved
  })
  t.mock.method(Notification, 'count', async query => {
    assert.deepEqual(query.where, { ...customerScope, readAt: null })
    return 2
  })
  const req = { user: { id: kitchenId }, params: { id: firstId } }
  const read = response()
  await customer.markCustomerNotificationRead(req, read)
  assert.ok(read.body.notification.readAt)
  assert.equal(read.body.unreadCount, 2)
  const all = response()
  await customer.markAllCustomerNotificationsRead(req, all)
  assert.deepEqual(all.body, { success: true, updatedCount: 1, unreadCount: 2 })
  assert.equal(update.mock.callCount(), 2)
})
