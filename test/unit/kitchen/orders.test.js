import assert from 'node:assert/strict'
import { test } from 'node:test'
import { Op } from 'sequelize'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { default: Order } = await import('../../../src/models/order.js')
const { default: OrderItem } = await import('../../../src/models/orderItem.js')
const { default: Payment } = await import('../../../src/models/payment.js')
const { default: Delivery } = await import('../../../src/models/delivery.js')
const { default: Driver } = await import('../../../src/models/driver.js')
const { default: DeliveryStatusLog } = await import('../../../src/models/deliveryStatusLog.js')
const { default: NotificationOutbox } = await import('../../../src/models/notificationOutbox.js')
const { sequelize } = await import('../../../src/Config/database.js')
const service = await import('../../../src/kitchenModule/kitchenOrders/service/order.service.js')
const { default: router } = await import('../../../src/kitchenModule/kitchenOrders/route/order.route.js')

const mockCancellationTransaction = t => t.mock.method(sequelize, 'transaction', callback => callback({ LOCK: { UPDATE: 'UPDATE' } }))

test('kitchen order routes require kitchen authentication', () => {
  for (const [method, path] of [['get', '/'], ['get', '/all'], ['get', '/:id'], ['patch', '/:id/status'], ['patch', '/:id/cancel']]) {
    const route = router.stack.find(layer => layer.route?.path === path && layer.route.methods[method])?.route
    assert.ok(route)
    assert.equal(route.stack.length, 2)
  }
})

test('live order list is scoped to kitchen and paginated oldest first', async t => {
  t.mock.method(Order, 'findAndCountAll', async query => {
    assert.equal(query.where.kitchenId, 'kitchen-1')
    assert.deepEqual(query.where.status[Op.in], ['PLACED', 'CONFIRMED'])
    assert.equal(query.limit, 5)
    assert.equal(query.offset, 5)
    assert.deepEqual(query.order, [['createdAt', 'ASC']])
    return { count: 11, rows: [{ id: 'order-1' }] }
  })
  t.mock.method(Delivery, 'findAll', async query => {
    assert.deepEqual(query.where.orderId[Op.in], ['order-1'])
    return [{ orderId: 'order-1', driver: {
      id: 'driver-1', name: 'Ravi', mobile: '9000000000',
      vehicleType: 'BIKE', vehicleNumber: 'MP04AB1234',
    } }]
  })
  const result = await service.getKitchenOrdersService('kitchen-1', { status: 'PLACED,CONFIRMED', page: 2, limit: 5 })
  assert.equal(result.pagination.totalPages, 3)
  assert.equal(result.orders[0].driver.name, 'Ravi')
})

test('kitchen list cannot include unpaid pending orders even when requested', async t => {
  t.mock.method(Order, 'findAndCountAll', async query => {
    assert.equal(query.where.kitchenId, 'kitchen-1')
    assert.equal(query.where.status[Op.ne], 'PENDING')
    return { count: 0, rows: [] }
  })
  const deliveryFind = t.mock.method(Delivery, 'findAll', async () => { throw new Error('unexpected delivery query') })
  await service.getKitchenOrdersService('kitchen-1', { status: 'PENDING' })
  assert.equal(deliveryFind.mock.callCount(), 0)
})

test('order detail denies a different kitchen', async t => {
  t.mock.method(Order, 'findByPk', async () => ({ id: 'order-1', kitchenId: 'other-kitchen' }))
  const deliveryFind = t.mock.method(Delivery, 'findAll', async () => { throw new Error('unexpected delivery query') })
  await assert.rejects(service.getKitchenOrderDetailService('kitchen-1', 'order-1'), { statusCode: 403 })
  assert.equal(deliveryFind.mock.callCount(), 0)
})

