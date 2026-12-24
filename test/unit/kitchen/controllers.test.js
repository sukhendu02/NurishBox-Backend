import assert from 'node:assert/strict'
import { test } from 'node:test'
import { Op } from 'sequelize'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { default: Kitchen } = await import('../../../src/models/kitchen.js')
const { default: KitchenUser } = await import('../../../src/models/kitchenUser.js')
const { default: Session } = await import('../../../src/models/session.js')
const { default: LoginHistory } = await import('../../../src/models/loginHistory.js')
const { default: KitchenInventory } = await import('../../../src/models/kitchenInventory.js')
const { default: Product } = await import('../../../src/models/product.js')
const { default: Order } = await import('../../../src/models/order.js')
const { default: OrderItem } = await import('../../../src/models/orderItem.js')
const { default: Delivery } = await import('../../../src/models/delivery.js')
const { default: NotificationOutbox } = await import('../../../src/models/notificationOutbox.js')
const { sequelize } = await import('../../../src/Config/database.js')
const auth = await import('../../../src/kitchenModule/kitchenAuth/controller/auth.controller.js')
const catalog = await import('../../../src/kitchenModule/kitchenCatalog/controller/catalog.controller.js')
const orders = await import('../../../src/kitchenModule/kitchenOrders/controller/order.controller.js')
const report = await import('../../../src/kitchenModule/kitchenReport/controller/report.controller.js')
const settings = await import('../../../src/kitchenModule/kitchenSettings/controller/setting.controller.js')

const response = () => ({ statusCode: 200, body: null, status(code) { this.statusCode = code; return this }, json(body) { this.body = body; return this } })
const request = (extra = {}) => ({ kitchenAuth: { kitchenId: 'kitchen-1', kitchenUserId: 'user-1' }, params: {}, query: {}, body: {}, ...extra })

test('auth controller validates login and refresh input before database access', async t => {
  const find = t.mock.method(Kitchen, 'findOne', async () => { throw new Error('unexpected kitchen query') })
  await assert.rejects(auth.kitchenLogin(request({ body: {}, app: { get: () => null } }), response()), { statusCode: 400 })
  await assert.rejects(auth.kitchenRefresh(request({ body: {} }), response()), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 0)
})

test('auth controller returns refreshed identity and logout result', async t => {
  t.mock.method(Session, 'findOne', async query => {
    if (query.where.refreshTokenHash) return { kitchenUserId: 'user-1', expiresAt: new Date(Date.now() + 60000), update: async () => {} }
    assert.deepEqual(query.where, { kitchenUserId: 'user-1', status: 'active' })
    return { id: 'session-1', update: async () => {} }
  })
  t.mock.method(KitchenUser, 'findOne', async () => ({ id: 'user-1', kitchenId: 'kitchen-1', role: 'MANAGER' }))
  t.mock.method(Kitchen, 'findByPk', async () => ({ kitchenCode: 'K-1' }))
  t.mock.method(LoginHistory, 'update', async () => {})
  process.env.JWT_ACCESS_SECRET = 'kitchen-controller-test-secret'
  const refreshRes = response()
  await auth.kitchenRefresh(request({ body: { refreshToken: 'refresh-token' } }), refreshRes)
  assert.equal(refreshRes.body.kitchen.id, 'kitchen-1')
  assert.ok(refreshRes.body.accessToken)
  const logoutRes = response()
  await auth.kitchenLogout(request(), logoutRes)
  assert.equal(logoutRes.body.loggedOut, true)
})

test('profile controller uses the authenticated kitchen user', async t => {
  t.mock.method(KitchenUser, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'user-1', isActive: true })
    return { id: 'user-1', role: 'MANAGER' }
  })
  const res = response()
  await auth.getKitchenProfile(request(), res)
  assert.equal(res.body.profile.id, 'user-1')
})

test('catalog controller uses the authenticated kitchen and query filters', async t => {
  t.mock.method(KitchenInventory, 'findAll', async query => {
    assert.deepEqual(query.where, { kitchenId: 'kitchen-1' })
    return []
  })
  t.mock.method(Product, 'findAndCountAll', async query => {
    assert.equal(query.where.category, 'LUNCH')
    return { rows: [], count: 0 }
  })
  const res = response()
  await catalog.getKitchenCatalog(request({ query: { category: 'LUNCH' } }), res)
  assert.equal(res.body.success, true)
  assert.deepEqual(res.body.products, [])
})

