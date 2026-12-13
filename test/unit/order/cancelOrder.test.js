import assert from 'node:assert/strict'
import { test } from 'node:test'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'
process.env.RAZORPAY_KEY_ID ||= 'rzp_test_cancel_order'
process.env.RAZORPAY_KEY_SECRET ||= 'cancel-order-test-secret'
process.env.JWT_ACCESS_SECRET ||= 'cancel-order-test-jwt'

const { sequelize } = await import('../../../src/Config/database.js')
const { default: Order } = await import('../../../src/models/order.js')
const { default: Payment } = await import('../../../src/models/payment.js')
const { default: Refund } = await import('../../../src/models/refund.js')
const { default: Delivery } = await import('../../../src/models/delivery.js')
const { default: DeliveryStatusLog } = await import('../../../src/models/deliveryStatusLog.js')
const { default: NotificationOutbox } = await import('../../../src/models/notificationOutbox.js')
const { default: CouponRedemption } = await import('../../../src/models/couponRedemption.js')
const { cancelOrderService } = await import('../../../src/modules/order/Service/cancelOrderService.js')
const { cancelOrder } = await import('../../../src/modules/order/Controller/orderController.js')

const record = fields => ({ ...fields, async update(changes) { Object.assign(this, changes); return this } })

function setup(t, { status = 'PLACED', ageMs = 0, deliveryStatus = null, paymentMethod = 'COD' } = {}) {
  const order = record({ id: 'order-1', userId: 'user-1', status,
    placedAt: new Date(Date.now() - ageMs), cancelledBy: null })
  const payment = record({ id: 'payment-1', method: paymentMethod,
    status: paymentMethod === 'COD' ? 'PENDING' : 'PAID',
    amount: '120.00', razorpayPaymentId: paymentMethod === 'COD' ? null : 'pay_1' })
  const delivery = deliveryStatus ? record({ id: 'delivery-1', driverId: 'driver-1', status: deliveryStatus, version: 2 }) : null
  const tx = { LOCK: { UPDATE: 'UPDATE' } }
  t.mock.method(sequelize, 'transaction', callback => callback(tx))
  t.mock.method(Order, 'findOne', async options => {
    assert.deepEqual(options.where, { id: 'order-1', userId: options.where.userId })
    return options.where.userId === 'user-1' ? order : null
  })
  t.mock.method(Delivery, 'findOne', async () => delivery)
  t.mock.method(Payment, 'findAll', async () => [payment])
  const voidCoupon = t.mock.method(CouponRedemption, 'update', async () => [1])
  const logDelivery = t.mock.method(DeliveryStatusLog, 'create', async () => ({}))
  const event = t.mock.method(NotificationOutbox, 'create', async () => ({}))
  return { order, payment, delivery, voidCoupon, logDelivery, event }
}

test('customer can cancel a preparing COD order after driver acceptance', async t => {
  const { order, payment, delivery, voidCoupon, logDelivery, event } = setup(t,
    { status: 'PREPARING', ageMs: 30_000, deliveryStatus: 'ASSIGNED' })
  const result = await cancelOrderService('user-1', 'order-1')
  assert.equal(result.status, 'CANCELLED')
  assert.equal(result.alreadyCancelled, false)
  assert.equal(result.refundStatus, null)
  assert.equal(order.cancelledBy, 'USER')
  assert.ok(order.cancelledAt instanceof Date)
  assert.equal(payment.status, 'CANCELLED')
  assert.equal(delivery.status, 'CANCELLED')
  assert.equal(delivery.version, 3)
  assert.equal(voidCoupon.mock.callCount(), 1)
  assert.equal(logDelivery.mock.callCount(), 1)
  assert.equal(event.mock.callCount(), 1)
  const [values, options] = event.mock.calls[0].arguments
  assert.equal(values.eventType, 'ORDER_CANCELLED')
  assert.deepEqual(values.payload, { driverId: 'driver-1', orderId: 'order-1', deliveryId: 'delivery-1' })
  assert.equal(values.dedupeKey, 'order-cancelled:order-1:driver-1')
  assert.ok(options.transaction)
})

test('cancellation uses the placedAt window and rejects after 120 seconds', async t => {
  const { order, payment } = setup(t, { ageMs: 120_001 })
  await assert.rejects(cancelOrderService('user-1', 'order-1'),
    { statusCode: 409, code: 'CANCELLATION_WINDOW_EXPIRED' })
  assert.equal(order.status, 'PLACED')
  assert.equal(payment.status, 'PENDING')
})

test('pickup blocks cancellation even within the window', async t => {
  const { order, delivery, event } = setup(t, { ageMs: 10_000, deliveryStatus: 'PICKED_UP' })
  await assert.rejects(cancelOrderService('user-1', 'order-1'),
    { statusCode: 409, code: 'ORDER_ALREADY_PICKED_UP' })
  assert.equal(order.status, 'PLACED')
  assert.equal(delivery.status, 'PICKED_UP')
  assert.equal(event.mock.callCount(), 0)
})

test('another customer cannot cancel the order', async t => {
  const { order } = setup(t)
  await assert.rejects(cancelOrderService('other-user', 'order-1'), { statusCode: 404 })
  assert.equal(order.status, 'PLACED')
})

test('repeating a successful cancellation is idempotent', async t => {
  const { order, voidCoupon, event } = setup(t, { deliveryStatus: 'ASSIGNED' })
  await cancelOrderService('user-1', 'order-1')
  const result = await cancelOrderService('user-1', 'order-1')
  assert.equal(result.alreadyCancelled, true)
  assert.equal(voidCoupon.mock.callCount(), 1)
  assert.equal(order.status, 'CANCELLED')
  assert.equal(event.mock.callCount(), 1)
})

test('cancelling an unassigned order creates no driver notification', async t => {
  const { delivery, event } = setup(t, { deliveryStatus: 'AVAILABLE' })
  await cancelOrderService('user-1', 'order-1')
  assert.equal(delivery.status, 'CANCELLED')
  assert.equal(event.mock.callCount(), 0)
})

test('paid online cancellation creates one durable refund intent', async t => {
  const { order, payment } = setup(t, { paymentMethod: 'RAZORPAY' })
  const createRefund = t.mock.method(Refund, 'findOrCreate', async options => {
    assert.equal(options.where.operationKey, 'full:payment-1')
    assert.equal(options.defaults.reason, 'ORDER_CANCELLED')
    assert.equal(options.defaults.amount, '120.00')
    return [{ id: 'refund-1' }, true]
  })
  t.mock.method(Refund, 'findByPk', async () => null) // Recovery has no gateway work in this unit test.
  const result = await cancelOrderService('user-1', 'order-1')
  assert.equal(order.status, 'CANCELLED')
  assert.equal(payment.status, 'REFUND_PENDING')
  assert.equal(result.refundStatus, 'REFUND_PENDING')
  assert.equal(createRefund.mock.callCount(), 1)
})

test('controller passes the authenticated user and returns cancellation data', async t => {
  setup(t)
  const res = { statusCode: null, body: null,
    status(code) { this.statusCode = code; return this },
    json(body) { this.body = body; return this } }
  await cancelOrder({ user: { id: 'user-1' }, params: { orderId: 'order-1' } }, res)
  assert.equal(res.statusCode, 200)
  assert.equal(res.body.success, true)
  assert.equal(res.body.data.status, 'CANCELLED')
})
