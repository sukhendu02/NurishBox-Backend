import assert from 'node:assert/strict'
import { test } from 'node:test'
import { Op } from 'sequelize'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { default: DriverNotification } = await import('../../../src/models/driverNotification.js')
const { listDriverNotifications, markNotificationsRead, clearDriverNotifications } = await import('../../../src/driverModule/notification/service/index.js')

const driverId = '11111111-1111-4111-8111-111111111111'
const firstId = 'ffffffff-ffff-4fff-8fff-ffffffffffff'
const secondId = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
const createdAt = new Date('2026-12-12T10:00:00.000Z')
const row = id => ({ id, type: 'ORDER_CANCELLED', title: 'Order update', body: 'An order was cancelled', data: { type: 'ORDER_CANCELLED' }, readAt: null, createdAt })

test('inbox pagination keeps driver ownership and breaks timestamp ties by id', async t => {
  const find = t.mock.method(DriverNotification, 'findAll', async () => [row(firstId), row(secondId)])
  t.mock.method(DriverNotification, 'count', async () => 2)

  const page = await listDriverNotifications(driverId, { limit: '1' })
  assert.equal(page.items.length, 1)
  assert.equal(page.items[0].id, firstId)
  assert.equal(page.unreadCount, 2)
  assert.ok(page.nextCursor)
  assert.equal(find.mock.calls[0].arguments[0].where.driverId, driverId)
  assert.deepEqual(find.mock.calls[0].arguments[0].order, [['createdAt', 'DESC'], ['id', 'DESC']])

  await listDriverNotifications(driverId, { limit: '1', before: page.nextCursor })
  const where = find.mock.calls[1].arguments[0].where
  assert.equal(where.driverId, driverId)
  assert.equal(where[Op.or][0].createdAt[Op.lt], createdAt.toISOString())
  assert.equal(where[Op.or][1].createdAt, createdAt.toISOString())
  assert.equal(where[Op.or][1].id[Op.lt], firstId)
})

test('inbox rejects malformed paging and read selections before database writes', async t => {
  const find = t.mock.method(DriverNotification, 'findAll', async () => [])
  const update = t.mock.method(DriverNotification, 'update', async () => [0])
  for (const query of [{ limit: '0' }, { limit: '101' }, { limit: ['1'] }, { before: 'bad!' }]) {
    await assert.rejects(listDriverNotifications(driverId, query), { statusCode: 400 })
  }
  for (const body of [{}, { all: false }, { ids: [] }, { ids: [firstId], all: true }, { ids: ['bad'] }]) {
    await assert.rejects(markNotificationsRead(driverId, body), { statusCode: 400 })
  }
  assert.equal(find.mock.callCount(), 0)
  assert.equal(update.mock.callCount(), 0)
})

test('mark read scopes updates to unread rows for this driver and deduplicates ids', async t => {
  const update = t.mock.method(DriverNotification, 'update', async () => [1])
  t.mock.method(DriverNotification, 'count', async () => 0)
  const unread = await markNotificationsRead(driverId, { ids: [firstId, firstId] })
  assert.equal(unread, 0)
  const where = update.mock.calls[0].arguments[1].where
  assert.equal(where.driverId, driverId)
  assert.equal(where.readAt, null)
  assert.deepEqual(where.id[Op.in], [firstId])
  await markNotificationsRead(driverId, { all: true })
  assert.equal(update.mock.calls[1].arguments[1].where.id, undefined)
})

test('clear deletes only the authenticated driver inbox rows', async t => {
  const destroy = t.mock.method(DriverNotification, 'destroy', async () => 2)
  await clearDriverNotifications(driverId)
  assert.deepEqual(destroy.mock.calls[0].arguments[0], { where: { driverId } })
})
