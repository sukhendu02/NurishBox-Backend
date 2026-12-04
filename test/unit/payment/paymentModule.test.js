import assert from 'node:assert/strict'
import { createHmac } from 'node:crypto'
import { test } from 'node:test'

// No database or Razorpay network calls are made in this suite.
process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'
process.env.RAZORPAY_KEY_ID = 'rzp_test_payment_module'
process.env.RAZORPAY_KEY_SECRET = 'payment-module-test-secret'
process.env.RAZORPAY_WEBHOOK_SECRET = 'payment-module-webhook-secret'

const { sequelize } = await import('../../../src/Config/database.js')
const { default: Order } = await import('../../../src/models/order.js')
const { default: Payment } = await import('../../../src/models/payment.js')
const { default: Refund } = await import('../../../src/models/refund.js')
const { default: Cart } = await import('../../../src/models/cart.js')
const { default: CartItem } = await import('../../../src/models/cartItems.js')
const { default: CouponRedemption } = await import('../../../src/models/couponRedemption.js')
const { razorpay } = await import('../../../src/Config/razorpay.js')
const service = await import('../../../src/modules/payment/Service/paymentService.js')
const controller = await import('../../../src/modules/payment/Controller/paymentController.js')
const { default: paymentRouter } = await import('../../../src/modules/payment/Route/paymentRoute.js')
const { default: webhookRouter } = await import('../../../src/modules/payment/Route/webhookRoute.js')

const signature = (body, secret) => createHmac('sha256', secret).update(body).digest('hex')
const response = () => ({
  statusCode: 200, body: null,
  status(code) { this.statusCode = code; return this },
  json(body) { this.body = body; return this },
})
const paymentDetails = (overrides = {}) => ({
  orderId: 'order-1', razorpayOrderId: 'rzp-order-1', razorpayPaymentId: 'rzp-payment-1',
  razorpaySignature: signature('rzp-order-1|rzp-payment-1', process.env.RAZORPAY_KEY_SECRET),
  ...overrides,
})
const webhook = (event, entity) => Buffer.from(JSON.stringify({ event, payload: {
  payment: { entity: event === 'refund.processed' ? { order_id: 'rzp-order-1' } : entity },
  refund: { entity: event === 'refund.processed' ? entity : undefined },
} }))

test('refund model links each refund to one payment and deduplicates internal and provider operations', () => {
  assert.equal(Refund.tableName, 'refunds')
  assert.equal(Refund.rawAttributes.paymentId.allowNull, false)
  assert.equal(Refund.rawAttributes.operationKey.unique, true)
  assert.equal(Refund.rawAttributes.razorpayRefundId.unique, true)
  assert.equal(Refund.rawAttributes.amount.allowNull, false)
  assert.deepEqual(Refund.rawAttributes.status.values, ['PENDING', 'PROCESSING', 'PROCESSED', 'FAILED'])
  assert.deepEqual(Refund.rawAttributes.reason.values, [
    'PAYMENT_EXPIRED', 'ORDER_CANCELLED', 'DUPLICATE_PAYMENT', 'CUSTOMER_COMPLAINT', 'OTHER',
  ])
  assert.equal(typeof Refund.associate, 'function')
})

test('payment routes protect create and verify; webhook uses raw body', () => {
  for (const path of ['/create-order', '/verify']) {
    const route = paymentRouter.stack.find(layer => layer.route?.path === path)?.route
    assert.ok(route)
    assert.equal(route.methods.post, true)
    assert.equal(route.stack.length, 2)
  }
  const route = webhookRouter.stack.find(layer => layer.route?.path === '/')?.route
  assert.ok(route)
  assert.equal(route.methods.post, true)
  assert.equal(route.stack.length, 2)
})

test('fetchFullOrder returns the order with item, payment, and address relations', async t => {
  const full = { id: 'order-1', items: [], payment: {}, address: {} }
  t.mock.method(Order, 'findByPk', async (id, query) => {
    assert.equal(id, 'order-1')
    assert.deepEqual(query.include.map(entry => entry.as), ['items', 'payment', 'address'])
    return full
  })
  assert.equal(await service.fetchFullOrder('order-1'), full)
})

