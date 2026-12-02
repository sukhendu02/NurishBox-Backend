import assert from 'node:assert/strict'
import { test } from 'node:test'
import { Op } from 'sequelize'

// Model methods are mocked below; constructing the Sequelize instance needs a URL,
// but these tests never connect to the database.
process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'
process.env.DRIVER_REQUIRE_PREPARED = 'true'

const { default: Delivery } = await import('../../../src/models/delivery.js')
const { default: DeliveryStatusLog } = await import('../../../src/models/deliveryStatusLog.js')
const { default: Order } = await import('../../../src/models/order.js')
const { default: Kitchen } = await import('../../../src/models/kitchen.js')
const { default: OrderItem } = await import('../../../src/models/orderItem.js')
const { sequelize } = await import('../../../src/Config/database.js')
const { listActiveOrdersService } = await import('../../../src/driverModule/order/service/driverorder.service.js')

const assignedAt = new Date('2026-01-01T10:00:00Z')
const delivery = (overrides = {}) => ({
  id: 'delivery-1', orderId: 'order-1', orderNumber: 'NB-1', kitchenId: 'kitchen-1',
  status: 'ASSIGNED', paymentMode: 'COD', codAmount: '125.50',
  dropAddress: '10 Main St', dropLat: '23.123', dropLng: '77.456',
  customerName: 'Asha', customerMobile: '9999999999',
  assignedAt, pickedUpAt: null, ...overrides,
})
const kitchen = {
  id: 'kitchen-1', name: 'Central Kitchen', line1: '1 Food St', line2: null,
  city: 'Bhopal', pincode: '462001', latitude: '23.200', longitude: '77.400',
  contactPhone: '8888888888',
}

test('returns empty lists without loading related models when driver has no active deliveries', async (t) => {
  t.mock.method(Delivery, 'findAll', async (query) => {
    assert.equal(query.where.driverId, 'driver-1')
    assert.deepEqual(query.where.status[Op.in], ['ASSIGNED', 'PICKED_UP'])
    assert.deepEqual(query.order, [['assignedAt', 'ASC']])
    return []
  })
  t.mock.method(Order, 'findAll', () => assert.fail('orders should not be loaded'))

  assert.deepEqual(await listActiveOrdersService('driver-1'), {
    orders: [], cancelledOrders: [],
  })
})

test('builds active cards with pickup eligibility, item count, and numeric values', async (t) => {
  const rows = [delivery(), delivery({
    id: 'delivery-2', orderId: 'order-2', orderNumber: 'NB-2',
    status: 'PICKED_UP', paymentMode: 'ONLINE', codAmount: '0.00',
    dropLat: null, dropLng: null,
  })]
  t.mock.method(Delivery, 'findAll', async () => rows)
  t.mock.method(Order, 'findAll', async () => [
    { id: 'order-1', status: 'PREPARED', specialInstr: 'No onion' },
    { id: 'order-2', status: 'OUT_FOR_DELIVERY', specialInstr: null },
  ])
  t.mock.method(Kitchen, 'findAll', async () => [kitchen])
  t.mock.method(OrderItem, 'findAll', async () => [{ orderId: 'order-1', cnt: '3' }])
  t.mock.method(sequelize, 'transaction', () => assert.fail('no cancellation transaction expected'))

  const result = await listActiveOrdersService('driver-1')
  assert.deepEqual(result.cancelledOrders, [])
  assert.equal(result.orders.length, 2)
  assert.deepEqual(result.orders[0], {
    deliveryId: 'delivery-1', orderId: 'order-1', orderNumber: 'NB-1',
    deliveryStatus: 'ASSIGNED', kitchenStatus: 'PREPARED', canPickup: true,
    kitchen: { id: 'kitchen-1', name: 'Central Kitchen', address: '1 Food St, Bhopal, 462001', lat: 23.2, lng: 77.4, phone: '8888888888' },
    drop: { address: '10 Main St', lat: 23.123, lng: 77.456, customerName: 'Asha', customerMobile: '9999999999' },
    paymentMode: 'COD', codAmount: 125.5, itemsCount: 3,
    specialInstr: 'No onion', assignedAt, pickedUpAt: null,
  })
  assert.equal(result.orders[1].canPickup, false)
  assert.equal(result.orders[1].itemsCount, 0)
  assert.deepEqual([result.orders[1].drop.lat, result.orders[1].drop.lng], [null, null])
})

test('closes dead orders, logs the transition, and excludes them from active cards', async (t) => {
  const rows = [delivery(), delivery({ id: 'delivery-2', orderId: 'order-2', orderNumber: 'NB-2' })]
  t.mock.method(Delivery, 'findAll', async () => rows)
  t.mock.method(Order, 'findAll', async () => [
    { id: 'order-1', status: 'CANCELLED', specialInstr: null },
    { id: 'order-2', status: 'PREPARING', specialInstr: null },
  ])
  t.mock.method(Kitchen, 'findAll', async () => [kitchen])
  t.mock.method(OrderItem, 'findAll', async () => [])
  const transaction = { id: 'transaction-1' }
  t.mock.method(sequelize, 'transaction', async (callback) => callback(transaction))
  const update = t.mock.method(Delivery, 'update', async (values, options) => {
    assert.equal(values.status, 'CANCELLED')
    assert.equal(values.cancelReason, 'Order cancelled')
    assert.equal(options.where.id, 'delivery-1')
    assert.deepEqual(options.where.status[Op.in], ['ASSIGNED', 'PICKED_UP'])
    assert.equal(options.transaction, transaction)
    return [1]
  })
  const log = t.mock.method(DeliveryStatusLog, 'create', async (values, options) => {
    assert.deepEqual({ deliveryId: values.deliveryId, fromStatus: values.fromStatus, toStatus: values.toStatus, actorType: values.actorType },
      { deliveryId: 'delivery-1', fromStatus: 'ASSIGNED', toStatus: 'CANCELLED', actorType: 'SYSTEM' })
    assert.equal(options.transaction, transaction)
  })

  const result = await listActiveOrdersService('driver-1')
  assert.deepEqual(result.cancelledOrders, [{ orderId: 'order-1', orderNumber: 'NB-1' }])
  assert.deepEqual(result.orders.map((card) => card.orderId), ['order-2'])
  assert.equal(result.orders[0].canPickup, false)
  assert.equal(update.mock.callCount(), 1)
  assert.equal(log.mock.callCount(), 1)
})
