import { Op } from 'sequelize'
import { sequelize } from '../../../Config/database.js'
import { razorpay } from '../../../Config/razorpay.js'
import { AppError, BadRequestError, NotFoundError } from '../../../middleware/ErrorHandler.js'
import Order from '../../../models/order.js'
import Payment from '../../../models/payment.js'
import Refund from '../../../models/refund.js'
import Coupon from '../../../models/coupon.js'
import CouponRedemption from '../../../models/couponRedemption.js'
import { confirmCapturedPayment } from './confirmPayment.js'

const LEASE_MS = 30_000

function providerUnavailable() {
  return new AppError('Payment status is temporarily unavailable. Please check again.', 503, 'PAYMENT_VERIFICATION_UNAVAILABLE')
}

export async function originalOnlinePayment(orderId) {
  return Payment.findOne({
    where: { orderId, method: 'RAZORPAY', razorpayOrderId: { [Op.ne]: null } },
    order: [['createdAt', 'ASC']],
  })
}

function assertProviderAttempt(payment, original, order) {
  if (!payment?.id || payment.order_id !== original.razorpayOrderId ||
      Number(payment.amount) !== Math.round(Number(order.totalAmt) * 100) ||
      payment.currency !== 'INR') {
    throw new AppError('Provider payment does not match the order', 422, 'PAYMENT_MISMATCH')
  }
}

async function syncNonCapturedAttempt(order, original, providerPayment) {
  await sequelize.transaction(async transaction => {
    const lockedOrder = await Order.findByPk(order.id, { transaction, lock: transaction.LOCK.UPDATE })
    if (!lockedOrder) throw NotFoundError('Order')
    let attempt = await Payment.findOne({
      where: { razorpayPaymentId: providerPayment.id }, transaction, lock: transaction.LOCK.UPDATE,
    })
    if (attempt && attempt.orderId !== order.id) throw new AppError('Payment belongs to another order', 422, 'PAYMENT_MISMATCH')
    if (!attempt) {
      attempt = await Payment.findOne({
        where: { orderId: order.id, method: 'RAZORPAY', razorpayPaymentId: null },
        order: [['createdAt', 'ASC']], transaction, lock: transaction.LOCK.UPDATE,
      })
      if (attempt) await attempt.update({ razorpayPaymentId: providerPayment.id }, { transaction })
      else attempt = await Payment.create({
        orderId: order.id, method: 'RAZORPAY', razorpayOrderId: original.razorpayOrderId,
        razorpayPaymentId: providerPayment.id, amount: order.totalAmt, currency: 'INR', status: 'PENDING',
      }, { transaction })
    }
    if (['PAID', 'REFUNDED', 'REFUND_PENDING', 'REFUND_FAILED'].includes(attempt.status)) return
    if (providerPayment.status === 'failed') {
      await attempt.update({ status: 'FAILED', failedAt: new Date(), failureMessage: 'Payment failed' }, { transaction })
    } else if (providerPayment.status === 'refunded') {
      await attempt.update({ status: 'REFUNDED' }, { transaction })
      if (lockedOrder.status === 'PENDING') {
        await lockedOrder.update({ status: 'CANCELLED', cancelledAt: new Date(),
          cancelledBy: 'SYSTEM', cancellationReason: 'PAYMENT_REFUNDED' }, { transaction })
      }
    } else {
      // Unknown provider states remain unresolved and cannot open another checkout.
      await attempt.update({ status: 'PROCESSING', failedAt: null, failureMessage: null }, { transaction })
    }
  })
}

