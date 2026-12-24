import assert from 'node:assert/strict'
import { createHmac } from 'node:crypto'
import { test } from 'node:test'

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
const { default: OrderItem } = await import('../../../src/models/orderItem.js')
const { default: Coupon } = await import('../../../src/models/coupon.js')
const { default: CouponRedemption } = await import('../../../src/models/couponRedemption.js')
const { default: NotificationOutbox } = await import('../../../src/models/notificationOutbox.js')
const { razorpay } = await import('../../../src/Config/razorpay.js')
const service = await import('../../../src/modules/payment/Service/paymentService.js')
const { confirmCapturedPayment } = await import('../../../src/modules/payment/Service/confirmPayment.js')
const { validHmac } = await import('../../../src/modules/payment/Service/paymentProvider.js')

const sign = (body, secret) => createHmac('sha256', secret).update(body).digest('hex')
const providerPayment = (status = 'captured') => ({
  id: 'pay-1', order_id: 'rzp-order-1', amount: 19050, currency: 'INR', status,
})
const order = (overrides = {}) => ({
  id: 'order-1', userId: 'user-1', kitchenId: 'kitchen-1', status: 'PENDING', totalAmt: '190.50',
  subtotal: '180.50', createdAt: new Date(Date.now() - 20_000),
  paymentExpiresAt: new Date(Date.now() + 240_000), couponId: null,
  async update(values) { Object.assign(this, values) }, ...overrides,
})
const attempt = (overrides = {}) => ({
  id: 'attempt-1', orderId: 'order-1', method: 'RAZORPAY', status: 'PENDING',
  amount: '190.50', razorpayOrderId: 'rzp-order-1', razorpayPaymentId: null,
  async update(values) { Object.assign(this, values) }, ...overrides,
})
const webhook = (event, entity) => Buffer.from(JSON.stringify({
  event, payload: event === 'refund.processed'
    ? { refund: { entity } }
    : { payment: { entity } },
}))
const mockTransaction = t => {
  t.mock.method(NotificationOutbox, 'create', async () => {})
  return t.mock.method(sequelize, 'transaction', async callback =>
    callback({ LOCK: { UPDATE: 'UPDATE' } }))
}

test('HMAC comparison accepts the exact digest and rejects malformed signatures', () => {
  const body = Buffer.from('{"event":"payment.captured"}')
  assert.equal(validHmac(body, sign(body, process.env.RAZORPAY_WEBHOOK_SECRET), process.env.RAZORPAY_WEBHOOK_SECRET), true)
  assert.equal(validHmac(body, 'bad', process.env.RAZORPAY_WEBHOOK_SECRET), false)
})

test('verify rejects a valid signature when Razorpay reports authorized, not captured', async t => {
  t.mock.method(Order, 'findOne', async () => order())
  t.mock.method(Payment, 'findOne', async () => attempt({ razorpayOrderId: 'rzp-order-1' }))
  t.mock.method(razorpay.payments, 'fetch', async () => providerPayment('authorized'))
  const tx = mockTransaction(t)
  await assert.rejects(service.verifyPaymentService('user-1', {
    orderId: 'order-1', razorpayOrderId: 'rzp-order-1', razorpayPaymentId: 'pay-1',
    razorpaySignature: sign('rzp-order-1|pay-1', process.env.RAZORPAY_KEY_SECRET),
  }), { code: 'PAYMENT_PROCESSING' })
  assert.equal(tx.mock.callCount(), 0)
})

test('verify checks ownership, stored order ID, signature and provider amount', async t => {
  const findOrder = t.mock.method(Order, 'findOne', async () => null)
  const details = { orderId: 'order-1', razorpayOrderId: 'rzp-order-1', razorpayPaymentId: 'pay-1',
    razorpaySignature: sign('rzp-order-1|pay-1', process.env.RAZORPAY_KEY_SECRET) }
  await assert.rejects(service.verifyPaymentService('user-1', details), { statusCode: 404 })
  findOrder.mock.mockImplementation(async () => order())
  const findPayment = t.mock.method(Payment, 'findOne', async () => null)
  await assert.rejects(service.verifyPaymentService('user-1', details), { statusCode: 400 })
  findPayment.mock.mockImplementation(async () => attempt())
  await assert.rejects(service.verifyPaymentService('user-1', { ...details, razorpaySignature: 'bad' }), { statusCode: 400 })
  t.mock.method(razorpay.payments, 'fetch', async () => ({ ...providerPayment(), amount: 1 }))
  await assert.rejects(service.verifyPaymentService('user-1', details), { code: 'PAYMENT_MISMATCH' })
})

