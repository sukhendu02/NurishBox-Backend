import assert from 'node:assert/strict'
import { test } from 'node:test'

// All persistence and payment calls are mocked; no database or gateway is used.
process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'
process.env.RAZORPAY_KEY_ID ||= 'rzp_test_order_module'
process.env.RAZORPAY_KEY_SECRET ||= 'order-module-test-secret'
process.env.JWT_ACCESS_SECRET ||= 'order-module-test-jwt'

const { sequelize } = await import('../../../src/Config/database.js')
const { default: Address } = await import('../../../src/models/address.js')
const { default: Cart } = await import('../../../src/models/cart.js')
const { default: CartItem } = await import('../../../src/models/cartItems.js')
const { default: Order } = await import('../../../src/models/order.js')
const { default: OrderItem } = await import('../../../src/models/orderItem.js')
const { default: Payment } = await import('../../../src/models/payment.js')
const { default: NotificationOutbox } = await import('../../../src/models/notificationOutbox.js')
const { default: Kitchen } = await import('../../../src/models/kitchen.js')
const { default: Coupon } = await import('../../../src/models/coupon.js')
const { User } = await import('../../../src/modules/auth/Models/user.js')
const { razorpay } = await import('../../../src/Config/razorpay.js')
const { generateAccessToken } = await import('../../../src/utils/token.js')
const service = await import('../../../src/modules/order/Service/orderService.js')
const controller = await import('../../../src/modules/order/Controller/orderController.js')
const { default: router } = await import('../../../src/modules/order/Routes/orderRoute.js')

const options = (paymentMethod = 'COD') => ({ addressId: 'address-1', idempotencyKey: 'request-1', paymentMethod })
const address = { id: 'address-1', kitchenId: 'kitchen-1', latitude: 23.2, longitude: 77.4 }
const cart = { id: 'cart-1', appliedCouponId: null, items: [{
  id: 'item-1', quantity: 2,
  product: { id: 'product-1', name: 'Bowl', imageUrl: null, category: 'LUNCH', basePrice: '100', discountPrice: '80', isAvailable: true },
}] }
const response = () => ({
  statusCode: 200, body: null, headers: {}, writes: [], ended: false, headersSent: false,
  status(code) { this.statusCode = code; return this },
  json(body) { this.body = body; return this },
  setHeader(name, value) { this.headers[name] = value },
  flushHeaders() { this.headersSent = true },
  write(chunk) { this.writes.push(chunk) },
  end() { this.ended = true },
})

function mockValidCheckout(t) {
  t.mock.method(Order, 'findOne', async query => {
    assert.deepEqual(query.where, { userId: 'a1b2c3d4-user', idempotencyKey: 'request-1' })
    return null
  })
  t.mock.method(Address, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'address-1', userId: 'a1b2c3d4-user' })
    return address
  })
  t.mock.method(Cart, 'findOne', async query => {
    assert.deepEqual(query.where, { userId: 'a1b2c3d4-user' })
    return cart
  })
  t.mock.method(Kitchen, 'findByPk', async id => {
    assert.equal(id, 'kitchen-1')
    return { latitude: 23.2, longitude: 77.4 }
  })
}

test('order routes require authentication for placement and details, with a tracking route', () => {
  for (const [method, path, layers] of [
    ['post', '/place-order', 2], ['get', '/:orderId', 2], ['get', '/track/:orderId', 2],
    ['post', '/my/:orderId/cancel', 2],
  ]) {
    const route = router.stack.find(layer => layer.route?.path === path && layer.route.methods[method])?.route
    assert.ok(route, `${method.toUpperCase()} ${path} missing`)
    assert.equal(route.stack.length, layers)
  }
})

test('invoice download route authenticates before its user limit and controller', () => {
  const route = router.stack.find(layer => layer.route?.path === '/:orderId/invoice' && layer.route.methods.get)?.route
  assert.ok(route)
  assert.equal(route.stack.length, 3)
  assert.equal(route.stack[0].handle.name, 'authenticate')
})