export async function reconcileOrderPayments(orderId) {
  const order = await Order.findByPk(orderId)
  if (!order) throw NotFoundError('Order')
  const original = await originalOnlinePayment(orderId)
  if (!original) return { order, attempts: [] } // COD has no provider state.

  let collection
  try {
    collection = await razorpay.orders.fetchPayments(original.razorpayOrderId)
  } catch {
    throw providerUnavailable()
  }
  if (!Array.isArray(collection?.items) ||
      (Number.isFinite(Number(collection.count)) && Number(collection.count) > collection.items.length)) {
    // This installed SDK's order-payments method has no paging argument.
    throw providerUnavailable()
  }

  for (const payment of collection.items) {
    assertProviderAttempt(payment, original, order)
    if (payment.status === 'captured') {
      const result = await confirmCapturedPayment({ orderId, providerPayment: payment })
      if (result.outcome === 'REFUND_PENDING') await recoverRefundsForOrder(orderId)
    } else {
      await syncNonCapturedAttempt(order, original, payment)
    }
  }
  return { order: await Order.findByPk(orderId), attempts: collection.items }
}

export async function expirePendingOrder(orderId, { reconcile = true } = {}) {
  let order = await Order.findByPk(orderId)
  if (!order) throw NotFoundError('Order')
  if (order.status !== 'PENDING' || !order.paymentExpiresAt ||
      Date.now() < new Date(order.paymentExpiresAt).getTime()) return order
  if (reconcile) {
    await reconcileOrderPayments(orderId)
    order = await Order.findByPk(orderId)
  }
  if (order.status !== 'PENDING') return order
  await sequelize.transaction(async transaction => {
    const locked = await Order.findByPk(orderId, { transaction, lock: transaction.LOCK.UPDATE })
    if (locked.status !== 'PENDING' || Date.now() < new Date(locked.paymentExpiresAt).getTime()) return
    await locked.update({
      status: 'CANCELLED', cancelledAt: new Date(), cancelledBy: 'SYSTEM',
      cancellationReason: 'PAYMENT_EXPIRED', paymentRetryLeaseUntil: null,
    }, { transaction })
    await Payment.update({ status: 'EXPIRED' }, {
      where: { orderId, method: 'RAZORPAY', razorpayPaymentId: null, status: 'PENDING' }, transaction,
    })
  })
  return Order.findByPk(orderId)
}

async function couponStillEligible(order) {
  if (!order.couponId) return true
  const coupon = await Coupon.findByPk(order.couponId)
  const now = new Date()
  if (!coupon || !coupon.isActive ||
      (coupon.startAt && now < coupon.startAt) || (coupon.endAt && now > coupon.endAt) ||
      (coupon.scope === 'USER' && coupon.userId !== order.userId) ||
      Number(order.subtotal) < Number(coupon.minOrderValue) ||
      (coupon.discountType === 'FREE_DELIVERY' && Number(order.deliveryFee) === 0)) return false
  const [totalUsed, userUsed] = await Promise.all([
    CouponRedemption.count({ where: { couponId: coupon.id, status: 'ACTIVE' } }),
    CouponRedemption.count({ where: { couponId: coupon.id, userId: order.userId, status: 'ACTIVE' } }),
  ])
  if ((coupon.usageLimitTotal != null && totalUsed >= coupon.usageLimitTotal) ||
      (coupon.usageLimitPerUser != null && userUsed >= coupon.usageLimitPerUser)) return false
  if (coupon.firstOrderOnly) {
    const prior = await Order.count({ where: {
      userId: order.userId, id: { [Op.ne]: order.id },
      status: { [Op.in]: ['PLACED', 'CONFIRMED', 'PREPARING', 'PREPARED', 'OUT_FOR_DELIVERY', 'DELIVERED'] },
    } })
    if (prior) return false
  }
  return true
}