test('captured payment claims the placeholder and places once', async t => {
  const current = order()
  const initial = attempt()
  const tx = mockTransaction(t)
  t.mock.method(Order, 'findByPk', async () => current)
  t.mock.method(Payment, 'findOne', async query => {
    if (query.where.razorpayPaymentId === 'pay-1') return null
    return initial
  })
  t.mock.method(Cart, 'findOne', async () => null)
  const result = await confirmCapturedPayment({ orderId: 'order-1', providerPayment: providerPayment() })
  assert.equal(result.outcome, 'PLACED')
  assert.equal(current.status, 'PLACED')
  assert.equal(initial.status, 'PAID')
  assert.equal(initial.razorpayPaymentId, 'pay-1')
  assert.equal(tx.mock.callCount(), 1)
  assert.deepEqual(NotificationOutbox.create.mock.calls[0].arguments[0], {
    eventType: 'KITCHEN_ORDER_PLACED',
    payload: { orderId: 'order-1', kitchenId: 'kitchen-1' },
    dedupeKey: 'kitchen-order-placed:order-1',
  })
  const replay = await confirmCapturedPayment({ orderId: 'order-1', providerPayment: providerPayment() })
  assert.equal(replay.outcome, 'ALREADY_PLACED')
  assert.equal(NotificationOutbox.create.mock.callCount(), 1)
})

test('a captured payment after expiry creates one durable refund intent', async t => {
  const current = order({ paymentExpiresAt: new Date(Date.now() - 1) })
  const initial = attempt()
  mockTransaction(t)
  t.mock.method(Order, 'findByPk', async () => current)
  t.mock.method(Payment, 'findOne', async query => query.where.razorpayPaymentId === 'pay-1' ? null : initial)
  const createRefund = t.mock.method(Refund, 'findOrCreate', async () => [{ id: 'refund-1' }, true])
  const result = await confirmCapturedPayment({ orderId: 'order-1', providerPayment: providerPayment() })
  assert.equal(result.outcome, 'REFUND_PENDING')
  assert.equal(current.status, 'CANCELLED')
  assert.equal(initial.status, 'REFUND_PENDING')
  assert.equal(createRefund.mock.callCount(), 1)
  assert.equal(createRefund.mock.calls[0].arguments[0].defaults.reason, 'PAYMENT_EXPIRED')
})

test('a second capture cannot replace a successful payment', async t => {
  const current = order({ status: 'PLACED' })
  const additional = attempt({ id: 'attempt-2', razorpayPaymentId: 'pay-1' })
  mockTransaction(t)
  t.mock.method(Order, 'findByPk', async () => current)
  t.mock.method(Payment, 'findOne', async query => query.where.razorpayPaymentId === 'pay-1' ? additional : attempt())
  t.mock.method(Refund, 'findOrCreate', async () => [{ id: 'refund-2' }, true])
  const result = await confirmCapturedPayment({ orderId: 'order-1', providerPayment: providerPayment() })
  assert.equal(result.outcome, 'REFUND_PENDING')
  assert.equal(current.status, 'PLACED')
  assert.equal(additional.status, 'REFUND_PENDING')
})

test('confirmation leaves an edited cart item intact', async t => {
  const current = order()
  const initial = attempt()
  mockTransaction(t)
  t.mock.method(Order, 'findByPk', async () => current)
  t.mock.method(Payment, 'findOne', async query => query.where.razorpayPaymentId === 'pay-1' ? null : initial)
  t.mock.method(Cart, 'findOne', async () => ({ id: 'cart-1', appliedCouponId: null }))
  t.mock.method(OrderItem, 'findAll', async () => [{ productId: 'product-1', quantity: 2 }])
  t.mock.method(CartItem, 'findAll', async () => [{ id: 'cart-item-1', productId: 'product-1', quantity: 3, updatedAt: new Date() }])
  const destroy = t.mock.method(CartItem, 'destroy', async () => 1)
  await confirmCapturedPayment({ orderId: 'order-1', providerPayment: providerPayment() })
  assert.equal(destroy.mock.callCount(), 0)
})