test('order detail returns an owned order and reports a missing one', async t => {
  const find = t.mock.method(Order, 'findByPk', async () => null)
  await assert.rejects(service.getKitchenOrderDetailService('kitchen-1', 'order-1'), { statusCode: 404 })
  find.mock.restore()
  const row = { id: 'order-1', kitchenId: 'kitchen-1' }
  t.mock.method(Order, 'findByPk', async () => row)
  t.mock.method(Delivery, 'findAll', async query => {
    assert.deepEqual(query.where.orderId[Op.in], ['order-1'])
    return [{ orderId: 'order-1', driver: { id: 'driver-1', name: 'Ravi' } }]
  })
  assert.equal(await service.getKitchenOrderDetailService('kitchen-1', 'order-1'), row)
  assert.equal(row.driver.name, 'Ravi')
})

test('status transitions follow the kitchen flow and set a timestamp', async t => {
  const row = { id: 'order-1', orderNumber: 'NB-1', kitchenId: 'kitchen-1', status: 'CONFIRMED',
    async update(values) { Object.assign(this, values) } }
  t.mock.method(Order, 'findByPk', async () => row)
  t.mock.method(Order, 'update', async values => { Object.assign(row, values); return [1] })
  await assert.rejects(service.updateKitchenOrderStatusService('kitchen-1', 'order-1', 'DELIVERED'), { statusCode: 400 })
  const result = await service.updateKitchenOrderStatusService('kitchen-1', 'order-1', 'PREPARING')
  assert.equal(result.status, 'PREPARING')
  assert.ok(row.preparingAt instanceof Date)
})

for (const [from, to, timestamp] of [
  ['PLACED', 'CONFIRMED', 'confirmedAt'],
  ['CONFIRMED', 'PREPARING', 'preparingAt'],
  ['PREPARING', 'PREPARED', 'preparedAt'],
  ['PREPARED', 'OUT_FOR_DELIVERY', 'outForDeliveryAt'],
  ['OUT_FOR_DELIVERY', 'DELIVERED', 'deliveredAt'],
]) {
  test(`${from} advances only to ${to}`, async t => {
    const row = { id: 'order-1', orderNumber: 'NB-1', kitchenId: 'kitchen-1', status: from,
      async update(values) { Object.assign(this, values) } }
    t.mock.method(Order, 'findByPk', async () => row)
    const transaction = { marker: 'confirmation-transaction' }
    if (to === 'CONFIRMED') {
      t.mock.method(sequelize, 'transaction', async callback => callback(transaction))
      t.mock.method(NotificationOutbox, 'create', async (values, options) => {
        assert.equal(values.eventType, 'NEW_ORDER')
        assert.deepEqual(values.payload, { orderId: row.id, kitchenId: 'kitchen-1' })
        assert.equal(values.dedupeKey, `new-order:${row.id}`)
        assert.equal(options.transaction, transaction)
      })
    }
    t.mock.method(Order, 'update', async (values, options) => {
      if (to === 'CONFIRMED') assert.equal(options.transaction, transaction)
      Object.assign(row, values)
      return [1]
    })
    const result = await service.updateKitchenOrderStatusService('kitchen-1', 'order-1', to)
    assert.equal(result.status, to)
    assert.ok(row[timestamp] instanceof Date)
  })
}

test('stale confirmation does not emit a new-order event', async t => {
  t.mock.method(sequelize, 'transaction', async callback => callback({ marker: 'transaction' }))
  t.mock.method(Order, 'findByPk', async () => ({ id: 'order-1', kitchenId: 'kitchen-1', status: 'PLACED' }))
  t.mock.method(Order, 'update', async () => [0])
  const create = t.mock.method(NotificationOutbox, 'create', async () => assert.fail('unexpected event'))
  await assert.rejects(service.updateKitchenOrderStatusService('kitchen-1', 'order-1', 'CONFIRMED'), { statusCode: 409 })
  assert.equal(create.mock.callCount(), 0)
})