test('createPaymentOrderService rejects missing orders and payment records', async t => {
  const find = t.mock.method(Order, 'findOne', async query => {
    assert.deepEqual(query.where, { userId: 'user-1', id: 'order-1', status: 'PENDING' })
    return null
  })
  await assert.rejects(service.createPaymentOrderService('user-1', 'order-1'), { statusCode: 404 })
  find.mock.restore()
  t.mock.method(Order, 'findOne', async () => ({ id: 'order-1', payment: null }))
  await assert.rejects(service.createPaymentOrderService('user-1', 'order-1'), { statusCode: 400 })
})

test('createPaymentOrderService reuses a saved Razorpay order', async t => {
  t.mock.method(Order, 'findOne', async () => ({ id: 'order-1', totalAmt: '190.50', payment: { razorpayOrderId: 'rzp-order-1' } }))
  const full = { id: 'order-1' }
  t.mock.method(Order, 'findByPk', async () => full)
  const create = t.mock.method(razorpay.orders, 'create', async () => { throw new Error('unexpected gateway call') })
  const result = await service.createPaymentOrderService('user-1', 'order-1')
  assert.equal(result.razorpayOrderId, 'rzp-order-1')
  assert.equal(result.amount, 190.5)
  assert.equal(result.order, full)
  assert.equal(create.mock.callCount(), 0)
})

test('createPaymentOrderService creates a gateway order in paise and saves its ID', async t => {
  const update = t.mock.fn(async () => {})
  t.mock.method(Order, 'findOne', async () => ({ id: 'order-1', orderNumber: 'NB-1', totalAmt: '190.50', payment: { update } }))
  const create = t.mock.method(razorpay.orders, 'create', async request => {
    assert.equal(request.amount, 19050)
    assert.equal(request.receipt, 'rcpt_NB-1')
    assert.deepEqual(request.notes, { orderId: 'order-1', userId: 'user-1' })
    return { id: 'rzp-order-1' }
  })
  const full = { id: 'order-1' }
  t.mock.method(Order, 'findByPk', async () => full)
  const result = await service.createPaymentOrderService('user-1', 'order-1')
  assert.deepEqual(update.mock.calls[0].arguments[0], { razorpayOrderId: 'rzp-order-1' })
  assert.equal(result.order, full)
  assert.equal(create.mock.callCount(), 1)
})

test('verifyPaymentService rejects incomplete details and orders outside the user account', async t => {
  const find = t.mock.method(Order, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'order-1', userId: 'user-1' })
    return null
  })
  await assert.rejects(service.verifyPaymentService('user-1', paymentDetails({ razorpaySignature: null })), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 0)
  await assert.rejects(service.verifyPaymentService('user-1', paymentDetails()), { statusCode: 404 })
})

test('verifyPaymentService rejects bad signatures and a different stored Razorpay order', async t => {
  t.mock.method(Order, 'findOne', async () => ({ id: 'order-1', payment: { status: 'PENDING', razorpayOrderId: 'rzp-order-1' } }))
  const transaction = t.mock.method(sequelize, 'transaction', async () => { throw new Error('unexpected transaction') })
  await assert.rejects(service.verifyPaymentService('user-1', paymentDetails({ razorpaySignature: 'bad' })), { statusCode: 400 })
  await assert.rejects(service.verifyPaymentService('user-1', paymentDetails({
    razorpayOrderId: 'other-order',
    razorpaySignature: signature('other-order|rzp-payment-1', process.env.RAZORPAY_KEY_SECRET),
  })), { statusCode: 400 })
  assert.equal(transaction.mock.callCount(), 0)
})

test('verifyPaymentService is idempotent when the payment is already paid', async t => {
  t.mock.method(Order, 'findOne', async () => ({ id: 'order-1', payment: { status: 'PAID', razorpayOrderId: 'rzp-order-1' } }))
  const full = { id: 'order-1', payment: { status: 'PAID' } }
  t.mock.method(Order, 'findByPk', async () => full)
  const transaction = t.mock.method(sequelize, 'transaction', async () => { throw new Error('unexpected transaction') })
  assert.equal(await service.verifyPaymentService('user-1', paymentDetails()), full)
  assert.equal(transaction.mock.callCount(), 0)
})