test('placement validates method, address, and idempotency key before querying', async t => {
  const lookup = t.mock.method(Order, 'findOne', async () => { throw new Error('unexpected query') })
  for (const input of [
    { ...options(), paymentMethod: 'CARD' },
    { ...options(), addressId: null },
    { ...options(), idempotencyKey: null },
  ]) {
    await assert.rejects(service.payandplaceOrderService('user-1', input), { statusCode: 400 })
  }
  assert.equal(lookup.mock.callCount(), 0)
})

test('idempotent COD placement returns the existing order without recreating it', async t => {
  const existing = { id: 'order-1', totalAmt: '190' }
  const find = t.mock.method(Order, 'findOne', async query => {
    assert.deepEqual(query.where, { userId: 'user-1', idempotencyKey: 'request-1' })
    return existing
  })
  const addressLookup = t.mock.method(Address, 'findOne', async () => { throw new Error('unexpected address query') })
  assert.equal(await service.payandplaceOrderService('user-1', options()), existing)
  assert.equal(find.mock.callCount(), 1)
  assert.equal(addressLookup.mock.callCount(), 0)
})

test('idempotent Razorpay placement reuses the saved gateway order', async t => {
  const existing = { id: 'order-1', totalAmt: '190.50', payments: [{ razorpayOrderId: 'rzp-order-1' }] }
  t.mock.method(Order, 'findOne', async () => existing)
  const create = t.mock.method(razorpay.orders, 'create', async () => { throw new Error('unexpected gateway call') })
  const result = await service.payandplaceOrderService('user-1', options('RAZORPAY'))
  assert.equal(result.order, existing)
  assert.equal(result.razorpayOrderId, 'rzp-order-1')
  assert.equal(result.amount, 190.5)
  assert.equal(create.mock.callCount(), 0)
})


test('placement rejects an address outside the user account', async t => {
  t.mock.method(Order, 'findOne', async () => null)
  const findAddress = t.mock.method(Address, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'address-1', userId: 'user-1' })
    return null
  })
  const findCart = t.mock.method(Cart, 'findOne', async () => { throw new Error('unexpected cart query') })
  await assert.rejects(service.payandplaceOrderService('user-1', options()), { statusCode: 404 })
  assert.equal(findAddress.mock.callCount(), 1)
  assert.equal(findCart.mock.callCount(), 0)
})

test('placement rejects an empty cart or unavailable product before a transaction', async t => {
  t.mock.method(Order, 'findOne', async () => null)
  t.mock.method(Address, 'findOne', async () => address)
  const findCart = t.mock.method(Cart, 'findOne', async () => ({ id: 'cart-1', items: [] }))
  const transaction = t.mock.method(sequelize, 'transaction', async () => { throw new Error('unexpected transaction') })
  await assert.rejects(service.payandplaceOrderService('user-1', options()), { statusCode: 400, message: 'Cart is Empty' })
  findCart.mock.restore()
  t.mock.method(Cart, 'findOne', async () => ({ ...cart, items: [{ ...cart.items[0], product: { ...cart.items[0].product, isAvailable: false } }] }))
  await assert.rejects(service.payandplaceOrderService('user-1', options()), { statusCode: 400, message: /unavailable/ })
  assert.equal(transaction.mock.callCount(), 0)
})

test('placement rejects a coupon removed since it was applied to the cart', async t => {
  t.mock.method(Order, 'findOne', async () => null)
  t.mock.method(Address, 'findOne', async () => address)
  t.mock.method(Cart, 'findOne', async () => ({ ...cart, appliedCouponId: 'coupon-1' }))
  t.mock.method(Kitchen, 'findByPk', async () => ({ latitude: 23.2, longitude: 77.4 }))
  t.mock.method(Coupon, 'findByPk', async id => {
    assert.equal(id, 'coupon-1')
    return null
  })
  const transaction = t.mock.method(sequelize, 'transaction', async () => { throw new Error('unexpected transaction') })
  await assert.rejects(service.payandplaceOrderService('user-1', options()), {
    statusCode: 400, message: 'Applied coupon is no longer available.',
  })
  assert.equal(transaction.mock.callCount(), 0)
})