test('invalid coupon cancels a captured order and records a refund intent', async t => {
  const current = order({ couponId: 'coupon-1' })
  const initial = attempt()
  mockTransaction(t)
  t.mock.method(Order, 'findByPk', async () => current)
  t.mock.method(Payment, 'findOne', async query => query.where.razorpayPaymentId === 'pay-1' ? null : initial)
  t.mock.method(Coupon, 'findByPk', async () => ({ isActive: false }))
  t.mock.method(Refund, 'findOrCreate', async () => [{ id: 'refund-1' }, true])
  const result = await confirmCapturedPayment({ orderId: 'order-1', providerPayment: providerPayment() })
  assert.equal(result.outcome, 'REFUND_PENDING')
  assert.equal(current.cancellationReason, 'COUPON_INVALID')
  assert.equal(initial.status, 'REFUND_PENDING')
})

test('webhook verifies the raw signature before payment lookup', async t => {
  const lookup = t.mock.method(Payment, 'findOne', async () => { throw Error('unexpected lookup') })
  await assert.rejects(service.handleWebhookService(webhook('payment.captured', providerPayment()), 'bad'), { statusCode: 400 })
  assert.equal(lookup.mock.callCount(), 0)
})

test('captured webhook uses provider evidence and the same confirmation transition', async t => {
  const current = order()
  const initial = attempt()
  mockTransaction(t)
  t.mock.method(Payment, 'findOne', async query => {
    if (query.where.razorpayPaymentId === 'pay-1') return null
    return initial
  })
  t.mock.method(Order, 'findByPk', async () => current)
  t.mock.method(razorpay.payments, 'fetch', async () => providerPayment())
  t.mock.method(Cart, 'findOne', async () => null)
  const body = webhook('payment.captured', providerPayment())
  assert.deepEqual(await service.handleWebhookService(body, sign(body, process.env.RAZORPAY_WEBHOOK_SECRET)), { received: true })
  assert.equal(current.status, 'PLACED')
  assert.equal(initial.status, 'PAID')
})

test('failed attempt cannot downgrade an already paid attempt', async t => {
  const current = order({ status: 'PLACED' })
  const paid = attempt({ status: 'PAID', razorpayPaymentId: 'pay-1' })
  mockTransaction(t)
  t.mock.method(Order, 'findByPk', async () => current)
  t.mock.method(Payment, 'findOne', async query =>
    query.where.razorpayPaymentId === 'pay-1' ? paid : attempt())
  t.mock.method(razorpay.orders, 'fetchPayments', async () => ({ count: 0, items: [] }))
  const body = webhook('payment.failed', { id: 'pay-1', order_id: 'rzp-order-1' })
  await service.handleWebhookService(body, sign(body, process.env.RAZORPAY_WEBHOOK_SECRET))
  assert.equal(paid.status, 'PAID')
  assert.equal(current.status, 'PLACED')
})

test('processed refund on a cancelled order leaves the order cancelled', async t => {
  const current = order({ status: 'CANCELLED' })
  const captured = attempt({ status: 'REFUND_PENDING', razorpayPaymentId: 'pay-1' })
  mockTransaction(t)
  t.mock.method(Payment, 'findOne', async () => captured)
  t.mock.method(Payment, 'findByPk', async () => captured)
  t.mock.method(Order, 'findByPk', async () => current)
  t.mock.method(Refund, 'findOne', async () => null)
  const refund = { id: 'refund-1', paymentId: captured.id, amount: captured.amount, status: 'PENDING',
    async update(values) { Object.assign(this, values) } }
  t.mock.method(Refund, 'findOrCreate', async () => [refund, true])
  t.mock.method(Refund, 'findByPk', async () => refund)
  const body = webhook('refund.processed', { id: 'rfnd-1', payment_id: 'pay-1', amount: 19050 })
  await service.handleWebhookService(body, sign(body, process.env.RAZORPAY_WEBHOOK_SECRET))
  assert.equal(captured.status, 'REFUNDED')
  assert.equal(current.status, 'CANCELLED')
})

test('payment and refund models keep provider IDs unique', () => {
  assert.ok(Payment.options.indexes.some(index => index.unique && index.fields.includes('razorpay_payment_id')))
  assert.equal(Refund.rawAttributes.razorpayRefundId.unique, true)
  assert.equal(Refund.rawAttributes.operationKey.unique, true)
})
