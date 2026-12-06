import { AppError, BadRequestError, NotFoundError } from '../../../middleware/ErrorHandler.js'
import { sequelize } from '../../../Config/database.js'
import Order from '../../../models/order.js'
import Payment from '../../../models/payment.js'
import OrderItem from '../../../models/orderItem.js'
import Address from '../../../models/address.js'
import { verifyCheckoutSignature, fetchCheckedPayment, validHmac } from './paymentProvider.js'
import { confirmCapturedPayment } from './confirmPayment.js'
import { selectOrderPayment } from '../../../utils/selectOrderPayment.js'
import { reconcileOrderPayments, recoverRefundsForOrder, expirePendingOrder, syncRefundEvent } from './paymentRecovery.js'

// Preserve the old `payment` response while selecting it deliberately from all attempts.
export async function fetchFullOrder(orderId) {
  const order = await Order.findByPk(orderId, {
    include: [
      { model: OrderItem, as: 'items', attributes: ['id', 'productId', 'productName', 'productImage', 'productCategory', 'quantity', 'unitPrice', 'totalPrice'] },
      { model: Payment, as: 'payments', attributes: ['id', 'method', 'status', 'amount', 'currency', 'razorpayOrderId', 'razorpayPaymentId', 'paidAt'] },
      { model: Address, as: 'address', attributes: ['label', 'line1', 'line2', 'landmark', 'city', 'state', 'pincode', 'country'] },
    ],
  })
  if (!order) return null
  const payments = order.payments || []
  const primary = selectOrderPayment(payments, order.status)
  order.setDataValue('payment', primary)
  return order
}

export async function verifyPaymentService(userId, { orderId, razorpayOrderId, razorpayPaymentId, razorpaySignature }) {
  if (!orderId || !razorpayOrderId || !razorpayPaymentId || !razorpaySignature) {
    throw BadRequestError('Missing required payment details')
  }
  const order = await Order.findOne({ where: { id: orderId, userId } })
  if (!order) throw NotFoundError('Order')
  const original = await Payment.findOne({
    where: { orderId, method: 'RAZORPAY', razorpayOrderId },
    order: [['createdAt', 'ASC']],
  })
  if (!original) throw BadRequestError('Razorpay order does not match this order')
  verifyCheckoutSignature(original.razorpayOrderId, razorpayPaymentId, razorpaySignature)
  const providerPayment = await fetchCheckedPayment(razorpayPaymentId, original.razorpayOrderId, order.totalAmt)
  const result = await confirmCapturedPayment({ orderId, providerPayment, razorpaySignature })
  if (result.outcome === 'REFUND_PENDING') await recoverRefundsForOrder(orderId)
  if (result.outcome === 'REFUNDED') {
    throw new AppError('This payment has already been refunded.', 409, 'PAYMENT_REFUNDED')
  }
  if (result.outcome === 'REFUND_PENDING') {
    throw new AppError('Payment was captured but the order could not be placed. Refund is pending.', 409, 'REFUND_PENDING')
  }
  return fetchFullOrder(orderId)
}

async function handleCaptured(entity) {
  if (!entity?.id || !entity?.order_id) throw BadRequestError('Invalid captured payment payload')
  const original = await Payment.findOne({
    where: { razorpayOrderId: entity.order_id, method: 'RAZORPAY' },
    order: [['createdAt', 'ASC']],
  })
  if (!original) throw new AppError('Captured payment has no matching local order', 503, 'PAYMENT_RECONCILIATION_REQUIRED')
  const order = await Order.findByPk(original.orderId)
  if (!order) throw new AppError('Captured payment has no matching local order', 503, 'PAYMENT_RECONCILIATION_REQUIRED')
  const providerPayment = await fetchCheckedPayment(entity.id, entity.order_id, order.totalAmt)
  const result = await confirmCapturedPayment({ orderId: order.id, providerPayment })
  if (result.outcome === 'REFUND_PENDING') await recoverRefundsForOrder(order.id)
}

async function handleFailed(entity) {
  if (!entity?.id || !entity?.order_id) throw BadRequestError('Invalid failed payment payload')
  await sequelize.transaction(async transaction => {
    const original = await Payment.findOne({ where: { razorpayOrderId: entity.order_id, method: 'RAZORPAY' }, transaction })
    if (!original) return
    const order = await Order.findByPk(original.orderId, { transaction, lock: transaction.LOCK.UPDATE })
    if (!order) return
    let attempt = await Payment.findOne({ where: { razorpayPaymentId: entity.id }, transaction, lock: transaction.LOCK.UPDATE })
    if (attempt && attempt.orderId !== order.id) throw new AppError('Payment belongs to another order', 422, 'PAYMENT_MISMATCH')
    if (!attempt) {
      attempt = await Payment.findOne({
        where: { orderId: order.id, method: 'RAZORPAY', razorpayPaymentId: null },
        transaction, lock: transaction.LOCK.UPDATE,
      })
      if (attempt) await attempt.update({ razorpayPaymentId: entity.id }, { transaction })
      else attempt = await Payment.create({
        orderId: order.id, method: 'RAZORPAY', razorpayOrderId: entity.order_id,
        razorpayPaymentId: entity.id, amount: order.totalAmt, currency: 'INR', status: 'PENDING',
      }, { transaction })
    }
    if (['PENDING', 'PROCESSING', 'FAILED'].includes(attempt.status)) {
      await attempt.update({ status: 'FAILED', failedAt: new Date(),
        failureMessage: 'Payment failed' }, { transaction })
    }
    if (order.status === 'PENDING' && order.paymentRetryLeaseUntil) {
      await order.update({ paymentRetryLeaseUntil: null }, { transaction })
    }
  })
}

export async function handleWebhookService(rawBody, signature) {
  if (!validHmac(rawBody, signature, process.env.RAZORPAY_WEBHOOK_SECRET)) {
    throw BadRequestError('Invalid webhook signature')
  }
  const event = JSON.parse(rawBody.toString())
  switch (event.event) {
    case 'payment.captured':
      await handleCaptured(event.payload?.payment?.entity)
      break
    case 'payment.failed':
      await handleFailed(event.payload?.payment?.entity)
      if (event.payload?.payment?.entity?.order_id) {
        const source = await Payment.findOne({ where: { razorpayOrderId: event.payload.payment.entity.order_id } })
        if (source) {
          await reconcileOrderPayments(source.orderId)
          await expirePendingOrder(source.orderId, { reconcile: false })
        }
      }
      break
    case 'payment.authorized':
      if (event.payload?.payment?.entity?.order_id) {
        const source = await Payment.findOne({ where: { razorpayOrderId: event.payload.payment.entity.order_id } })
        if (source) {
          await reconcileOrderPayments(source.orderId)
          await expirePendingOrder(source.orderId, { reconcile: false })
        }
      }
      break
    case 'order.paid':
      if (event.payload?.payment?.entity?.id) await handleCaptured(event.payload.payment.entity)
      break
    case 'refund.created':
    case 'refund.processed':
    case 'refund.failed':
      await syncRefundEvent({ ...event.payload?.refund?.entity,
        status: event.event === 'refund.processed' ? 'processed' : event.event === 'refund.failed' ? 'failed' : 'created' })
      break
    default:
      break
  }
  return { received: true }
}
