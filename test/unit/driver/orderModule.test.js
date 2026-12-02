import assert from 'node:assert/strict'
import { test } from 'node:test'
import { Op } from 'sequelize'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'
process.env.DRIVER_REQUIRE_PREPARED = 'true'

const { sequelize } = await import('../../../src/Config/database.js')
const { default: Driver } = await import('../../../src/models/driver.js')
const { default: DriverKitchen } = await import('../../../src/models/driverKitchen.js')
const { default: Delivery } = await import('../../../src/models/delivery.js')
const { default: DeliveryStatusLog } = await import('../../../src/models/deliveryStatusLog.js')
const { default: Order } = await import('../../../src/models/order.js')
const { default: OrderItem } = await import('../../../src/models/orderItem.js')
const { default: Kitchen } = await import('../../../src/models/kitchen.js')
const { default: Address } = await import('../../../src/models/address.js')
const { default: Payment } = await import('../../../src/models/payment.js')
const service = await import('../../../src/driverModule/order/service/driverorder.service.js')
const { default: router } = await import('../../../src/driverModule/order/route/driverOrder.route.js')

const activeDriver = { id: 'driver-1', status: 'ACTIVE', isOnline: true }
const tx = { LOCK: { UPDATE: 'UPDATE' } }

test('driver order routes require driver authentication', () => {
  for (const [method, path] of [
    ['get', '/available'], ['get', '/active'], ['post', '/accept/:id'],
    ['get', '/:id/details'], ['post', '/:id/pickup'], ['post', '/:id/deliver'],
    ['get', '/stats'], ['get', '/history'], ['get', '/cash/summary'],
  ]) {
    const route = router.stack.find(layer => layer.route?.path === path && layer.route.methods[method])?.route
    assert.ok(route, `${method.toUpperCase()} ${path} missing`)
    assert.equal(route.stack.length, 2)
  }
})

test('available orders reject inactive drivers and invalid coordinates before querying', async t => {
  const count = t.mock.method(Delivery, 'count', async () => { throw new Error('unexpected delivery query') })
  await assert.rejects(service.listAvailableOrdersService({ ...activeDriver, status: 'SUSPENDED' }), { statusCode: 403 })
  await assert.rejects(service.listAvailableOrdersService(activeDriver, { lat: 91, lng: 77 }), { statusCode: 400 })
  await assert.rejects(service.listAvailableOrdersService(activeDriver, { lat: 23 }), { statusCode: 400 })
  await assert.rejects(service.listAvailableOrdersService(activeDriver, { sort: 'nearest' }), { statusCode: 400 })
  assert.equal(count.mock.callCount(), 0)
})

test('offline drivers see no available orders', async t => {
  t.mock.method(Delivery, 'count', async () => 1)
  const mappings = t.mock.method(DriverKitchen, 'findAll', async () => { throw new Error('unexpected kitchen query') })
  const result = await service.listAvailableOrdersService({ ...activeDriver, isOnline: false })
  assert.deepEqual(result.orders, [])
  assert.equal(result.activeCount, 1)
  assert.equal(mappings.mock.callCount(), 0)
})

test('available orders include distance and safe public order fields', async t => {
  service.invalidateKitchenOpenOrders('kitchen-1')
  t.mock.method(Delivery, 'count', async () => 0)
  t.mock.method(DriverKitchen, 'findAll', async () => [{ kitchenId: 'kitchen-1' }])
  t.mock.method(Order, 'findAll', async query => {
    assert.deepEqual(query.where.status[Op.in], service.OPEN_ORDER_STATUSES)
    return [{ id: 'order-1', orderNumber: 'NB-1', status: 'PREPARED', addressId: 'address-1', totalAmt: '190', createdAt: new Date() }]
  })
  t.mock.method(Kitchen, 'findByPk', async () => ({ id: 'kitchen-1', name: 'Central', line1: '1 Main St', city: 'Bhopal', latitude: 23.2, longitude: 77.4 }))
  t.mock.method(Address, 'findAll', async () => [{ id: 'address-1', city: 'Bhopal', pincode: '462001', latitude: 23.2, longitude: 77.4 }])
  t.mock.method(Payment, 'findAll', async () => [{ orderId: 'order-1', method: 'COD', status: 'PENDING' }])
  t.mock.method(OrderItem, 'findAll', async () => [{ orderId: 'order-1', cnt: '2' }])
  const result = await service.listAvailableOrdersService(activeDriver, { lat: 23.2, lng: 77.4, sort: 'nearest' })
  assert.equal(result.orders.length, 1)
  assert.equal(result.orders[0].driverToKitchenKm, 0)
  assert.equal(result.orders[0].itemsCount, 2)
  assert.equal(result.orders[0].dropArea, 'Bhopal 462001')
  assert.ok(!('customerMobile' in result.orders[0]))
  service.invalidateKitchenOpenOrders('kitchen-1')
})