export async function retryPayment(userId, orderId) {
  let order = await Order.findOne({ where: { id: orderId, userId } })
  if (!order) throw NotFoundError('Order')
  const original = await originalOnlinePayment(orderId)
  if (!original) throw new AppError('This order cannot use online retry', 409, 'PAYMENT_NOT_RETRYABLE')
  if (order.status !== 'PENDING') throw new AppError('This order is no longer awaiting payment', 409, 'PAYMENT_NOT_RETRYABLE')
  if (!order.paymentExpiresAt || Date.now() >= new Date(order.paymentExpiresAt).getTime()) {
    await expirePendingOrder(orderId)
    throw new AppError('Payment window has expired', 409, 'PAYMENT_EXPIRED')
  }
  await reconcileOrderPayments(orderId)
  order = await Order.findByPk(orderId)
  if (order.status === 'CANCELLED') throw new AppError('Payment window has expired', 409, 'PAYMENT_EXPIRED')
  if (order.status !== 'PENDING') throw new AppError('Payment already completed', 409, 'PAYMENT_ALREADY_COMPLETED')
  const unresolved = await Payment.count({
    where: { orderId, method: 'RAZORPAY', status: 'PROCESSING' },
  })
  if (unresolved) throw new AppError('An earlier payment is still being verified', 409, 'PAYMENT_PROCESSING')
  if (!(await couponStillEligible(order))) throw new AppError('The coupon is no longer valid', 409, 'COUPON_INVALID')

  const retryLeaseUntil = await sequelize.transaction(async transaction => {
    const locked = await Order.findByPk(orderId, { transaction, lock: transaction.LOCK.UPDATE })
    const now = Date.now()
    if (locked.status !== 'PENDING' || now >= new Date(locked.paymentExpiresAt).getTime()) {
      throw new AppError('Payment window has expired', 409, 'PAYMENT_EXPIRED')
    }
    if (locked.paymentRetryLeaseUntil && now < new Date(locked.paymentRetryLeaseUntil).getTime()) {
      throw new AppError('Checkout is already open for this order', 409, 'PAYMENT_CHECKOUT_ACTIVE')
    }
    const lease = new Date(Math.min(now + LEASE_MS, new Date(locked.paymentExpiresAt).getTime()))
    await locked.update({ paymentRetryLeaseUntil: lease }, { transaction })
    return lease
  })
  return {
    razorpayOrderId: original.razorpayOrderId, amount: Number(order.totalAmt), currency: 'INR',
    keyId: process.env.RAZORPAY_KEY_ID, paymentExpiresAt: order.paymentExpiresAt,
    retryLeaseUntil: retryLeaseUntil.toISOString(),
    order: { id: order.id, orderNumber: order.orderNumber },
  }
}

export async function releaseRetryPayment(userId, orderId, retryLeaseUntil) {
  const lease = new Date(retryLeaseUntil)
  if (!retryLeaseUntil || !Number.isFinite(lease.getTime())) {
    throw BadRequestError('A valid retry lease is required')
  }
  const [released] = await Order.update({ paymentRetryLeaseUntil: null }, {
    where: {
      id: orderId, userId, status: 'PENDING', paymentRetryLeaseUntil: lease,
    },
  })
  return { released: released > 0 }
}

export function getPaymentSummary(order, attempts, { verificationUnavailable = false } = {}) {
  const payments = attempts || order.payments || []
  const paymentMethod = payments[0]?.method || null
  const pendingRefund = payments.some(p => p.status === 'REFUND_PENDING')
  const failedRefund = payments.some(p => p.status === 'REFUND_FAILED')
  const unresolved = payments.some(p => p.status === 'PROCESSING')
  const paid = payments.some(p => p.status === 'PAID')
  let paymentStatus
  if (paymentMethod === 'COD') paymentStatus = paid ? 'PAID' : 'PENDING'
  else if (verificationUnavailable && order.status === 'PENDING') paymentStatus = 'PROCESSING'
  else if (order.status === 'CANCELLED') {
    paymentStatus = failedRefund ? 'REFUND_FAILED' : pendingRefund ? 'REFUND_PENDING' :
      unresolved ? 'PROCESSING' : payments.some(p => p.status === 'REFUNDED') ? 'REFUNDED' :
      order.cancellationReason === 'PAYMENT_EXPIRED' ? 'EXPIRED' : 'CANCELLED'
  } else if (paid) paymentStatus = 'PAID'
  else if (unresolved) paymentStatus = 'PROCESSING'
  else if (payments.some(p => p.status === 'FAILED')) paymentStatus = 'FAILED'
  else paymentStatus = 'PENDING'
  return {
    paymentMethod, paymentStatus, paymentExpiresAt: order.paymentExpiresAt || null,
    canRetryPayment: !verificationUnavailable && paymentMethod === 'RAZORPAY' && order.status === 'PENDING' &&
      !unresolved && !pendingRefund && !failedRefund &&
      !!order.paymentExpiresAt && Date.now() < new Date(order.paymentExpiresAt).getTime() &&
      (!order.paymentRetryLeaseUntil || Date.now() >= new Date(order.paymentRetryLeaseUntil).getTime()),
  }
}