test('valid payment verification updates payment and order and clears the user cart', async t => {
  t.mock.method(Order, 'findOne', async () => ({ id: 'order-1', payment: { status: 'PENDING', razorpayOrderId: 'rzp-order-1' }, couponId: null }))
  const transactionToken = { id: 'transaction-1' }
  t.mock.method(sequelize, 'transaction', async callback => callback(transactionToken))
  const paymentUpdate = t.mock.method(Payment, 'update', async (values, query) => {
    assert.equal(values.status, 'PAID')
    assert.equal(values.razorpayPaymentId, 'rzp-payment-1')
    assert.deepEqual(query.where, { orderId: 'order-1' })
    assert.equal(query.transaction, transactionToken)
  })
  const orderUpdate = t.mock.method(Order, 'update', async (values, query) => {
    assert.equal(values.status, 'PLACED')
    assert.deepEqual(query.where, { id: 'order-1' })
  })
  t.mock.method(Cart, 'findOne', async query => {
    assert.deepEqual(query.where, { userId: 'user-1' })
    return { id: 'cart-1' }
  })
  const clear = t.mock.method(CartItem, 'destroy', async query => {
    assert.deepEqual(query.where, { cartId: 'cart-1' })
    assert.equal(query.transaction, transactionToken)
  })
  const full = { id: 'order-1', payment: { status: 'PAID' } }
  t.mock.method(Order, 'findByPk', async () => full)
  assert.equal(await service.verifyPaymentService('user-1', paymentDetails()), full)
  for (const mock of [paymentUpdate, orderUpdate, clear]) assert.equal(mock.mock.callCount(), 1)
})

test('valid payment verification tolerates an already removed cart', async t => {
  t.mock.method(Order, 'findOne', async () => ({ id: 'order-1', payment: { status: 'PENDING', razorpayOrderId: 'rzp-order-1' }, couponId: null }))
  t.mock.method(sequelize, 'transaction', async callback => callback({}))
  t.mock.method(Payment, 'update', async () => {})
  t.mock.method(Order, 'update', async () => {})
  t.mock.method(Cart, 'findOne', async () => null)
  const clear = t.mock.method(CartItem, 'destroy', async () => { throw new Error('unexpected cart clear') })
  t.mock.method(Order, 'findByPk', async () => ({ id: 'order-1' }))
  assert.deepEqual(await service.verifyPaymentService('user-1', paymentDetails()), { id: 'order-1' })
  assert.equal(clear.mock.callCount(), 0)
})

test('valid payment verification records an active coupon redemption once', async t => {
  t.mock.method(Order, 'findOne', async () => ({
    id: 'order-1', payment: { status: 'PENDING', razorpayOrderId: 'rzp-order-1' },
    couponId: 'coupon-1', couponDiscountAmount: 20,
  }))
  t.mock.method(sequelize, 'transaction', async callback => callback({ id: 'transaction-1' }))
  t.mock.method(Payment, 'update', async () => {})
  t.mock.method(Order, 'update', async () => {})
  t.mock.method(CouponRedemption, 'findOne', async () => null)
  const redemption = t.mock.method(CouponRedemption, 'create', async values => {
    assert.deepEqual(values, {
      couponId: 'coupon-1', userId: 'user-1', orderId: 'order-1',
      discountAmount: 20, status: 'ACTIVE',
    })
  })
  const clearCoupon = t.mock.method(Cart, 'update', async values => {
    assert.deepEqual(values, { appliedCouponId: null })
  })
  t.mock.method(Cart, 'findOne', async () => null)
  t.mock.method(Order, 'findByPk', async () => ({ id: 'order-1' }))
  await service.verifyPaymentService('user-1', paymentDetails())
  assert.equal(redemption.mock.callCount(), 1)
  assert.equal(clearCoupon.mock.callCount(), 1)
})