test('catalog import controller rejects missing IDs and passes valid IDs', async t => {
  const find = t.mock.method(Product, 'findAll', async query => {
    assert.deepEqual(query.where.id[Op.in], ['product-1'])
    return []
  })
  await assert.rejects(catalog.importKitchenproduct(request(), response()), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 0)
  t.mock.method(KitchenInventory, 'findAll', async query => {
    assert.equal(query.where.kitchenId, 'kitchen-1')
    return []
  })
  const res = response()
  await catalog.importKitchenproduct(request({ body: { productIds: ['product-1'] } }), res)
  assert.equal(res.body.imported, 0)
})

test('catalog update controller rejects invalid quantity before writing', async t => {
  const find = t.mock.method(KitchenInventory, 'findByPk', async () => { throw new Error('unexpected inventory query') })
  await assert.rejects(catalog.updateInventoryQuantity(request({ params: { id: 'inventory-1' }, body: { quantity: 'bad' } }), response()), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 0)
})

test('catalog imported listing and availability update use the authenticated kitchen', async t => {
  t.mock.method(KitchenInventory, 'findAndCountAll', async query => {
    assert.equal(query.where.kitchenId, 'kitchen-1')
    return { rows: [], count: 0 }
  })
  const list = response()
  await catalog.importedKitchenproduct(request(), list)
  assert.deepEqual(list.body.items, [])
  const row = { id: 'inventory-1', kitchenId: 'kitchen-1', productId: 'product-1', quantity: 2, isAvailable: true,
    async update(values) { Object.assign(this, values) } }
  t.mock.method(KitchenInventory, 'findByPk', async () => row)
  const availability = response()
  await catalog.updateInventoryAvailability(request({ params: { id: 'inventory-1' }, body: { isAvailable: false } }), availability)
  assert.equal(availability.body.item.isAvailable, false)
  const quantity = response()
  await catalog.updateInventoryQuantity(request({ params: { id: 'inventory-1' }, body: { quantity: '5' } }), quantity)
  assert.equal(quantity.body.item.quantity, 5)
})

test('kitchen order list controller uses authenticated kitchen ID', async t => {
  t.mock.method(Order, 'findAndCountAll', async query => {
    assert.equal(query.where.kitchenId, 'kitchen-1')
    return { rows: [], count: 0 }
  })
  const res = response()
  await orders.getKitchenOrders(request({ query: { status: 'PLACED' } }), res)
  assert.deepEqual(res.body.orders, [])
})

test('kitchen order detail controller denies a foreign order', async t => {
  t.mock.method(Order, 'findByPk', async () => ({ id: 'order-1', kitchenId: 'other-kitchen' }))
  await assert.rejects(orders.getKitchenOrderDetail(request({ params: { id: 'order-1' } }), response()), { statusCode: 403 })
})

test('kitchen status controller rejects missing status before order lookup', async t => {
  const find = t.mock.method(Order, 'findByPk', async () => { throw new Error('unexpected order query') })
  await assert.rejects(orders.updateKitchenOrderStatus(request({ params: { id: 'order-1' } }), response()), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 0)
})

test('kitchen status and detail controllers return owned orders', async t => {
  const row = { id: 'order-1', orderNumber: 'NB-1', kitchenId: 'kitchen-1', status: 'PLACED',
    async update(values) { Object.assign(this, values) } }
  t.mock.method(Order, 'findByPk', async () => row)
  t.mock.method(Delivery, 'findAll', async query => {
    assert.deepEqual(query.where.orderId[Op.in], ['order-1'])
    return []
  })
  t.mock.method(Order, 'update', async values => { Object.assign(row, values); return [1] })
  t.mock.method(sequelize, 'transaction', async callback => callback({ marker: 'transaction' }))
  t.mock.method(NotificationOutbox, 'create', async () => ({ id: 'event-1' }))
  const detail = response()
  await orders.getKitchenOrderDetail(request({ params: { id: 'order-1' } }), detail)
  assert.equal(detail.body.order.id, 'order-1')
  assert.equal(detail.body.order.driver, null)
  const status = response()
  await orders.updateKitchenOrderStatus(request({ params: { id: 'order-1' }, body: { status: 'CONFIRMED' } }), status)
  assert.equal(status.body.order.status, 'CONFIRMED')
})