test('status updates reject missing, foreign, terminal, and skipped orders', async t => {
  const find = t.mock.method(Order, 'findByPk', async () => null)
  await assert.rejects(service.updateKitchenOrderStatusService('kitchen-1', 'order-1', 'CONFIRMED'), { statusCode: 404 })
  find.mock.restore()
  t.mock.method(Order, 'findByPk', async () => ({ kitchenId: 'other', status: 'PLACED' }))
  await assert.rejects(service.updateKitchenOrderStatusService('kitchen-1', 'order-1', 'CONFIRMED'), { statusCode: 403 })
  Order.findByPk.mock.restore()
  t.mock.method(Order, 'findByPk', async () => ({ kitchenId: 'kitchen-1', status: 'DELIVERED' }))
  await assert.rejects(service.updateKitchenOrderStatusService('kitchen-1', 'order-1', 'CONFIRMED'), { statusCode: 400 })
})

test('cancellation rejects invalid reasons and delivered orders', async t => {
  mockCancellationTransaction(t)
  const find = t.mock.method(Order, 'findByPk', async () => ({ id: 'order-1', kitchenId: 'kitchen-1', status: 'DELIVERED' }))
  await assert.rejects(service.cancelKitchenOrderService('kitchen-1', 'order-1', 'BAD_REASON'), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 0)
  await assert.rejects(service.cancelKitchenOrderService('kitchen-1', 'order-1', 'OUT_OF_STOCK'), { statusCode: 400 })
})

test('cancellation is disallowed once an order is out for delivery', async t => {
  mockCancellationTransaction(t)
  t.mock.method(Order, 'findByPk', async () => ({ kitchenId: 'kitchen-1', status: 'OUT_FOR_DELIVERY' }))
  await assert.rejects(service.cancelKitchenOrderService('kitchen-1', 'order-1', 'OUT_OF_STOCK'), { statusCode: 400 })
})

test('cancellation requires ownership and a known order', async t => {
  mockCancellationTransaction(t)
  const find = t.mock.method(Order, 'findByPk', async () => null)
  await assert.rejects(service.cancelKitchenOrderService('kitchen-1', 'order-1', 'OTHER'), { statusCode: 404 })
  find.mock.restore()
  t.mock.method(Order, 'findByPk', async () => ({ kitchenId: 'other', status: 'PLACED' }))
  await assert.rejects(service.cancelKitchenOrderService('kitchen-1', 'order-1', 'OTHER'), { statusCode: 403 })
})

test('cancellation records reason and kitchen actor', async t => {
  mockCancellationTransaction(t)
  const row = { id: 'order-1', orderNumber: 'NB-1', kitchenId: 'kitchen-1', status: 'PREPARING',
    async update(values) { Object.assign(this, values) } }
  t.mock.method(Order, 'findByPk', async () => row)
  t.mock.method(Order, 'update', async values => { Object.assign(row, values); return [1] })
  t.mock.method(Delivery, 'findOne', async () => null)
  const result = await service.cancelKitchenOrderService('kitchen-1', 'order-1', 'OUT_OF_STOCK')
  assert.equal(result.status, 'CANCELLED')
  assert.equal(row.cancelledBy, 'KITCHEN')
  assert.equal(result.cancellationReason, 'OUT_OF_STOCK')
})

