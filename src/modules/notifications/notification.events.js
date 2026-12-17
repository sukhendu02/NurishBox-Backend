// Shared notification definitions. Business modules choose an event and recipient;
// the notification service will create the inbox item and select delivery channels.
export const NOTIFICATION_AUDIENCES = Object.freeze({
  USER: 'USER',
  KITCHEN: 'KITCHEN',
  ADMIN: 'ADMIN',
  DRIVER: 'DRIVER',
})

// Targets describe where a notification opens. Each frontend maps the target to
// its own route or screen, so the same event works on web and future mobile apps.
const orderTarget = Object.freeze({ resource: 'ORDER', idField: 'orderId' })
const paymentTarget = Object.freeze({ resource: 'PAYMENT', idField: 'paymentId' })
const driverTarget = Object.freeze({ resource: 'DRIVER', idField: 'driverId' })
const documentTarget = Object.freeze({ resource: 'DRIVER_DOCUMENT', idField: 'documentId' })
const depositTarget = Object.freeze({ resource: 'CASH_DEPOSIT', idField: 'cashDepositId' })

const define = (audience, title, body, target, options = {}) => Object.freeze({
  audience,
  title,
  body,
  target,
  // New-order driver alerts expire quickly and do not enter the persistent inbox.
  persistent: options.persistent !== false,
})

export const NOTIFICATION_EVENTS = Object.freeze({
  // Customer web inbox; the same events can reach a customer app later.
  CUSTOMER_ORDER_PLACED: define('USER', 'Order placed', 'Your order has been placed.', orderTarget),
  CUSTOMER_ORDER_CONFIRMED: define('USER', 'Order confirmed', 'Your order has been confirmed.', orderTarget),
  CUSTOMER_ORDER_PREPARING: define('USER', 'Order update', 'Your order is being prepared.', orderTarget),
  CUSTOMER_ORDER_OUT_FOR_DELIVERY: define('USER', 'Out for delivery', 'Your order is on its way.', orderTarget),
  CUSTOMER_ORDER_DELIVERED: define('USER', 'Order delivered', 'Your order has been delivered.', orderTarget),
  CUSTOMER_ORDER_CANCELLED: define('USER', 'Order cancelled', 'Your order was cancelled.', orderTarget),
  CUSTOMER_PAYMENT_FAILED: define('USER', 'Payment update', 'Your order payment needs attention.', orderTarget),
  CUSTOMER_REFUND_UPDATED: define('USER', 'Refund update', 'There is an update on your refund.', orderTarget),

  // A kitchen inbox belongs to the kitchen, rather than an individual staff login.
  KITCHEN_ORDER_PLACED: define('KITCHEN', 'New order', 'A new order is ready to review.', orderTarget),
  KITCHEN_ORDER_CANCELLED: define('KITCHEN', 'Order cancelled', 'A kitchen order was cancelled.', orderTarget),

  // Admin delivery begins when admin identity and inbox APIs are available.
  ADMIN_ORDER_ISSUE: define('ADMIN', 'Order needs attention', 'An order needs review.', orderTarget),
  ADMIN_PAYMENT_ISSUE: define('ADMIN', 'Payment needs attention', 'A payment needs review.', paymentTarget),

  // Existing driver event names are kept for compatibility with the current worker.
  NEW_ORDER: define('DRIVER', 'New order available', 'A new order is available.', orderTarget,
    { persistent: false }),
  ORDER_CANCELLED: define('DRIVER', 'Order update', 'An assigned order was cancelled.', orderTarget),
  ORDER_ASSIGNED: define('DRIVER', 'Order assigned', 'An order was assigned to you.', orderTarget),
  ORDER_REASSIGNED: define('DRIVER', 'Order update', 'An order assignment changed.', orderTarget),
  ACCOUNT_APPROVED: define('DRIVER', 'Account approved', 'Your driver account is approved.', driverTarget),
  ACCOUNT_SUSPENDED: define('DRIVER', 'Account update', 'Your driver account status changed.', driverTarget),
  DOCUMENT_REJECTED: define('DRIVER', 'Document update', 'A driver document needs your attention.', documentTarget),
  CASH_DEPOSIT_RECORDED: define('DRIVER', 'Cash deposit update', 'A cash deposit was recorded.', depositTarget),
})

export function getNotificationEvent(eventType) {
  if (!Object.hasOwn(NOTIFICATION_EVENTS, eventType)) {
    throw new TypeError(`Unknown notification event: ${eventType}`)
  }
  return NOTIFICATION_EVENTS[eventType]
}