test('accept order rejects offline drivers before creating a delivery', async t => {
  t.mock.method(sequelize, 'transaction', async callback => callback(tx))
  t.mock.method(Driver, 'findByPk', async () => ({ ...activeDriver, isOnline: false }))
  const create = t.mock.method(Delivery, 'create', async () => { throw new Error('unexpected delivery') })
  await assert.rejects(service.acceptOrderService('driver-1', 'order-1'), { statusCode: 403 })
  assert.equal(create.mock.callCount(), 0)
})

test('accept order snapshots address and payment and records assignment', async t => {
  t.mock.method(sequelize, 'transaction', async callback => callback(tx))
  t.mock.method(Driver, 'findByPk', async () => activeDriver)
  t.mock.method(Order, 'findByPk', async () => ({ id: 'order-1', orderNumber: 'NB-1', status: 'PREPARED', kitchenId: 'kitchen-1', addressId: 'address-1', deliveryFee: 30, totalAmt: 190 }))
  t.mock.method(DriverKitchen, 'count', async () => 1)
  const counts = t.mock.method(Delivery, 'count', async query => query.where.orderId ? 0 : 1)
  t.mock.method(Address, 'findByPk', async () => ({ line1: '1 Main St', city: 'Bhopal', pincode: '462001', receiversName: 'Asha', receiversPhone: '9876543210', latitude: 23.2, longitude: 77.4 }))
  t.mock.method(Payment, 'findOne', async () => ({ method: 'COD', status: 'PENDING' }))
  const create = t.mock.method(Delivery, 'create', async values => {
    assert.equal(values.status, 'ASSIGNED')
    assert.equal(values.dropAddress, '1 Main St, Bhopal, 462001')
    assert.equal(values.customerMobile, '9876543210')
    return { id: 'delivery-1', ...values }
  })
  const log = t.mock.method(DeliveryStatusLog, 'create', async values => { assert.equal(values.toStatus, 'ASSIGNED') })
  const result = await service.acceptOrderService('driver-1', 'order-1')
  assert.equal(result.delivery.id, 'delivery-1')
  assert.equal(counts.mock.callCount(), 2)
  assert.equal(create.mock.callCount(), 1)
  assert.equal(log.mock.callCount(), 1)
})

test('order detail lookup is scoped to the assigned driver', async t => {
  t.mock.method(Delivery, 'findOne', async query => {
    assert.deepEqual(query.where, { orderId: 'order-1', driverId: 'driver-1' })
    return null
  })
  await assert.rejects(service.orderDetailsDriverService('driver-1', 'order-1'), { statusCode: 404 })
})

test('pickup requires kitchen preparation and does not update an unready delivery', async t => {
  t.mock.method(sequelize, 'transaction', async callback => callback(tx))
  const update = t.mock.fn(async () => {})
  t.mock.method(Delivery, 'findOne', async () => ({ id: 'delivery-1', status: 'ASSIGNED', update }))
  t.mock.method(Order, 'findByPk', async () => ({ status: 'PREPARING' }))
  await assert.rejects(service.orderPickupService('driver-1', 'order-1'), { statusCode: 409 })
  assert.equal(update.mock.callCount(), 0)
})