function refundMatches(entity, refund, payment) {
  return entity?.payment_id === payment.razorpayPaymentId &&
    Number(entity.amount) === Math.round(Number(refund.amount) * 100)
}

async function fetchProviderRefunds(paymentId) {
  const result = []
  for (let skip = 0; skip < 1000; skip += 100) {
    const page = await razorpay.payments.fetchMultipleRefund(paymentId, { count: 100, skip })
    if (!Array.isArray(page?.items)) throw providerUnavailable()
    result.push(...page.items)
    if (page.items.length < 100) return result
  }
  throw providerUnavailable()
}

export async function applyRefundState(refundId, entity) {
  const linkedRefund = await Refund.findByPk(refundId)
  if (!linkedRefund) throw NotFoundError('Refund')
  const linkedPayment = await Payment.findByPk(linkedRefund.paymentId)
  if (!linkedPayment) throw new AppError('Refund has no payment', 422, 'REFUND_MISMATCH')
  await sequelize.transaction(async transaction => {
    const order = await Order.findByPk(linkedPayment.orderId, { transaction, lock: transaction.LOCK.UPDATE })
    const payment = await Payment.findByPk(linkedPayment.id, { transaction, lock: transaction.LOCK.UPDATE })
    const refund = await Refund.findByPk(refundId, { transaction, lock: transaction.LOCK.UPDATE })
    if (!refund) throw NotFoundError('Refund')
    if (!order || !payment || !refundMatches(entity, refund, payment)) throw new AppError('Refund does not match payment', 422, 'REFUND_MISMATCH')
    if (refund.razorpayRefundId && refund.razorpayRefundId !== entity.id) throw new AppError('Refund ID mismatch', 422, 'REFUND_MISMATCH')
    if (refund.status === 'PROCESSED' || (refund.status === 'FAILED' && entity.status !== 'processed')) return
    const status = entity.status === 'processed' ? 'PROCESSED' : entity.status === 'failed' ? 'FAILED' : 'PROCESSING'
    await refund.update({ razorpayRefundId: entity.id, status,
      ...(status === 'PROCESSED' ? { processedAt: new Date() } : {}),
      ...(status === 'FAILED' ? { failedAt: new Date(), failureMessage: 'Provider refund failed' } : {}),
    }, { transaction })
    await payment.update({ status: status === 'PROCESSED' ? 'REFUNDED' : status === 'FAILED' ? 'REFUND_FAILED' : 'REFUND_PENDING',
      ...(status === 'PROCESSED' ? { refundId: entity.id, refundAmt: refund.amount, refundedAt: new Date() } : {}),
    }, { transaction })
    if (status === 'PROCESSED' && order.status === 'PENDING') {
      await order.update({ status: 'CANCELLED', cancelledAt: new Date(),
        cancelledBy: 'SYSTEM', cancellationReason: 'PAYMENT_REFUNDED' }, { transaction })
    } else if (status === 'PROCESSED' && order.status !== 'CANCELLED') {
      const otherPaid = await Payment.count({ where: {
        orderId: order.id, id: { [Op.ne]: payment.id }, status: 'PAID',
      }, transaction })
      if (!otherPaid && order.status !== 'PENDING' && order.status !== 'REFUNDED') {
        await order.update({ status: 'REFUNDED' }, { transaction })
      }
    }
  })
}

