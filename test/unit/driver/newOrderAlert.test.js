import assert from 'node:assert/strict'
import { randomUUID } from 'node:crypto'
import { test } from 'node:test'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { sequelize } = await import('../../../src/Config/database.js')
const { default: NotificationOutbox } = await import('../../../src/models/notificationOutbox.js')
const { default: DriverOrderAlert } = await import('../../../src/models/driverOrderAlert.js')
const { default: DriverKitchen } = await import('../../../src/models/driverKitchen.js')
const { default: Driver } = await import('../../../src/models/driver.js')
const { default: Delivery } = await import('../../../src/models/delivery.js')
const { default: Order } = await import('../../../src/models/order.js')
const { processNewOrderEvent } = await import('../../../src/driverModule/notification/worker/processNewOrderEvent.js')

const eventId = randomUUID()
const orderId = randomUUID()
const kitchenId = randomUUID()
const eligibleId = randomUUID()
const staleSessionId = randomUUID()
const fullId = randomUUID()

test('new order creates one temporary alert for an eligible current-session driver', async t => {
  const priorPush = process.env.PUSH_ENABLED
  process.env.PUSH_ENABLED = 'false'
  t.after(() => {
    if (priorPush === undefined) delete process.env.PUSH_ENABLED
    else process.env.PUSH_ENABLED = priorPush
  })
  const transaction = { LOCK: { UPDATE: 'UPDATE' } }
  t.mock.method(sequelize, 'transaction', async callback => callback(transaction))
  t.mock.method(NotificationOutbox, 'findByPk', async () => ({ id: eventId, eventType: 'NEW_ORDER', payload: { orderId, kitchenId } }))
  t.mock.method(Order, 'findByPk', async () => ({ id: orderId, kitchenId, status: 'CONFIRMED', confirmedAt: new Date() }))
  t.mock.method(Delivery, 'count', async () => 0)
  t.mock.method(DriverKitchen, 'findAll', async () => [eligibleId, staleSessionId, fullId].map(driverId => ({ driverId })))
  t.mock.method(Driver, 'findAll', async () => [
    { id: eligibleId, fcmToken: 'token-a', fcmSessionVersion: 2, sessionVersion: 2 },
    { id: staleSessionId, fcmToken: 'token-b', fcmSessionVersion: 1, sessionVersion: 2 },
    { id: fullId, fcmToken: 'token-c', fcmSessionVersion: 2, sessionVersion: 2 },
  ])
  t.mock.method(Delivery, 'findAll', async () => [{ driverId: fullId, activeCount: '3' }])
  let createdCalls = 0
  const create = t.mock.method(DriverOrderAlert, 'findOrCreate', async options => {
    assert.equal(options.where.orderId, orderId)
    assert.equal(options.where.driverId, eligibleId)
    assert.equal(options.defaults.status, 'SUPPRESSED')
    assert.ok(options.defaults.expiresAt > new Date())
    assert.equal(options.transaction, transaction)
    createdCalls++
    return [{}, createdCalls === 1]
  })

  const first = await processNewOrderEvent({ eventId })
  const replay = await processNewOrderEvent({ eventId })
  assert.deepEqual(first, { eligible: 1, alertsCreated: 1 })
  assert.deepEqual(replay, { eligible: 1, alertsCreated: 0 })
  assert.equal(create.mock.callCount(), 2)
})

test('new order skips expired or already accepted orders before finding drivers', async t => {
  const priorPush = process.env.PUSH_ENABLED
  process.env.PUSH_ENABLED = 'false'
  t.after(() => {
    if (priorPush === undefined) delete process.env.PUSH_ENABLED
    else process.env.PUSH_ENABLED = priorPush
  })
  t.mock.method(sequelize, 'transaction', async callback => callback({ LOCK: { UPDATE: 'UPDATE' } }))
  t.mock.method(NotificationOutbox, 'findByPk', async () => ({ id: eventId, eventType: 'NEW_ORDER', payload: { orderId, kitchenId } }))
  const order = t.mock.method(Order, 'findByPk', async () => ({ kitchenId, status: 'CONFIRMED', confirmedAt: new Date(Date.now() - 31 * 60_000) }))
  const count = t.mock.method(Delivery, 'count', async () => 1)
  const mappings = t.mock.method(DriverKitchen, 'findAll', async () => assert.fail('drivers should not be queried'))
  assert.deepEqual(await processNewOrderEvent({ eventId }), { skipped: 'ORDER_EXPIRED' })
  order.mock.restore()
  t.mock.method(Order, 'findByPk', async () => ({ kitchenId, status: 'PREPARING', confirmedAt: new Date() }))
  assert.deepEqual(await processNewOrderEvent({ eventId }), { skipped: 'ORDER_TAKEN' })
  assert.equal(count.mock.callCount(), 1)
  assert.equal(mappings.mock.callCount(), 0)
})
