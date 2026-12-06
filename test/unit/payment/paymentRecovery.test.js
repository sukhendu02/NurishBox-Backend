import assert from 'node:assert/strict'
import { test } from 'node:test'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'
process.env.RAZORPAY_KEY_ID = 'rzp_test_recovery'
process.env.RAZORPAY_KEY_SECRET = 'recovery-test-secret'

const { sequelize } = await import('../../../src/Config/database.js')
const { razorpay } = await import('../../../src/Config/razorpay.js')
const { default: Order } = await import('../../../src/models/order.js')
const { default: Payment } = await import('../../../src/models/payment.js')
const { default: Refund } = await import('../../../src/models/refund.js')
const recovery = await import('../../../src/modules/payment/Service/paymentRecovery.js')
const { default: router } = await import('../../../src/modules/payment/Route/paymentRoute.js')

const order = (patch = {}) => ({
  id: 'order-1', userId: 'user-1', orderNumber: 'NB-1', status: 'PENDING',
  totalAmt: '190.50', paymentExpiresAt: new Date(Date.now() + 240_000),
  paymentRetryLeaseUntil: null,
  async update(values) { Object.assign(this, values) }, ...patch,
})
const payment = (patch = {}) => ({
  id: 'attempt-1', orderId: 'order-1', method: 'RAZORPAY', status: 'PENDING',
  amount: '190.50', razorpayOrderId: 'rzp-order-1', razorpayPaymentId: null,
  async update(values) { Object.assign(this, values) }, ...patch,
})
const provider = (status = 'failed') => ({ id: 'pay-1', order_id: 'rzp-order-1',
  amount: 19050, currency: 'INR', status })
const transaction = t => t.mock.method(sequelize, 'transaction', async callback =>
  callback({ LOCK: { UPDATE: 'UPDATE' } }))

test('retry route is authenticated and the broken create-order route is gone', () => {
  const retry = router.stack.find(layer => layer.route?.path === '/:orderId/retry')?.route
  assert.equal(retry?.stack.length, 2)
  const release = router.stack.find(layer => layer.route?.path === '/:orderId/retry/release')?.route
  assert.equal(release?.stack.length, 2)
  assert.equal(router.stack.some(layer => layer.route?.path === '/create-order'), false)
})

test('retry rejects another user before provider access', async t => {
  t.mock.method(Order, 'findOne', async () => null)
  const fetch = t.mock.method(razorpay.orders, 'fetchPayments', async () => { throw Error('unexpected') })
  await assert.rejects(recovery.retryPayment('other-user', 'order-1'), { statusCode: 404 })
  assert.equal(fetch.mock.callCount(), 0)
})

test('retry reuses original provider order and stores a short lease', async t => {
  const current = order()
  const original = payment()
  transaction(t)
  t.mock.method(Order, 'findOne', async () => current)
  t.mock.method(Order, 'findByPk', async () => current)
  t.mock.method(Payment, 'findOne', async () => original)
  t.mock.method(Payment, 'count', async () => 0)
  t.mock.method(razorpay.orders, 'fetchPayments', async () => ({ count: 0, items: [] }))
  const result = await recovery.retryPayment('user-1', current.id)
  assert.equal(result.razorpayOrderId, original.razorpayOrderId)
  assert.equal(result.amount, 190.5)
  assert.ok(current.paymentRetryLeaseUntil > new Date())
  assert.equal(result.retryLeaseUntil, current.paymentRetryLeaseUntil.toISOString())
  await assert.rejects(recovery.retryPayment('user-1', current.id), { code: 'PAYMENT_CHECKOUT_ACTIVE' })
})

test('closing checkout releases only the matching lease on the owned pending order', async t => {
  const lease = new Date(Date.now() + 30_000).toISOString()
  const update = t.mock.method(Order, 'update', async (values, options) => {
    assert.deepEqual(values, { paymentRetryLeaseUntil: null })
    assert.equal(options.where.id, 'order-1')
    assert.equal(options.where.userId, 'user-1')
    assert.equal(options.where.status, 'PENDING')
    assert.equal(options.where.paymentRetryLeaseUntil.toISOString(), lease)
    return [1]
  })
  assert.deepEqual(await recovery.releaseRetryPayment('user-1', 'order-1', lease), { released: true })
  assert.equal(update.mock.callCount(), 1)
  await assert.rejects(recovery.releaseRetryPayment('user-1', 'order-1', 'invalid'), { statusCode: 400 })
  assert.equal(update.mock.callCount(), 1)
})

test('retry blocks when provider state cannot be checked', async t => {
  const current = order()
  t.mock.method(Order, 'findOne', async () => current)
  t.mock.method(Order, 'findByPk', async () => current)
  t.mock.method(Payment, 'findOne', async () => payment())
  t.mock.method(razorpay.orders, 'fetchPayments', async () => { throw Error('timeout') })
  await assert.rejects(recovery.retryPayment('user-1', current.id), { code: 'PAYMENT_VERIFICATION_UNAVAILABLE' })
})

