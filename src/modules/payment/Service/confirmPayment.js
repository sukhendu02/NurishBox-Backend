import { Op } from 'sequelize'
import { sequelize } from '../../../Config/database.js'
import { AppError, NotFoundError } from '../../../middleware/ErrorHandler.js'
import Order from '../../../models/order.js'
import Payment from '../../../models/payment.js'
import Refund from '../../../models/refund.js'
import Coupon from '../../../models/coupon.js'
import CouponRedemption from '../../../models/couponRedemption.js'
import Cart from '../../../models/cart.js'
import CartItem from '../../../models/cartItems.js'
import OrderItem from '../../../models/orderItem.js'
import { recordKitchenOrderPlaced } from '../../notifications/service/recordKitchenOrderPlaced.js'

async function claimAttempt(order, providerPayment, transaction) {
  let attempt = await Payment.findOne({
    where: { razorpayPaymentId: providerPayment.id }, transaction, lock: transaction.LOCK.UPDATE,
  })
  if (attempt) {
    if (attempt.orderId !== order.id) throw new AppError('Payment belongs to another order', 422, 'PAYMENT_MISMATCH')
    return attempt
  }
  attempt = await Payment.findOne({
    where: { orderId: order.id, method: 'RAZORPAY', razorpayPaymentId: null },
    order: [['createdAt', 'ASC']], transaction, lock: transaction.LOCK.UPDATE,
  })
  if (attempt) {
    await attempt.update({ razorpayPaymentId: providerPayment.id }, { transaction })
    return attempt
  }
  return Payment.create({
    orderId: order.id, method: 'RAZORPAY', status: 'PENDING', amount: order.totalAmt,
    currency: 'INR', razorpayOrderId: providerPayment.order_id,
    razorpayPaymentId: providerPayment.id,
  }, { transaction })
}

async function redeemCoupon(order, transaction) {
  if (!order.couponId) return true
  const coupon = await Coupon.findByPk(order.couponId, { transaction, lock: transaction.LOCK.UPDATE })
  const now = new Date()
  if (!coupon || !coupon.isActive ||
      (coupon.startAt && now < coupon.startAt) || (coupon.endAt && now > coupon.endAt) ||
      (coupon.scope === 'USER' && coupon.userId !== order.userId) ||
      Number(order.subtotal) < Number(coupon.minOrderValue) ||
      (coupon.discountType === 'FREE_DELIVERY' && Number(order.deliveryFee) === 0)) return false

  const existing = await CouponRedemption.findOne({ where: { orderId: order.id }, transaction })
  if (existing) return true

  const totalUsed = await CouponRedemption.count({ where: { couponId: coupon.id, status: 'ACTIVE' }, transaction })
  const userUsed = await CouponRedemption.count({ where: { couponId: coupon.id, userId: order.userId, status: 'ACTIVE' }, transaction })
  if ((coupon.usageLimitTotal != null && totalUsed >= coupon.usageLimitTotal) ||
      (coupon.usageLimitPerUser != null && userUsed >= coupon.usageLimitPerUser)) return false

  if (coupon.firstOrderOnly) {
    const previous = await Order.count({
      where: { userId: order.userId, id: { [Op.ne]: order.id },
        status: { [Op.in]: ['PLACED', 'CONFIRMED', 'PREPARING', 'PREPARED', 'OUT_FOR_DELIVERY', 'DELIVERED'] } },
      transaction,
    })
    if (previous) return false
  }
  await CouponRedemption.create({
    couponId: coupon.id, userId: order.userId, orderId: order.id,
    discountAmount: order.couponDiscountAmount, status: 'ACTIVE',
  }, { transaction })
  return true
}

async function recordRefundIntent(order, attempt, reason, transaction) {
  if (attempt.status === 'REFUNDED') return
  if (attempt.status !== 'REFUND_PENDING') {
    await attempt.update({ status: 'REFUND_PENDING' }, { transaction })
  }
  await Refund.findOrCreate({
    where: { operationKey: `full:${attempt.id}` },
    defaults: { paymentId: attempt.id, amount: attempt.amount, status: 'PENDING', reason },
    transaction,
  })
}

