import assert from 'node:assert/strict'
import { randomUUID } from 'node:crypto'
import { test } from 'node:test'
import dotenv from 'dotenv'
import { Sequelize } from 'sequelize'
import { closeRateLimitService } from '../../../src/insfrastrucure/rate-limit/index.js'

test('customer cancellation persists COD, delivery, coupon, and online refund flows through HTTP', async t => {
  dotenv.config()
  const source = new URL(process.env.DATABASE_URL)
  if (!['localhost', '127.0.0.1'].includes(source.hostname)) {
    throw new Error('Cancellation integration test requires a local PostgreSQL server')
  }
  const database = `codex_cancel_flow_${randomUUID().replaceAll('-', '')}`
  const admin = new Sequelize(source.toString(), { logging: false })
  const isolated = new URL(source)
  isolated.pathname = `/${database}`
  let sequelize
  let server
  try {
    await admin.query(`CREATE DATABASE "${database}"`)
    process.env.DATABASE_URL = isolated.toString()
    process.env.NODE_ENV = 'test'
    process.env.RAZORPAY_KEY_ID = 'rzp_test_cancel_flow'
    process.env.RAZORPAY_KEY_SECRET = 'cancel-flow-test-secret'
    process.env.JWT_ACCESS_SECRET = 'cancel-flow-test-jwt'
    process.env.PUSH_ENABLED = 'false'

    const db = await import('../../../src/Config/database.js')
    sequelize = db.sequelize
    await db.connectDB()
    await sequelize.sync()
    // sync() does not apply the migration's outbox dedupe index.
    await sequelize.getQueryInterface().addIndex('notification_outbox', ['dedupe_key'], {
      name: 'notification_outbox_dedupe_unique_test', unique: true,
    })

    const { default: app } = await import('../../../app.js')
    const { default: Order } = await import('../../../src/models/order.js')
    const { default: Payment } = await import('../../../src/models/payment.js')
    const { default: Refund } = await import('../../../src/models/refund.js')
    const { default: Delivery } = await import('../../../src/models/delivery.js')
    const { default: DeliveryStatusLog } = await import('../../../src/models/deliveryStatusLog.js')
    const { default: NotificationOutbox } = await import('../../../src/models/notificationOutbox.js')
    const { default: DriverNotification } = await import('../../../src/models/driverNotification.js')
    const { processNotificationEvent } = await import('../../../src/driverModule/notification/worker/processNotificationEvent.js')
    const { cancelKitchenOrderService } = await import('../../../src/kitchenModule/kitchenOrders/service/order.service.js')
    const { default: Coupon } = await import('../../../src/models/coupon.js')
    const { default: CouponRedemption } = await import('../../../src/models/couponRedemption.js')
    const { default: Kitchen } = await import('../../../src/models/kitchen.js')
    const { default: Driver } = await import('../../../src/models/driver.js')
    const { default: Address } = await import('../../../src/models/address.js')
    const { User } = await import('../../../src/modules/auth/Models/user.js')
    const { generateAccessToken } = await import('../../../src/utils/token.js')
    const { razorpay } = await import('../../../src/Config/razorpay.js')
    const { recoverRefundsForOrder } = await import('../../../src/modules/payment/Service/paymentRecovery.js')

    const user = await User.create({ phone: '9999999999', name: 'Cancellation Test' })
    const other = await User.create({ phone: '9999999998', name: 'Another Customer' })
    const kitchen = await Kitchen.create({ name: 'Test Kitchen', line1: 'Main Street', city: 'Delhi',
      state: 'Delhi', pincode: '110001', latitude: 28.6, longitude: 77.2,
      openTime: '08:00:00', closeTime: '22:00:00' })
    const driver = await Driver.create({ name: 'Test Driver', mobile: '9999999997', status: 'ACTIVE' })
    const address = await Address.create({ userId: user.id, kitchenId: kitchen.id,
      line1: 'Test Street', city: 'Delhi', state: 'Delhi', pincode: '110001' })
    const coupon = await Coupon.create({ code: 'CANCELTEST', scope: 'GLOBAL', discountType: 'FLAT',
      discountValue: 10 })
    let sequence = 0
    const createOrder = async ({ status = 'PLACED', ageMs = 30_000, method = 'COD',
      deliveryStatus = null, withCoupon = false } = {}) => {
      sequence += 1
      const order = await Order.create({ userId: user.id, addressId: address.id,
        kitchenId: kitchen.id, orderNumber: `CANCEL-FLOW-${sequence}`, status,
        subtotal: '120.00', totalAmt: '120.00', placedAt: new Date(Date.now() - ageMs),
        ...(withCoupon ? { couponId: coupon.id, couponCode: coupon.code, couponDiscountAmount: '10.00' } : {}),
      })
      const payment = await Payment.create({ orderId: order.id, method,
        status: method === 'COD' ? 'PENDING' : 'PAID', amount: '120.00',
        ...(method === 'RAZORPAY' ? { razorpayPaymentId: `pay_cancel_${sequence}`, paidAt: new Date() } : {}),
      })
      const delivery = deliveryStatus && await Delivery.create({ orderId: order.id,
        orderNumber: order.orderNumber, kitchenId: kitchen.id, driverId: driver.id,
        status: deliveryStatus, paymentMode: method === 'COD' ? 'COD' : 'ONLINE', codAmount: '120.00' })
      if (withCoupon) await CouponRedemption.create({ couponId: coupon.id, userId: user.id,
        orderId: order.id, discountAmount: '10.00', status: 'ACTIVE' })
      return { order, payment, delivery }
    }

    let providerFails = false
    let providerCalls = 0
    t.mock.method(razorpay.payments, 'fetchMultipleRefund', async () => ({ items: [] }))
    const originalFetch = globalThis.fetch
    t.mock.method(globalThis, 'fetch', async (url, options) => {
      if (String(url).startsWith('https://api.razorpay.com/v1/payments/')) {
        providerCalls += 1
        if (providerFails) return new Response('{}', { status: 503 })
        const paymentId = decodeURIComponent(String(url).split('/payments/')[1].split('/refund')[0])
        return new Response(JSON.stringify({ id: `rfnd_test_${providerCalls}`,
          payment_id: paymentId, amount: JSON.parse(options.body).amount, status: 'processed' }),
        { status: 200, headers: { 'content-type': 'application/json' } })
      }
      return originalFetch(url, options)
    })
    server = app.listen(0, '127.0.0.1')
    await new Promise((resolve, reject) => {
      server.once('listening', resolve)
      server.once('error', reject)
    })
    const base = `http://127.0.0.1:${server.address().port}/api/v1`
    const request = async (path, token, method = 'GET') => {
      const response = await fetch(`${base}${path}`, { method,
        headers: token ? { Authorization: `Bearer ${token}` } : {} })
      return { status: response.status, body: await response.json() }
    }
    const token = generateAccessToken(user)
    const otherToken = generateAccessToken(other)

    const cod = await createOrder({ status: 'PREPARING', deliveryStatus: 'ASSIGNED', withCoupon: true })
    const listBefore = await request('/user/my-orders', token)
    const listed = listBefore.body.data.find(order => order.id === cod.order.id)
    assert.equal(listed.canCancel, true)
    assert.ok(new Date(listed.cancelBefore).getTime() > Date.now())
    assert.equal((await request(`/order/my/${cod.order.id}/cancel`, null, 'POST')).status, 401)
    assert.equal((await request(`/order/my/${cod.order.id}/cancel`, otherToken, 'POST')).status, 404)
    const cancelled = await request(`/order/my/${cod.order.id}/cancel`, token, 'POST')
    assert.equal(cancelled.status, 200)
    assert.equal(cancelled.body.data.status, 'CANCELLED')
    assert.equal(cancelled.body.data.refundStatus, null)
    assert.equal((await Order.findByPk(cod.order.id)).cancelledBy, 'USER')
    assert.equal((await Payment.findByPk(cod.payment.id)).status, 'CANCELLED')
    assert.equal((await Delivery.findByPk(cod.delivery.id)).status, 'CANCELLED')
    assert.equal(await DeliveryStatusLog.count({ where: { deliveryId: cod.delivery.id, toStatus: 'CANCELLED' } }), 1)
    const cancelledEvent = await NotificationOutbox.findOne({ where: {
      dedupeKey: `order-cancelled:${cod.order.id}:${driver.id}`,
    } })
    assert.ok(cancelledEvent)
    await processNotificationEvent({ eventId: cancelledEvent.id })
    assert.equal(await DriverNotification.count({ where: { driverId: driver.id, eventId: cancelledEvent.id } }), 1)
    assert.equal((await CouponRedemption.findOne({ where: { orderId: cod.order.id } })).status, 'VOIDED')
    const repeated = await request(`/order/my/${cod.order.id}/cancel`, token, 'POST')
    assert.equal(repeated.body.data.alreadyCancelled, true)
    assert.equal(await DeliveryStatusLog.count({ where: { deliveryId: cod.delivery.id, toStatus: 'CANCELLED' } }), 1)
    assert.equal(await NotificationOutbox.count({ where: { dedupeKey: `order-cancelled:${cod.order.id}:${driver.id}` } }), 1)
    const listAfter = await request('/user/my-orders', token)
    assert.equal(listAfter.body.data.find(order => order.id === cod.order.id).canCancel, false)

    const expired = await createOrder({ ageMs: 121_000 })
    const expiredResult = await request(`/order/my/${expired.order.id}/cancel`, token, 'POST')
    assert.equal(expiredResult.body.error.code, 'CANCELLATION_WINDOW_EXPIRED')
    assert.equal((await Order.findByPk(expired.order.id)).status, 'PLACED')
    assert.equal(await NotificationOutbox.count({ where: { dedupeKey: `order-cancelled:${expired.order.id}:${driver.id}` } }), 0)

    const picked = await createOrder({ status: 'PREPARED', deliveryStatus: 'PICKED_UP' })
    const pickedResult = await request(`/order/my/${picked.order.id}/cancel`, token, 'POST')
    assert.equal(pickedResult.body.error.code, 'ORDER_ALREADY_PICKED_UP')
    assert.equal((await Order.findByPk(picked.order.id)).status, 'PREPARED')
    assert.equal(await NotificationOutbox.count({ where: { dedupeKey: `order-cancelled:${picked.order.id}:${driver.id}` } }), 0)
    assert.equal((await request('/user/my-orders', token)).body.data.find(order => order.id === picked.order.id).canCancel, false)

    const online = await createOrder({ method: 'RAZORPAY' })
    const onlineResult = await request(`/order/my/${online.order.id}/cancel`, token, 'POST')
    assert.equal(onlineResult.status, 200)
    assert.equal(onlineResult.body.data.refundStatus, 'REFUNDED')
    assert.equal((await Order.findByPk(online.order.id)).status, 'CANCELLED')
    assert.equal(await NotificationOutbox.count({ where: { dedupeKey: `order-cancelled:${online.order.id}:${driver.id}` } }), 0)
    assert.equal((await Payment.findByPk(online.payment.id)).status, 'REFUNDED')
    assert.equal((await Refund.findOne({ where: { paymentId: online.payment.id } })).status, 'PROCESSED')

    providerFails = true
    const pending = await createOrder({ method: 'RAZORPAY' })
    const pendingResult = await request(`/order/my/${pending.order.id}/cancel`, token, 'POST')
    assert.equal(pendingResult.status, 200)
    assert.equal(pendingResult.body.data.refundStatus, 'REFUND_PENDING')
    assert.equal((await Payment.findByPk(pending.payment.id)).status, 'REFUND_PENDING')
    assert.equal((await Refund.findOne({ where: { paymentId: pending.payment.id } })).status, 'PENDING')
    providerFails = false
    await recoverRefundsForOrder(pending.order.id)
    assert.equal((await Payment.findByPk(pending.payment.id)).status, 'REFUNDED')
    assert.equal((await Order.findByPk(pending.order.id)).status, 'CANCELLED')

    const kitchenAssigned = await createOrder({ status: 'PREPARING', deliveryStatus: 'ASSIGNED' })
    const kitchenDedupeKey = `order-cancelled:${kitchenAssigned.order.id}:${driver.id}`
    await NotificationOutbox.create({ eventType: 'ORDER_CANCELLED', payload: { driverId: driver.id,
      orderId: kitchenAssigned.order.id, deliveryId: kitchenAssigned.delivery.id }, dedupeKey: kitchenDedupeKey })
    await assert.rejects(cancelKitchenOrderService(kitchen.id, kitchenAssigned.order.id, 'OUT_OF_STOCK'),
      { name: 'SequelizeUniqueConstraintError' })
    assert.equal((await Order.findByPk(kitchenAssigned.order.id)).status, 'PREPARING')
    assert.equal((await Delivery.findByPk(kitchenAssigned.delivery.id)).status, 'ASSIGNED')
    assert.equal(await DeliveryStatusLog.count({ where: { deliveryId: kitchenAssigned.delivery.id, toStatus: 'CANCELLED' } }), 0)
    await NotificationOutbox.destroy({ where: { dedupeKey: kitchenDedupeKey } })

    const kitchenCancelled = await cancelKitchenOrderService(kitchen.id, kitchenAssigned.order.id, 'OUT_OF_STOCK')
    assert.equal(kitchenCancelled.status, 'CANCELLED')
    assert.equal((await Delivery.findByPk(kitchenAssigned.delivery.id)).status, 'CANCELLED')
    assert.equal(await DeliveryStatusLog.count({ where: { deliveryId: kitchenAssigned.delivery.id, toStatus: 'CANCELLED' } }), 1)
    const kitchenEvent = await NotificationOutbox.findOne({ where: {
      dedupeKey: `order-cancelled:${kitchenAssigned.order.id}:${driver.id}`,
    } })
    assert.ok(kitchenEvent)
    await processNotificationEvent({ eventId: kitchenEvent.id })
    assert.equal(await DriverNotification.count({ where: { driverId: driver.id, eventId: kitchenEvent.id } }), 1)
    await assert.rejects(cancelKitchenOrderService(kitchen.id, kitchenAssigned.order.id, 'OUT_OF_STOCK'), { statusCode: 400 })
    assert.equal(await NotificationOutbox.count({ where: { dedupeKey: `order-cancelled:${kitchenAssigned.order.id}:${driver.id}` } }), 1)

    const kitchenUnassigned = await createOrder({ status: 'PREPARING' })
    await cancelKitchenOrderService(kitchen.id, kitchenUnassigned.order.id, 'OTHER')
    assert.equal(await NotificationOutbox.count({ where: { dedupeKey: `order-cancelled:${kitchenUnassigned.order.id}:${driver.id}` } }), 0)
  } finally {
    if (server) await new Promise(resolve => server.close(resolve))
    closeRateLimitService()
    if (sequelize) await sequelize.close()
    await admin.query(`DROP DATABASE IF EXISTS "${database}" WITH (FORCE)`)
    await admin.close()
  }
})
