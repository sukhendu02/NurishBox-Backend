// Keep legacy `payment` responses deterministic while orders store multiple attempts.
export function selectOrderPayment(payments = [], orderStatus = null) {
  if (!payments.length) return null
  const cod = payments.find(payment => payment.method === 'COD')
  if (cod) return cod
  const paid = payments.find(payment => payment.status === 'PAID')
  if (paid) return paid
  if (orderStatus === 'CANCELLED') {
    return payments.find(payment => payment.status === 'REFUND_FAILED') ||
      payments.find(payment => payment.status === 'REFUND_PENDING') ||
      payments.find(payment => payment.status === 'PROCESSING') ||
      payments.find(payment => payment.status === 'REFUNDED') ||
      payments.find(payment => payment.status === 'FAILED') || payments[0]
  }
  return payments.find(payment => payment.status === 'PROCESSING') ||
    payments.find(payment => payment.status === 'FAILED') ||
    payments.find(payment => payment.status === 'PENDING') || payments[0]
}

export function attachSelectedPayment(order) {
  if (!order) return order
  const selected = selectOrderPayment(order.payments || [], order.status)
  if (typeof order.setDataValue === 'function') order.setDataValue('payment', selected)
  else if (order.payments) order.payment = selected
  return order
}