test('COD placement stores priced order, items, payment, and clears the cart in one transaction', async t => {
  mockValidCheckout(t)
  const transactionToken = { id: 'transaction-1' }
  const transaction = t.mock.method(sequelize, 'transaction', async callback => callback(transactionToken))
  const notification = t.mock.method(NotificationOutbox, 'create', async (values, config) => {
    assert.equal(config.transaction, transactionToken)
    assert.deepEqual(values, {
      eventType: 'KITCHEN_ORDER_PLACED',
      payload: { orderId: 'order-1', kitchenId: 'kitchen-1' },
      dedupeKey: 'kitchen-order-placed:order-1',
    })
  })
  const createOrder = t.mock.method(Order, 'create', async (values, config) => {
    assert.equal(config.transaction, transactionToken)
    assert.equal(values.status, 'PLACED')
    assert.equal(values.subtotal, 160)
    assert.equal(values.totalAmt, 190)
    assert.equal(values.kitchenId, 'kitchen-1')
    assert.equal(values.idempotencyKey, 'request-1')
    return { id: 'order-1', kitchenId: values.kitchenId }
  })
  const createItems = t.mock.method(OrderItem, 'bulkCreate', async (items, config) => {
    assert.equal(config.transaction, transactionToken)
    assert.deepEqual(items.map(({ productId, quantity, unitPrice, totalPrice, orderId }) =>
      ({ productId, quantity, unitPrice, totalPrice, orderId })),
    [{ productId: 'product-1', quantity: 2, unitPrice: 80, totalPrice: 160, orderId: 'order-1' }])
  })
  const createPayment = t.mock.method(Payment, 'create', async (values, config) => {
    assert.equal(config.transaction, transactionToken)
    assert.equal(values.method, 'COD')
    assert.equal(values.amount, 190)
  })
  const clear = t.mock.method(CartItem, 'destroy', async config => {
    assert.deepEqual(config.where, { cartId: 'cart-1' })
    assert.equal(config.transaction, transactionToken)
  })
  const fullOrder = { id: 'order-1', items: [], payment: { method: 'COD' } }
  t.mock.method(Order, 'findByPk', async id => {
    assert.equal(id, 'order-1')
    return fullOrder
  })
  assert.equal(await service.payandplaceOrderService('a1b2c3d4-user', options()), fullOrder)
  for (const mock of [transaction, createOrder, createItems, createPayment, clear]) assert.equal(mock.mock.callCount(), 1)
  assert.equal(notification.mock.callCount(), 1)
})

test('Razorpay placement uses paise and leaves cart items until payment succeeds', async t => {
  mockValidCheckout(t)
  const gateway = t.mock.method(razorpay.orders, 'create', async request => {
    assert.equal(request.amount, 19000)
    assert.equal(request.currency, 'INR')
    assert.deepEqual(request.notes, { userId: 'a1b2c3d4-user', idempotencyKey: 'request-1' })
    return { id: 'rzp-order-1' }
  })
  t.mock.method(sequelize, 'transaction', async callback => callback({ id: 'transaction-1' }))
  t.mock.method(Order, 'create', async values => {
    assert.equal(values.status, 'PENDING')
    assert.equal(values.placedAt, null)
    return { id: 'order-1' }
  })
  t.mock.method(OrderItem, 'bulkCreate', async () => {})
  const payment = t.mock.method(Payment, 'create', async values => {
    assert.equal(values.method, 'RAZORPAY')
    assert.equal(values.razorpayOrderId, 'rzp-order-1')
  })
  const clear = t.mock.method(CartItem, 'destroy', async () => { throw new Error('cart cleared early') })
  const fullOrder = { id: 'order-1', payment: { method: 'RAZORPAY' } }
  t.mock.method(Order, 'findByPk', async () => fullOrder)
  const result = await service.payandplaceOrderService('a1b2c3d4-user', options('RAZORPAY'))
  assert.equal(result.order, fullOrder)
  assert.equal(result.razorpayOrderId, 'rzp-order-1')
  assert.equal(result.amount, 190)
  assert.equal(gateway.mock.callCount(), 1)
  assert.equal(payment.mock.callCount(), 1)
  assert.equal(clear.mock.callCount(), 0)
})

