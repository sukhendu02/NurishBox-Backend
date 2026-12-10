import { sequelize } from '../../../Config/database.js'
import { CANCEL_ORDER_TIME_LIMIT } from '../../../constant/BusinessConstant.js'
import { CUSTOMER_CANCELLABLE_ORDER_STATUSES } from '../../../constant/orderStatus.js'
import { AppError, NotFoundError } from '../../../middleware/ErrorHandler.js'
import Order from '../../../models/order.js'
import Payment from '../../../models/payment.js'
import Refund from '../../../models/refund.js'
import CouponRedemption from '../../../models/couponRedemption.js'
import Delivery from '../../../models/delivery.js'
import DeliveryStatusLog from '../../../models/deliveryStatusLog.js'
import { processRefundIntent } from '../../payment/Service/paymentRecovery.js'

export const cancelOrderService = async (userId, orderId) => {
  const result = await sequelize.transaction(async transaction => {
    // The order lock serializes cancellation with payment confirmation and driver acceptance.
    const order = await Order.findOne({
      where: { id: orderId, userId }, transaction, lock: transaction.LOCK.UPDATE,
    })
    if (!order) throw NotFoundError('Order')

    if (order.status === 'CANCELLED' && order.cancelledBy === 'USER') {
      const payments = await Payment.findAll({ where: { orderId: order.id }, transaction })
      const refundStatus = payments.some(payment => payment.status === 'REFUND_FAILED')
        ? 'REFUND_FAILED'
        : payments.some(payment => payment.status === 'REFUND_PENDING')
          ? 'REFUND_PENDING'
          : payments.some(payment => payment.status === 'REFUNDED') ? 'REFUNDED' : null
      return { orderId: order.id, status: order.status, cancelledAt: order.cancelledAt,
        alreadyCancelled: true, refundIds: [], refundStatus }
    }
    if (!CUSTOMER_CANCELLABLE_ORDER_STATUSES.includes(order.status)) {
      throw new AppError('This order cannot be cancelled', 409, 'ORDER_NOT_CANCELLABLE')
    }

    const placedAt = order.placedAt && new Date(order.placedAt).getTime()
    if (!Number.isFinite(placedAt)) {
      throw new AppError('Order placement time is unavailable', 409, 'ORDER_PLACED_AT_MISSING')
    }
    const now = new Date()
    if (now.getTime() >= placedAt + CANCEL_ORDER_TIME_LIMIT) {
      throw new AppError('The 120-second cancellation window has expired', 409, 'CANCELLATION_WINDOW_EXPIRED')
    }

    // Acceptance is allowed. Pickup is the cutoff even if the 120 seconds have not elapsed.
    const delivery = await Delivery.findOne({
      where: { orderId: order.id }, transaction, lock: transaction.LOCK.UPDATE,
    })
    if (delivery && !['AVAILABLE', 'ASSIGNED', 'CANCELLED'].includes(delivery.status)) {
      throw new AppError('This order has already been picked up', 409, 'ORDER_ALREADY_PICKED_UP')
    }

    const payments = await Payment.findAll({
      where: { orderId: order.id }, transaction, lock: transaction.LOCK.UPDATE,
    })
    const refundIds = []
    for (const payment of payments) {
      if (payment.method === 'COD' && payment.status === 'PENDING') {
        await payment.update({ status: 'CANCELLED' }, { transaction })
      } else if (payment.method === 'RAZORPAY' && payment.status === 'PAID') {
        if (!payment.razorpayPaymentId) {
          throw new AppError('Paid order has no provider payment ID', 409, 'PAYMENT_RECONCILIATION_REQUIRED')
        }
        const [refund] = await Refund.findOrCreate({
          where: { operationKey: `full:${payment.id}` },
          defaults: { paymentId: payment.id, amount: payment.amount,
            status: 'PENDING', reason: 'ORDER_CANCELLED' },
          transaction,
        })
        refundIds.push(refund.id)
        await payment.update({ status: 'REFUND_PENDING' }, { transaction })
      }
    }

    await order.update({ status: 'CANCELLED', cancelledAt: now,
      cancelledBy: 'USER', cancellationReason: 'Cancelled by customer' }, { transaction })
    await CouponRedemption.update({ status: 'VOIDED' }, {
      where: { orderId: order.id, status: 'ACTIVE' }, transaction,
    })

    if (delivery && delivery.status !== 'CANCELLED') {
      const fromStatus = delivery.status
      await delivery.update({ status: 'CANCELLED', cancelReason: 'Order cancelled by customer',
        version: delivery.version + 1 }, { transaction })
      await DeliveryStatusLog.create({ deliveryId: delivery.id, fromStatus,
        toStatus: 'CANCELLED', actorType: 'SYSTEM', note: 'Customer cancelled the order' },
      { transaction })
    }

    return { orderId: order.id, status: 'CANCELLED', cancelledAt: now,
      alreadyCancelled: false, refundIds }
  })

  // The provider call must happen after commit. A failed call leaves the durable
  // refund intent for payment recovery; it does not undo a successful cancellation.
  let refundsProcessed = result.refundIds.length > 0
  for (const refundId of result.refundIds) {
    try {
      const refund = await processRefundIntent(refundId)
      if (refund?.status !== 'PROCESSED') refundsProcessed = false
    }
    catch (error) {
      refundsProcessed = false
      console.error('Cancellation refund pending recovery:', refundId, error)
    }
  }
  const { refundIds, ...response } = result
  return { ...response, refundStatus: refundIds.length
    ? (refundsProcessed ? 'REFUNDED' : 'REFUND_PENDING') : response.refundStatus ?? null }
}