test('kitchen cancellation closes an assigned delivery and records one driver event', async t => {
  const transaction = { LOCK: { UPDATE: 'UPDATE' } }
  t.mock.method(sequelize, 'transaction', callback => callback(transaction))
  const order = { id: 'order-1', orderNumber: 'NB-1', kitchenId: 'kitchen-1', status: 'PREPARING' }
  const delivery = { id: 'delivery-1', driverId: 'driver-1', status: 'ASSIGNED', version: 2,
    async update(values, options) { assert.equal(options.transaction, transaction); Object.assign(this, values) } }
  t.mock.method(Order, 'findByPk', async () => order)
  t.mock.method(Order, 'update', async (values, options) => {
    assert.equal(options.transaction, transaction)
    Object.assign(order, values)
    return [1]
  })
  t.mock.method(Delivery, 'findOne', async () => delivery)
  const log = t.mock.method(DeliveryStatusLog, 'create', async (_values, options) => {
    assert.equal(options.transaction, transaction)
  })
  const event = t.mock.method(NotificationOutbox, 'create', async (values, options) => {
    assert.equal(options.transaction, transaction)
    assert.equal(values.eventType, 'ORDER_CANCELLED')
    assert.deepEqual(values.payload, { driverId: 'driver-1', orderId: 'order-1', deliveryId: 'delivery-1' })
    assert.equal(values.dedupeKey, 'order-cancelled:order-1:driver-1')
  })
  await service.cancelKitchenOrderService('kitchen-1', 'order-1', 'OTHER')
  assert.equal(delivery.status, 'CANCELLED')
  assert.equal(delivery.version, 3)
  assert.equal(log.mock.callCount(), 1)
  assert.equal(event.mock.callCount(), 1)
})

test('kitchen cancellation rejects an already picked-up delivery', async t => {
  mockCancellationTransaction(t)
  t.mock.method(Order, 'findByPk', async () => ({ id: 'order-1', kitchenId: 'kitchen-1', status: 'PREPARING' }))
  t.mock.method(Delivery, 'findOne', async () => ({ status: 'PICKED_UP' }))
  const update = t.mock.method(Order, 'update', async () => assert.fail('order should remain open'))
  const event = t.mock.method(NotificationOutbox, 'create', async () => assert.fail('no event expected'))
  await assert.rejects(service.cancelKitchenOrderService('kitchen-1', 'order-1', 'OTHER'), { code: 'ORDER_ALREADY_PICKED_UP' })
  assert.equal(update.mock.callCount(), 0)
  assert.equal(event.mock.callCount(), 0)
})

test('stale kitchen status writes cannot reopen a customer-cancelled order', async t => {
  const row = { id: 'order-1', orderNumber: 'NB-1', kitchenId: 'kitchen-1', status: 'PREPARING' }
  t.mock.method(Order, 'findByPk', async () => row)
  t.mock.method(Order, 'update', async (_values, options) => {
    assert.equal(options.where.status, 'PREPARING')
    return [0]
  })
  await assert.rejects(service.updateKitchenOrderStatusService('kitchen-1', 'order-1', 'PREPARED'),
    { statusCode: 409, code: 'ORDER_STATUS_CHANGED' })
})

test('stale kitchen cancellation cannot replace a customer cancellation', async t => {
  mockCancellationTransaction(t)
  const row = { id: 'order-1', orderNumber: 'NB-1', kitchenId: 'kitchen-1', status: 'PREPARING' }
  t.mock.method(Order, 'findByPk', async () => row)
  t.mock.method(Delivery, 'findOne', async () => null)
  t.mock.method(Order, 'update', async (_values, options) => {
    assert.equal(options.where.status, 'PREPARING')
    return [0]
  })
  await assert.rejects(service.cancelKitchenOrderService('kitchen-1', 'order-1', 'OTHER'),
    { statusCode: 409, code: 'ORDER_STATUS_CHANGED' })
})