test('webhook rejects an invalid signature before querying payment', async t => {
  const find = t.mock.method(Payment, 'findOne', async () => { throw new Error('unexpected query') })
  await assert.rejects(service.handleWebhookService(webhook('payment.captured', { order_id: 'rzp-order-1' }), 'bad'), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 0)
})

test('captured webhook marks payment and order paid and clears the cart', async t => {
  const raw = webhook('payment.captured', { order_id: 'rzp-order-1', id: 'rzp-payment-1' })
  const update = t.mock.fn(async values => { assert.equal(values.status, 'PAID') })
  t.mock.method(Payment, 'findOne', async query => {
    assert.deepEqual(query.where, { razorpayOrderId: 'rzp-order-1' })
    return { orderId: 'order-1', status: 'PENDING', update }
  })
  t.mock.method(sequelize, 'transaction', async callback => callback({ id: 'transaction-1' }))
  const orderUpdate = t.mock.method(Order, 'update', async values => { assert.equal(values.status, 'PLACED') })
  t.mock.method(Order, 'findByPk', async () => ({ id: 'order-1', userId: 'user-1', couponId: null }))
  t.mock.method(Cart, 'findOne', async () => ({ id: 'cart-1' }))
  const clear = t.mock.method(CartItem, 'destroy', async query => { assert.deepEqual(query.where, { cartId: 'cart-1' }) })
  assert.deepEqual(await service.handleWebhookService(raw, signature(raw, process.env.RAZORPAY_WEBHOOK_SECRET)), { received: true })
  assert.equal(update.mock.callCount(), 1)
  assert.equal(orderUpdate.mock.callCount(), 1)
  assert.equal(clear.mock.callCount(), 1)
})

test('duplicate captured webhook acknowledges without changing payment twice', async t => {
  const raw = webhook('payment.captured', { order_id: 'rzp-order-1', id: 'rzp-payment-1' })
  const update = t.mock.fn(async () => {})
  t.mock.method(Payment, 'findOne', async () => ({ status: 'PAID', update }))
  assert.deepEqual(await service.handleWebhookService(raw, signature(raw, process.env.RAZORPAY_WEBHOOK_SECRET)), { received: true })
  assert.equal(update.mock.callCount(), 0)
})

test('failed webhook records the failure only for a pending payment', async t => {
  const raw = webhook('payment.failed', { order_id: 'rzp-order-1', error_description: 'Card declined' })
  const update = t.mock.fn(async values => {
    assert.equal(values.status, 'FAILED')
    assert.equal(values.failureMessage, 'Card declined')
  })
  t.mock.method(Payment, 'findOne', async () => ({ status: 'PENDING', update }))
  assert.deepEqual(await service.handleWebhookService(raw, signature(raw, process.env.RAZORPAY_WEBHOOK_SECRET)), { received: true })
  assert.equal(update.mock.callCount(), 1)
})

test('refund webhook converts paise to rupees and updates order status', async t => {
  const raw = webhook('refund.processed', { id: 'refund-1', amount: 1250 })
  const update = t.mock.fn(async values => {
    assert.equal(values.status, 'REFUNDED')
    assert.equal(values.refundId, 'refund-1')
    assert.equal(values.refundAmt, 12.5)
  })
  t.mock.method(Payment, 'findOne', async () => ({ orderId: 'order-1', update }))
  t.mock.method(sequelize, 'transaction', async callback => callback({}))
  const orderUpdate = t.mock.method(Order, 'update', async values => { assert.equal(values.status, 'REFUNDED') })
  assert.deepEqual(await service.handleWebhookService(raw, signature(raw, process.env.RAZORPAY_WEBHOOK_SECRET)), { received: true })
  assert.equal(update.mock.callCount(), 1)
  assert.equal(orderUpdate.mock.callCount(), 1)
})

test('webhook controller requires a signature', async t => {
  const find = t.mock.method(Payment, 'findOne', async () => { throw new Error('unexpected query') })
  const res = response()
  await controller.razorpayWebhook({ headers: {}, body: Buffer.from('{}') }, res)
  assert.equal(res.statusCode, 400)
  assert.equal(find.mock.callCount(), 0)
})