test('pickup records status, order transition, and distance audit', async t => {
  t.mock.method(sequelize, 'transaction', async callback => callback(tx))
  const delivery = { id: 'delivery-1', orderId: 'order-1', kitchenId: 'kitchen-1', status: 'ASSIGNED', version: 1,
    async update(values) { Object.assign(this, values) } }
  t.mock.method(Delivery, 'findOne', async () => delivery)
  const orderUpdate = t.mock.fn(async values => { assert.equal(values.status, 'OUT_FOR_DELIVERY') })
  t.mock.method(Order, 'findByPk', async () => ({ status: 'PREPARED', update: orderUpdate }))
  t.mock.method(Kitchen, 'findByPk', async () => ({ latitude: 23.2, longitude: 77.4 }))
  const log = t.mock.method(DeliveryStatusLog, 'create', async values => {
    assert.equal(values.toStatus, 'PICKED_UP')
    assert.equal(values.note, '0 m from kitchen')
  })
  const result = await service.orderPickupService('driver-1', 'order-1', { lat: 23.2, lng: 77.4 })
  assert.equal(result.delivery.status, 'PICKED_UP')
  assert.equal(orderUpdate.mock.callCount(), 1)
  assert.equal(log.mock.callCount(), 1)
})

test('delivery refuses COD with an incorrect collected amount', async t => {
  t.mock.method(sequelize, 'transaction', async callback => callback(tx))
  const update = t.mock.fn(async () => {})
  t.mock.method(Delivery, 'findOne', async () => ({ id: 'delivery-1', status: 'PICKED_UP', paymentMode: 'COD', codAmount: '125.50', update }))
  t.mock.method(Order, 'findByPk', async () => ({ status: 'OUT_FOR_DELIVERY' }))
  await assert.rejects(service.deliverOrderService('driver-1', 'order-1', { collectedAmount: '125.00' }), { statusCode: 400 })
  assert.equal(update.mock.callCount(), 0)
})

test('successful COD delivery marks payment paid and records cash collected', async t => {
  t.mock.method(sequelize, 'transaction', async callback => callback(tx))
  const delivery = { id: 'delivery-1', orderId: 'order-1', orderNumber: 'NB-1', status: 'PICKED_UP', paymentMode: 'COD', codAmount: '125.50', version: 1,
    async update(values) { Object.assign(this, values) } }
  t.mock.method(Delivery, 'findOne', async () => delivery)
  const orderUpdate = t.mock.fn(async values => { assert.equal(values.status, 'DELIVERED') })
  t.mock.method(Order, 'findByPk', async () => ({ status: 'OUT_FOR_DELIVERY', update: orderUpdate }))
  const paymentUpdate = t.mock.fn(async values => { assert.equal(values.status, 'PAID') })
  t.mock.method(Payment, 'findOne', async () => ({ update: paymentUpdate }))
  const log = t.mock.method(DeliveryStatusLog, 'create', async values => { assert.equal(values.toStatus, 'DELIVERED') })
  const result = await service.deliverOrderService('driver-1', 'order-1', { collectedAmount: '125.5' })
  assert.equal(result.delivery.codCollectedAmount, 125.5)
  assert.equal(result.delivery.status, 'DELIVERED')
  assert.equal(orderUpdate.mock.callCount(), 1)
  assert.equal(paymentUpdate.mock.callCount(), 1)
  assert.equal(log.mock.callCount(), 1)
})

test('delivery history validates filters and caps page size', async t => {
  await assert.rejects(service.listHistoryService('driver-1', { status: 'PENDING' }), { statusCode: 400 })
  t.mock.method(Delivery, 'findAndCountAll', async query => {
    assert.equal(query.where.driverId, 'driver-1')
    assert.equal(query.limit, 50)
    assert.equal(query.offset, 50)
    return { rows: [], count: 0 }
  })
  const result = await service.listHistoryService('driver-1', { page: '2', limit: '999' })
  assert.equal(result.page, 2)
  assert.equal(result.limit, 50)
})
