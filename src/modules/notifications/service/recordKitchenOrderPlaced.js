import { recordNotificationEvent } from '../../../driverModule/notification/outbox/notificationOutbox.service.js'

// Record the kitchen alert with the order's PLACED transition. The outbox
// relay publishes it after commit, then the worker creates the inbox item.
export function recordKitchenOrderPlaced(order, { transaction }) {
  if (!order.kitchenId) return null
  return recordNotificationEvent({
    eventType: 'KITCHEN_ORDER_PLACED',
    payload: { orderId: order.id, kitchenId: order.kitchenId },
    dedupeKey: `kitchen-order-placed:${order.id}`,
  }, { transaction })
}
