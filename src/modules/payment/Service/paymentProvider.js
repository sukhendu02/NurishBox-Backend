import { createHmac, timingSafeEqual } from 'node:crypto'
import { AppError, BadRequestError } from '../../../middleware/ErrorHandler.js'
import { razorpay } from '../../../Config/razorpay.js'

export function validHmac(body, signature, secret) {
  if (!secret || typeof signature !== 'string' || !/^[a-f\d]{64}$/i.test(signature)) return false
  const expected = createHmac('sha256', secret).update(body).digest()
  return timingSafeEqual(expected, Buffer.from(signature, 'hex'))
}

export function verifyCheckoutSignature(orderId, paymentId, signature) {
  if (!validHmac(`${orderId}|${paymentId}`, signature, process.env.RAZORPAY_KEY_SECRET)) {
    throw BadRequestError('Invalid payment signature')
  }
}

export async function fetchCheckedPayment(paymentId, providerOrderId, totalAmt) {
  let payment
  try {
    payment = await razorpay.payments.fetch(paymentId)
  } catch {
    throw new AppError('Payment status could not be confirmed. Please check again shortly.', 503, 'PAYMENT_VERIFICATION_UNAVAILABLE')
  }
  if (payment.id !== paymentId || payment.order_id !== providerOrderId ||
      Number(payment.amount) !== Math.round(Number(totalAmt) * 100) || payment.currency !== 'INR') {
    throw new AppError('Payment does not match this order', 422, 'PAYMENT_MISMATCH')
  }
  return payment
}