test('retry blocks an authorized attempt while keeping the cart available', async t => {
  const current = order()
  const initial = payment()
  transaction(t)
  t.mock.method(Order, 'findOne', async () => current)
  t.mock.method(Order, 'findByPk', async () => current)
  t.mock.method(Payment, 'findOne', async query => query.where.razorpayPaymentId === 'pay-1' ? null : initial)
  t.mock.method(Payment, 'count', async () => 1)
  t.mock.method(razorpay.orders, 'fetchPayments', async () => ({ count: 1, items: [provider('authorized')] }))
  await assert.rejects(recovery.retryPayment('user-1', current.id), { code: 'PAYMENT_PROCESSING' })
  assert.equal(initial.status, 'PROCESSING')
  assert.equal(current.status, 'PENDING')
})

test('unpaid expiry cancels the order but keeps an unresolved attempt processing', async t => {
  const current = order({ paymentExpiresAt: new Date(Date.now() - 1000) })
  transaction(t)
  t.mock.method(Order, 'findByPk', async () => current)
  t.mock.method(Payment, 'findOne', async () => payment())
  t.mock.method(Payment, 'update', async () => [1])
  t.mock.method(razorpay.orders, 'fetchPayments', async () => ({ count: 1, items: [provider('authorized')] }))
  const initial = payment()
  t.mock.method(Payment, 'findOne', async query => query.where.razorpayPaymentId === 'pay-1' ? null : initial)
  const expired = await recovery.expirePendingOrder(current.id)
  assert.equal(expired.status, 'CANCELLED')
  assert.equal(expired.cancellationReason, 'PAYMENT_EXPIRED')
  assert.equal(initial.status, 'PROCESSING')
})

test('summary prioritizes unresolved funds and preserves COD semantics', () => {
  assert.equal(recovery.getPaymentSummary(order({ status: 'PLACED' }), [{ method: 'COD', status: 'PENDING' }]).paymentStatus, 'PENDING')
  const cancelled = order({ status: 'CANCELLED', cancellationReason: 'PAYMENT_EXPIRED' })
  assert.equal(recovery.getPaymentSummary(cancelled, [payment({ status: 'REFUND_PENDING' })]).paymentStatus, 'REFUND_PENDING')
  assert.equal(recovery.getPaymentSummary(cancelled, [payment({ status: 'PROCESSING' })]).paymentStatus, 'PROCESSING')
  assert.equal(recovery.getPaymentSummary(cancelled, [payment({ status: 'EXPIRED' })]).paymentStatus, 'EXPIRED')
})

test('retry eligibility follows payment state, deadline, lease, and provider availability', () => {
  const current = order()
  const initial = payment()
  assert.equal(recovery.getPaymentSummary(current, [initial]).canRetryPayment, true)
  assert.equal(recovery.getPaymentSummary(order({ paymentRetryLeaseUntil: new Date(Date.now() + 30_000) }), [initial]).canRetryPayment, false)
  assert.equal(recovery.getPaymentSummary(order({ paymentRetryLeaseUntil: new Date(Date.now() - 1) }), [initial]).canRetryPayment, true)
  assert.equal(recovery.getPaymentSummary(order({ paymentExpiresAt: new Date(Date.now() - 1) }), [initial]).canRetryPayment, false)
  assert.equal(recovery.getPaymentSummary(order({ status: 'PLACED' }), [initial]).canRetryPayment, false)
  assert.equal(recovery.getPaymentSummary(current, [payment({ status: 'PROCESSING' })]).canRetryPayment, false)
  assert.equal(recovery.getPaymentSummary(current, [payment({ status: 'REFUND_PENDING' })]).canRetryPayment, false)
  assert.equal(recovery.getPaymentSummary(current, [{ method: 'COD', status: 'PENDING' }]).canRetryPayment, false)
  assert.equal(recovery.getPaymentSummary(current, [initial], { verificationUnavailable: true }).canRetryPayment, false)
})

