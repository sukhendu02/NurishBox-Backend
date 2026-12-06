// Customer order tracking
export const POLL_INTERVAL_MS = 5000

export const STATUS_SEQUENCE = [
  'PLACED',
  'CONFIRMED',
  'PREPARING',
  'OUT_FOR_DELIVERY',
  'DELIVERED',
]

export const TERMINAL_STATUSES = new Set(['DELIVERED', 'CANCELLED', 'FAILED', 'REFUNDED'])

// Orders that a driver can accept from a kitchen.
export const OPEN_ORDER_STATUSES = ['CONFIRMED', 'PREPARING', 'PREPARED']

// An assigned delivery is active until it is delivered or cancelled.
export const ACTIVE_DELIVERY_STATES = ['ASSIGNED', 'PICKED_UP']

// Orders that can no longer have an active delivery.
export const DEAD_ORDER_STATUSES = ['CANCELLED', 'REFUNDED', 'DELIVERED']

// Customer cancellation is allowed during these stages, subject to the time
// limit and to the delivery not having been picked up.
export const CUSTOMER_CANCELLABLE_ORDER_STATUSES = [
  'PLACED', 'CONFIRMED', 'PREPARING', 'PREPARED', 'OUT_FOR_DELIVERY',
]

// Pickup is normally allowed after preparation. An optional driver setting
// also allows pickup while the kitchen is still preparing the order.
export const PICKUP_READY_ORDER_STATUSES = ['PREPARED', 'OUT_FOR_DELIVERY']
export const PICKUP_EARLY_ORDER_STATUSES = ['PREPARING', ...PICKUP_READY_ORDER_STATUSES]
