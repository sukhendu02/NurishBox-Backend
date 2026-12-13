import DeliveryStatusLog from '../../../models/deliveryStatusLog.js'
import { recordNotificationEvent } from './notificationOutbox.service.js'

// Call inside the order cancellation transaction after the order update.
export async function closeCancelledDelivery({ order, delivery, reason, note, transaction }) {
  if (!delivery || delivery.status === 'CANCELLED') return false
  const fromStatus = delivery.status
  await delivery.update({ status: 'CANCELLED', cancelReason: reason,
    version: delivery.version + 1 }, { transaction })
  await DeliveryStatusLog.create({ deliveryId: delivery.id, fromStatus,
    toStatus: 'CANCELLED', actorType: 'SYSTEM', note }, { transaction })

  // Only an assigned driver needs a persistent cancellation notification.
  if (fromStatus === 'ASSIGNED' && delivery.driverId) {
    await recordNotificationEvent({
      eventType: 'ORDER_CANCELLED',
      payload: { driverId: delivery.driverId, orderId: order.id, deliveryId: delivery.id },
      dedupeKey: `order-cancelled:${order.id}:${delivery.driverId}`,
    }, { transaction })
  }
  return true
}