test('kitchen cancellation controller returns the updated order', async t => {
  t.mock.method(sequelize, 'transaction', async callback => callback({ LOCK: { UPDATE: 'UPDATE' } }))
  const row = { id: 'order-1', orderNumber: 'NB-1', kitchenId: 'kitchen-1', status: 'PLACED',
    async update(values) { Object.assign(this, values) } }
  t.mock.method(Order, 'findByPk', async () => row)
  t.mock.method(Order, 'update', async values => { Object.assign(row, values); return [1] })
  t.mock.method(Delivery, 'findOne', async () => null)
  const res = response()
  await orders.cancelKitchenOrder(request({ params: { id: 'order-1' }, body: { cancelReason: 'OUT_OF_STOCK' } }), res)
  assert.equal(res.body.order.status, 'CANCELLED')
})

test('all-orders controller returns scoped results and pagination', async t => {
  t.mock.method(Order, 'findAndCountAll', async query => {
    assert.equal(query.where.kitchenId, 'kitchen-1')
    return { rows: [], count: 0 }
  })
  const items = t.mock.method(OrderItem, 'findAll', async () => { throw new Error('unexpected items query') })
  const res = response()
  await orders.getALLKitchenOrders(request({ query: { page: 2, limit: 5 } }), res)
  assert.deepEqual(res.body.orders, [])
  assert.equal(res.body.pagination.page, 2)
  assert.equal(items.mock.callCount(), 0)
})

test('report controllers reject missing kitchen identity', async t => {
  const find = t.mock.method(Order, 'findAll', async () => { throw new Error('unexpected report query') })
  await assert.rejects(report.getKitchenDashboardStats(request({ kitchenAuth: {} }), response()), { statusCode: 400 })
  await assert.rejects(report.getKitchenHourlyTrend(request({ kitchenAuth: {} }), response()), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 0)
})

test('report controllers return hourly, dashboard, and product summaries', async t => {
  t.mock.method(Order, 'findAll', async () => [])
  t.mock.method(Product, 'count', async () => 0)
  t.mock.method(KitchenInventory, 'count', async () => 0)
  const hourly = response()
  await report.getKitchenHourlyTrend(request(), hourly)
  assert.equal(hourly.body.hourlyData.length, 24)
  const dashboard = response()
  await report.getKitchenDashboardStats(request(), dashboard)
  assert.equal(dashboard.body.stats.todaysOrders, 0)
  const products = response()
  await report.getKitchenProductStats(request(), products)
  assert.equal(products.body.stats.totalImported, 0)
})

test('settings controller rejects missing kitchen ID and invalid accepting flag', async t => {
  const find = t.mock.method(Kitchen, 'findByPk', async () => { throw new Error('unexpected kitchen query') })
  await assert.rejects(settings.getKitchenSettings(request({ kitchenAuth: {} }), response()), { statusCode: 400 })
  await assert.rejects(settings.updateAcceptingOrders(request({ body: { acceptingOrders: 'true' } }), response()), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 0)
})

test('accepting orders controller rejects a missing kitchen identity', async t => {
  const find = t.mock.method(Kitchen, 'findByPk', async () => { throw new Error('unexpected kitchen query') })
  await assert.rejects(settings.updateAcceptingOrders(request({ kitchenAuth: {}, body: { acceptingOrders: true } }), response()), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 0)
})

test('settings controllers return scoped settings and security data', async t => {
  t.mock.method(Kitchen, 'findByPk', async id => {
    assert.equal(id, 'kitchen-1')
    return { id, acceptingOrders: true, radiusKm: 5, async update(values) { Object.assign(this, values) } }
  })
  t.mock.method(Session, 'findOne', async query => {
    assert.deepEqual(query.where, { kitchenUserId: 'user-1', status: 'active' })
    return null
  })
  t.mock.method(LoginHistory, 'findAll', async () => [])
  const get = response()
  await settings.getKitchenSettings(request(), get)
  assert.equal(get.body.settings.id, 'kitchen-1')
  const accepting = response()
  await settings.updateAcceptingOrders(request({ body: { acceptingOrders: false } }), accepting)
  assert.equal(accepting.body.acceptingOrders, false)
  const security = response()
  await settings.getKitchenSecurityInfo(request(), security)
  assert.equal(security.body.currentSession, null)
  const basic = response()
  await settings.updateKitchenBasicSettings(request({ body: { radiusKm: 10 } }), basic)
  assert.equal(basic.body.radiusKm, 10)
})