test('refund retry uses a stable provider idempotency key and identical body', async t => {
  const pending = { id: '550e8400-e29b-41d4-a716-446655440000', paymentId: 'attempt-1',
    amount: '190.50', status: 'PENDING', razorpayRefundId: null,
    async update(values) { Object.assign(this, values) } }
  const captured = payment({ razorpayPaymentId: 'pay-1', status: 'REFUND_PENDING' })
  const current = order({ status: 'CANCELLED' })
  transaction(t)
  t.mock.method(Refund, 'findByPk', async () => pending)
  t.mock.method(Payment, 'findByPk', async () => captured)
  t.mock.method(Order, 'findByPk', async () => current)
  t.mock.method(razorpay.payments, 'fetchMultipleRefund', async () => ({ count: 0, items: [] }))
  const request = t.mock.method(globalThis, 'fetch', async (url, options) => {
    assert.ok(url.endsWith('/payments/pay-1/refund'))
    assert.equal(options.headers['X-Refund-Idempotency'], pending.id)
    assert.deepEqual(JSON.parse(options.body), { amount: 19050, receipt: pending.id, speed: 'normal' })
    return { ok: true, async json() { return { id: 'rfnd-1', payment_id: 'pay-1', amount: 19050, status: 'processed' } } }
  })
  await recovery.processRefundIntent(pending.id)
  assert.equal(request.mock.callCount(), 1)
  assert.equal(pending.status, 'PROCESSED')
  assert.equal(captured.status, 'REFUNDED')
  assert.equal(current.status, 'CANCELLED')
})

test('uncertain refund response reconciles provider records before another POST', async t => {
  const pending = { id: '550e8400-e29b-41d4-a716-446655440001', paymentId: 'attempt-1',
    amount: '190.50', status: 'PENDING', razorpayRefundId: null,
    async update(values) { Object.assign(this, values) } }
  const captured = payment({ razorpayPaymentId: 'pay-1', status: 'REFUND_PENDING' })
  const current = order({ status: 'CANCELLED' })
  transaction(t)
  t.mock.method(Refund, 'findByPk', async () => pending)
  t.mock.method(Payment, 'findByPk', async () => captured)
  t.mock.method(Order, 'findByPk', async () => current)
  let providerRefunds = []
  t.mock.method(razorpay.payments, 'fetchMultipleRefund', async () => ({ items: providerRefunds }))
  const post = t.mock.method(globalThis, 'fetch', async () => { throw Error('network timeout') })
  await assert.rejects(recovery.processRefundIntent(pending.id), { code: 'PAYMENT_VERIFICATION_UNAVAILABLE' })
  assert.equal(pending.status, 'PENDING')
  providerRefunds = [{ id: 'rfnd-late', payment_id: 'pay-1', amount: 19050,
    receipt: pending.id, status: 'processed' }]
  await recovery.processRefundIntent(pending.id)
  assert.equal(post.mock.callCount(), 1)
  assert.equal(pending.status, 'PROCESSED')
})

test('an existing partial refund blocks another full refund request', async t => {
  const pending = { id: '550e8400-e29b-41d4-a716-446655440002', paymentId: 'attempt-1',
    amount: '190.50', status: 'PENDING', razorpayRefundId: null,
    async update(values) { Object.assign(this, values) } }
  const captured = payment({ razorpayPaymentId: 'pay-1', status: 'REFUND_PENDING' })
  const current = order({ status: 'CANCELLED' })
  transaction(t)
  t.mock.method(Refund, 'findByPk', async () => pending)
  t.mock.method(Payment, 'findByPk', async () => captured)
  t.mock.method(Order, 'findByPk', async () => current)
  t.mock.method(razorpay.payments, 'fetchMultipleRefund', async () => ({
    items: [{ id: 'rfnd-partial', payment_id: 'pay-1', amount: 5000, status: 'processed' }],
  }))
  const post = t.mock.method(globalThis, 'fetch', async () => { throw Error('unexpected POST') })
  await assert.rejects(recovery.processRefundIntent(pending.id), { code: 'REFUND_PARTIAL_CONFLICT' })
  assert.equal(post.mock.callCount(), 0)
  assert.equal(pending.status, 'FAILED')
  assert.equal(captured.status, 'REFUND_FAILED')
})

test('refund failure is retained for resolution and a late created event cannot downgrade it', async t => {
  const pending = { id: 'refund-1', paymentId: 'attempt-1', amount: '190.50',
    status: 'PENDING', razorpayRefundId: null,
    async update(values) { Object.assign(this, values) } }
  const captured = payment({ razorpayPaymentId: 'pay-1', status: 'REFUND_PENDING' })
  const current = order({ status: 'CANCELLED' })
  transaction(t)
  t.mock.method(Refund, 'findByPk', async () => pending)
  t.mock.method(Payment, 'findByPk', async () => captured)
  t.mock.method(Order, 'findByPk', async () => current)
  await recovery.applyRefundState(pending.id, { id: 'rfnd-1', payment_id: 'pay-1', amount: 19050, status: 'failed' })
  assert.equal(pending.status, 'FAILED')
  assert.equal(captured.status, 'REFUND_FAILED')
  await recovery.applyRefundState(pending.id, { id: 'rfnd-1', payment_id: 'pay-1', amount: 19050, status: 'created' })
  assert.equal(pending.status, 'FAILED')
  assert.equal(current.status, 'CANCELLED')
})