test('order details are scoped to the user and missing orders return 404', async t => {
  const find = t.mock.method(Order, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'order-1', userId: 'user-1' })
    if (query.include) {
      assert.deepEqual(query.include.map(entry => entry.as), ['items', 'payments', 'address'])
      return { id: 'order-1', status: 'PLACED', payments: [{ method: 'COD', status: 'PENDING' }] }
    }
    return { id: 'order-1', status: 'PLACED' }
  })
  const details = await service.getOrderDetailsService('user-1', { orderId: 'order-1' })
  assert.equal(details.id, 'order-1')
  assert.equal(details.paymentMethod, 'COD')
  find.mock.restore()
  t.mock.method(Order, 'findOne', async () => null)
  await assert.rejects(service.getOrderDetailsService('user-1', { orderId: 'order-1' }), { statusCode: 404 })
})

test('ownership lookup and terminal status checks use the order status rules', async t => {
  t.mock.method(Order, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'order-1', userId: 'user-1' })
    return { id: 'order-1' }
  })
  assert.deepEqual(await service.verifyOrderOwnership('order-1', 'user-1'), { id: 'order-1' })
  assert.equal(service.isTerminal('DELIVERED'), true)
  assert.equal(service.isTerminal('CANCELLED'), true)
  assert.equal(service.isTerminal('PREPARING'), false)
})

test('placement controller passes request identity, key, and method to the service', async t => {
  t.mock.method(Order, 'findOne', async query => {
    assert.deepEqual(query.where, { userId: 'user-1', idempotencyKey: 'request-1' })
    return { id: 'order-1' }
  })
  const res = response()
  await controller.placeOrder({ user: { id: 'user-1' }, headers: { 'x-idempotency-key': 'request-1' }, body: { addressId: 'address-1', paymentMethod: 'COD', specialInstructions: 'Less spice' } }, res)
  assert.equal(res.statusCode, 201)
  assert.deepEqual(res.body, { success: true, data: { id: 'order-1' } })
})

test('tracking rejects a missing or invalid access token before order lookup', async t => {
  const find = t.mock.method(Order, 'findOne', async () => { throw new Error('unexpected order query') })
  const noToken = response()
  await controller.trackOrder({ params: { orderId: 'order-1' }, query: {} }, noToken)
  assert.equal(noToken.statusCode, 401)
  const invalid = response()
  await controller.trackOrder({ params: { orderId: 'order-1' }, query: { token: 'invalid' } }, invalid)
  assert.equal(invalid.statusCode, 401)
  assert.equal(find.mock.callCount(), 0)
})

test('tracking sends a terminal order status and closes the event stream', async t => {
  const token = generateAccessToken({ id: 'user-1', phone: '9999999999', role: 'USER' })
  t.mock.method(User, 'findByPk', async id => ({ id }))
  t.mock.method(Order, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'order-1', userId: 'user-1' })
    return { status: 'DELIVERED' }
  })
  const res = response()
  await controller.trackOrder({ params: { orderId: 'order-1' }, query: { token } }, res)
  assert.equal(res.headers['Content-Type'], 'text/event-stream')
  assert.match(res.writes.join(''), /"status":"DELIVERED","isFinal":true/)
  assert.equal(res.ended, true)
})