export async function syncRefundEvent(entity) {
  if (!entity?.id || !entity?.payment_id) throw new AppError('Invalid refund event', 400, 'INVALID_REFUND_EVENT')
  const payment = await Payment.findOne({ where: { razorpayPaymentId: entity.payment_id } })
  if (!payment) throw new AppError('Refund has no matching payment', 503, 'REFUND_RECONCILIATION_REQUIRED')
  let refund = await Refund.findOne({ where: { razorpayRefundId: entity.id } })
  if (!refund) {
    ;[refund] = await Refund.findOrCreate({
      where: { operationKey: `full:${payment.id}` },
      defaults: { paymentId: payment.id, amount: payment.amount, status: 'PENDING',
        reason: 'OTHER', razorpayRefundId: entity.id },
    })
  }
  await applyRefundState(refund.id, entity)
}

export async function processRefundIntent(refundId) {
  const refund = await Refund.findByPk(refundId)
  if (!refund || refund.status === 'PROCESSED' || refund.status === 'FAILED') return refund
  const payment = await Payment.findByPk(refund.paymentId)
  if (!payment?.razorpayPaymentId) throw new AppError('Refund has no provider payment', 422, 'REFUND_MISMATCH')
  let existing
  let providerRefunds
  try {
    providerRefunds = await fetchProviderRefunds(payment.razorpayPaymentId)
    existing = providerRefunds.find(entity =>
      entity.id === refund.razorpayRefundId ||
      refundMatches(entity, refund, payment))
  } catch {
    throw providerUnavailable()
  }
  if (existing) {
    await applyRefundState(refund.id, existing)
    return Refund.findByPk(refund.id)
  }
  if (providerRefunds.length) {
    await sequelize.transaction(async transaction => {
      const lockedOrder = await Order.findByPk(payment.orderId, { transaction, lock: transaction.LOCK.UPDATE })
      const lockedPayment = await Payment.findByPk(payment.id, { transaction, lock: transaction.LOCK.UPDATE })
      const lockedRefund = await Refund.findByPk(refund.id, { transaction, lock: transaction.LOCK.UPDATE })
      if (!lockedOrder || !lockedPayment || !lockedRefund) throw new AppError('Refund records changed', 409, 'REFUND_RECONCILIATION_REQUIRED')
      await lockedRefund.update({ status: 'FAILED', failedAt: new Date(), failureMessage: 'Existing partial refund requires support review' }, { transaction })
      await lockedPayment.update({ status: 'REFUND_FAILED' }, { transaction })
    })
    throw new AppError('Existing partial refund requires support review', 409, 'REFUND_PARTIAL_CONFLICT')
  }
  if (refund.razorpayRefundId) throw providerUnavailable()

  // The stable UUID is both receipt and provider idempotency key. Never change the body on retry.
  const amount = Math.round(Number(refund.amount) * 100)
  const endpoint = `https://api.razorpay.com/v1/payments/${encodeURIComponent(payment.razorpayPaymentId)}/refund`
  let response
  try {
    response = await fetch(endpoint, {
      method: 'POST', signal: AbortSignal.timeout(10_000),
      headers: {
        Authorization: `Basic ${Buffer.from(`${process.env.RAZORPAY_KEY_ID}:${process.env.RAZORPAY_KEY_SECRET}`).toString('base64')}`,
        'Content-Type': 'application/json', 'X-Refund-Idempotency': refund.id,
      },
      body: JSON.stringify({ amount, receipt: refund.id, speed: 'normal' }),
    })
  } catch {
    throw providerUnavailable() // Keep the intent; the next read/event reconciles before retrying.
  }
  if (!response.ok) throw providerUnavailable()
  const entity = await response.json()
  await applyRefundState(refund.id, entity)
  return Refund.findByPk(refund.id)
}

export async function recoverRefundsForOrder(orderId) {
  const payments = await Payment.findAll({ where: { orderId, status: 'REFUND_PENDING' }, attributes: ['id'] })
  for (const payment of payments) {
    const refund = await Refund.findOne({ where: { paymentId: payment.id, status: { [Op.in]: ['PENDING', 'PROCESSING'] } } })
    if (refund) {
      try { await processRefundIntent(refund.id) }
      catch (error) {
        if (error.code !== 'REFUND_PARTIAL_CONFLICT') throw error
      }
    }
  }
}
