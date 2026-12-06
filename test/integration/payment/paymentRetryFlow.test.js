import assert from 'node:assert/strict'
import { randomUUID } from 'node:crypto'
import { test } from 'node:test'
import dotenv from 'dotenv'
import { Sequelize } from 'sequelize'

test('payment retry lifecycle persists safely through migration, dismissal, attempts, capture, and expiry', async t => {
  dotenv.config()
  const source = new URL(process.env.DATABASE_URL)
  if (!['localhost', '127.0.0.1'].includes(source.hostname)) {
    throw new Error('Payment flow integration test requires a local PostgreSQL server')
  }
  const database = `codex_payment_flow_${randomUUID().replaceAll('-', '')}`
  const admin = new Sequelize(source.toString(), { logging: false })
  const isolated = new URL(source)
  isolated.pathname = `/${database}`
  let sequelize
  try {
    await admin.query(`CREATE DATABASE "${database}"`)
    process.env.DATABASE_URL = isolated.toString()
    process.env.NODE_ENV = 'test'
    process.env.RAZORPAY_KEY_ID = 'rzp_test_flow'
    process.env.RAZORPAY_KEY_SECRET = 'flow-test-secret'

    const db = await import('../../../src/Config/database.js')
    sequelize = db.sequelize
    await db.connectDB()
    await sequelize.sync()
    const { default: migration } = await import('../../../src/migrations/202612050000-payment-attempts-and-expiry.cjs')
    const { default: Order } = await import('../../../src/models/order.js')
    const { default: Payment } = await import('../../../src/models/payment.js')
    const { default: Refund } = await import('../../../src/models/refund.js')
    const { default: Address } = await import('../../../src/models/address.js')
    const { User } = await import('../../../src/modules/auth/Models/user.js')
    const { razorpay } = await import('../../../src/Config/razorpay.js')
    const recovery = await import('../../../src/modules/payment/Service/paymentRecovery.js')
    const { confirmCapturedPayment } = await import('../../../src/modules/payment/Service/confirmPayment.js')
    const query = sequelize.getQueryInterface()

    const user = await User.create({ phone: '9999999999', name: 'Payment Flow Test' })
    const address = await Address.create({ userId: user.id, line1: 'Test Street', city: 'Delhi', state: 'Delhi', pincode: '110001' })
    const createOrder = (suffix, paymentExpiresAt = null) => Order.create({
      userId: user.id, addressId: address.id, orderNumber: `TEST-${suffix}`,
      status: 'PENDING', subtotal: '190.50', totalAmt: '190.50', paymentExpiresAt,
    })
    const createPayment = (order, suffix) => Payment.create({
      orderId: order.id, method: 'RAZORPAY', status: 'PENDING', amount: '190.50',
      currency: 'INR', razorpayOrderId: `rzp-order-${suffix}`,
    })
    const providerPayment = (id, status) => ({
      id, status, order_id: 'rzp-order-main', amount: 19050, currency: 'INR',
    })

    await query.addIndex('payments', ['order_id'], { name: 'legacy_payment_order_unique', unique: true })
    const main = await createOrder('main')
    await createPayment(main, 'main')
    await migration.up(query, Sequelize)
    await main.reload()
    assert.ok(main.paymentExpiresAt > main.createdAt)
    const uniqueOrderIndex = (await query.showIndex('payments')).filter(index =>
      index.unique && index.fields.length === 1 && (index.fields[0].attribute || index.fields[0].name) === 'order_id')
    assert.equal(uniqueOrderIndex.length, 0)

    let items = []
    t.mock.method(razorpay.orders, 'fetchPayments', async providerOrderId => {
      const matching = providerOrderId === 'rzp-order-main' ? items : []
      return { count: matching.length, items: matching }
    })
    const first = await recovery.retryPayment(user.id, main.id)
    assert.equal(first.razorpayOrderId, 'rzp-order-main')
    await assert.rejects(recovery.retryPayment(user.id, main.id), { code: 'PAYMENT_CHECKOUT_ACTIVE' })
    assert.deepEqual(await recovery.releaseRetryPayment(user.id, main.id, new Date(Date.now() + 5000).toISOString()), { released: false })
    assert.deepEqual(await recovery.releaseRetryPayment(randomUUID(), main.id, first.retryLeaseUntil), { released: false })
    assert.deepEqual(await recovery.releaseRetryPayment(user.id, main.id, first.retryLeaseUntil), { released: true })
    const second = await recovery.retryPayment(user.id, main.id)
    assert.equal(second.razorpayOrderId, first.razorpayOrderId)
    assert.deepEqual(await recovery.releaseRetryPayment(user.id, main.id, first.retryLeaseUntil), { released: false })
    assert.equal((await Order.findByPk(main.id)).paymentRetryLeaseUntil.toISOString(), second.retryLeaseUntil)

    items = [providerPayment('pay-failed-1', 'failed')]
    await recovery.reconcileOrderPayments(main.id)
    await recovery.releaseRetryPayment(user.id, main.id, second.retryLeaseUntil)
    items.push(providerPayment('pay-failed-2', 'failed'))
    await recovery.reconcileOrderPayments(main.id)
    assert.equal(await Payment.count({ where: { orderId: main.id, status: 'FAILED' } }), 2)
    const third = await recovery.retryPayment(user.id, main.id)
    assert.equal(third.razorpayOrderId, first.razorpayOrderId)
    items.push(providerPayment('pay-captured', 'captured'))
    await recovery.reconcileOrderPayments(main.id)
    await main.reload()
    assert.equal(main.status, 'PLACED')
    assert.equal(await Payment.count({ where: { orderId: main.id } }), 3)
    assert.equal(await Payment.count({ where: { orderId: main.id, status: 'PAID' } }), 1)
    await recovery.reconcileOrderPayments(main.id)
    assert.equal(await Payment.count({ where: { orderId: main.id, status: 'PAID' } }), 1)
    await assert.rejects(recovery.retryPayment(user.id, main.id), { code: 'PAYMENT_NOT_RETRYABLE' })

    const expired = await createOrder('expired', new Date(Date.now() - 1000))
    await createPayment(expired, 'expired')
    await assert.rejects(recovery.retryPayment(user.id, expired.id), { code: 'PAYMENT_EXPIRED' })
    await expired.reload()
    assert.equal(expired.status, 'CANCELLED')
    const late = await createOrder('late', new Date(Date.now() - 1000))
    await createPayment(late, 'late')
    const lateCapture = await confirmCapturedPayment({ orderId: late.id, providerPayment: {
      id: 'pay-late', status: 'captured', order_id: 'rzp-order-late', amount: 19050, currency: 'INR',
    } })
    assert.equal(lateCapture.outcome, 'REFUND_PENDING')
    const refund = await Refund.findOne({ where: { reason: 'PAYMENT_EXPIRED' } })
    assert.ok(refund)
    await recovery.applyRefundState(refund.id, {
      id: 'rfnd-late', payment_id: 'pay-late', amount: 19050, status: 'processed',
    })
    await late.reload()
    assert.equal(late.status, 'CANCELLED')
    assert.equal((await Payment.findByPk(refund.paymentId)).status, 'REFUNDED')
  } finally {
    if (sequelize) await sequelize.close()
    await admin.query(`DROP DATABASE IF EXISTS "${database}" WITH (FORCE)`)
    await admin.close()
  }
})