test('all-orders search constructs filters and attaches items without breaking pagination', async t => {
  t.mock.method(Order, 'findAndCountAll', async query => {
    assert.equal(query.where.kitchenId, 'kitchen-1')
    assert.equal(query.where[Op.or].length, 3)
    assert.equal(query.limit, 5)
    assert.equal(query.offset, 5)
    assert.equal(query.include.some(entry => entry.as === 'items'), false)
    return { count: 6, rows: [{ id: 'order-1', orderNumber: 'NB-1', status: 'DELIVERED', user: { name: 'Asha' }, payment: { method: 'COD' }, address: {} }] }
  })
  t.mock.method(OrderItem, 'findAll', async query => {
    assert.deepEqual(query.where.orderId[Op.in], ['order-1'])
    return [{ orderId: 'order-1', quantity: 2, productName: 'Bowl' }]
  })
  t.mock.method(Payment, 'findAll', async query => {
    assert.deepEqual(query.where.orderId[Op.in], ['order-1'])
    return [{ orderId: 'order-1', method: 'COD', status: 'PENDING' }]
  })
  t.mock.method(Delivery, 'findAll', async query => {
    assert.deepEqual(query.where.orderId[Op.in], ['order-1'])
    assert.equal(query.include[0].model, Driver)
    assert.equal(query.include[0].as, 'driver')
    assert.equal(query.include[0].required, false)
    return [{ orderId: 'order-1', driver: {
      id: 'driver-1', name: 'Ravi', mobile: '9000000000',
      vehicleType: 'BIKE', vehicleNumber: 'MP04AB1234',
    } }]
  })
  const result = await service.getAllKitchenOrdersService('kitchen-1', { search: 'Asha', page: 2, limit: 5 })
  assert.equal(result.orders[0].itemsSummary, '2x Bowl')
  assert.equal(result.orders[0].payment.method, 'COD')
  assert.equal(result.orders[0].driver.name, 'Ravi')
  assert.equal(result.orders[0].driver.mobile, '9000000000')
  assert.equal(result.pagination.totalPages, 2)
})

test('all-orders returns null driver before assignment', async t => {
  t.mock.method(Order, 'findAndCountAll', async () => ({
    count: 1, rows: [{ id: 'order-1', status: 'PREPARING' }],
  }))
  t.mock.method(OrderItem, 'findAll', async () => [])
  t.mock.method(Payment, 'findAll', async () => [])
  t.mock.method(Delivery, 'findAll', async () => [{ orderId: 'order-1', driver: null }])
  const result = await service.getAllKitchenOrdersService('kitchen-1', {})
  assert.equal(result.orders[0].driver, null)
})

test('all-orders filters status, payment, dates, and sort without loading items for an empty page', async t => {
  t.mock.method(Order, 'findAndCountAll', async query => {
    assert.deepEqual(query.where.status[Op.in], ['PLACED', 'CONFIRMED'])
    assert.ok(query.where.createdAt[Op.gte] instanceof Date)
    assert.ok(query.where.createdAt[Op.lte] instanceof Date)
    assert.match(query.where[Op.and][0].val, /EXISTS .*p\.method = 'COD'/)
    assert.equal(query.include.some(entry => entry.as === 'payment'), false)
    assert.deepEqual(query.order, [['orderNumber', 'DESC']])
    return { rows: [], count: 0 }
  })
  const itemFind = t.mock.method(OrderItem, 'findAll', async () => { throw new Error('unexpected item query') })
  const deliveryFind = t.mock.method(Delivery, 'findAll', async () => { throw new Error('unexpected delivery query') })
  const result = await service.getAllKitchenOrdersService('kitchen-1', {
    status: 'PLACED,CONFIRMED', paymentMethod: 'COD', startDate: '2026-01-01', endDate: '2026-01-31', sortBy: 'orderNumber', sortDir: 'desc',
  })
  assert.deepEqual(result.orders, [])
  assert.equal(itemFind.mock.callCount(), 0)
  assert.equal(deliveryFind.mock.callCount(), 0)
})

test('all-orders can sort by customer name', async t => {
  t.mock.method(Order, 'findAndCountAll', async query => {
    assert.equal(query.order[0][0].as, 'user')
    assert.equal(query.order[0][1], 'name')
    assert.equal(query.order[0][2], 'DESC')
    return { rows: [], count: 0 }
  })
  await service.getAllKitchenOrdersService('kitchen-1', { sortBy: 'customerName', sortDir: 'desc' })
})