async function clearMatchingCartItems(order, transaction) {
  const cart = await Cart.findOne({ where: { userId: order.userId }, transaction })
  if (!cart) return
  const items = await CartItem.findAll({ where: { cartId: cart.id }, transaction, lock: transaction.LOCK.UPDATE })
  const purchased = await OrderItem.findAll({ where: { orderId: order.id }, transaction })
  const quantities = new Map(purchased.map(item => [item.productId, item.quantity]))
  const purchasedAt = new Date(order.createdAt).getTime()
  const ids = items.filter(item => quantities.get(item.productId) === item.quantity &&
    new Date(item.updatedAt).getTime() <= purchasedAt).map(item => item.id)
  if (ids.length) await CartItem.destroy({ where: { id: { [Op.in]: ids }, cartId: cart.id }, transaction })
  if (order.couponId && cart.appliedCouponId === order.couponId) {
    await cart.update({ appliedCouponId: null }, { transaction })
  }
}

export async function confirmCapturedPayment({ orderId, providerPayment, razorpaySignature = null }) {
  if (providerPayment.status !== 'captured') {
    throw new AppError('Payment is still being verified', 409, 'PAYMENT_PROCESSING')
  }
  return sequelize.transaction(async transaction => {
    const order = await Order.findByPk(orderId, { transaction, lock: transaction.LOCK.UPDATE })
    if (!order) throw NotFoundError('Order')
    if (order.paymentExpiresAt === null || !order.paymentExpiresAt) {
      throw new AppError('Online order has no payment deadline', 409, 'PAYMENT_DEADLINE_MISSING')
    }
    const storedOrder = await Payment.findOne({
      where: { orderId, method: 'RAZORPAY', razorpayOrderId: providerPayment.order_id }, transaction,
    })
    if (!storedOrder || Number(providerPayment.amount) !== Math.round(Number(order.totalAmt) * 100) || providerPayment.currency !== 'INR') {
      throw new AppError('Payment does not match this order', 422, 'PAYMENT_MISMATCH')
    }
    const attempt = await claimAttempt(order, providerPayment, transaction)
    if (attempt.status === 'PAID' && !['PENDING', 'CANCELLED', 'REFUNDED'].includes(order.status)) {
      return { orderId, outcome: 'ALREADY_PLACED' }
    }
    if (attempt.status === 'REFUNDED') return { orderId, outcome: 'REFUNDED' }
    if (order.status !== 'PENDING') {
      await recordRefundIntent(order, attempt, order.status === 'CANCELLED' ? 'ORDER_CANCELLED' : 'DUPLICATE_PAYMENT', transaction)
      return { orderId, outcome: 'REFUND_PENDING' }
    }
    if (Date.now() >= new Date(order.paymentExpiresAt).getTime()) {
      await order.update({ status: 'CANCELLED', cancelledAt: new Date(), cancelledBy: 'SYSTEM', cancellationReason: 'PAYMENT_EXPIRED' }, { transaction })
      await recordRefundIntent(order, attempt, 'PAYMENT_EXPIRED', transaction)
      return { orderId, outcome: 'REFUND_PENDING' }
    }
    if (!(await redeemCoupon(order, transaction))) {
      await order.update({ status: 'CANCELLED', cancelledAt: new Date(), cancelledBy: 'SYSTEM', cancellationReason: 'COUPON_INVALID' }, { transaction })
      await recordRefundIntent(order, attempt, 'OTHER', transaction)
      return { orderId, outcome: 'REFUND_PENDING' }
    }
    const now = new Date()
    await attempt.update({ status: 'PAID', paidAt: now, ...(razorpaySignature ? { razorpaySignature } : {}) }, { transaction })
    await order.update({ status: 'PLACED', placedAt: now, paymentRetryLeaseUntil: null }, { transaction })
    await clearMatchingCartItems(order, transaction)
    await recordKitchenOrderPlaced(order, { transaction })
    return { orderId, outcome: 'PLACED' }
  })
}
