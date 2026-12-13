import NotificationOutbox from '../../../models/notificationOutbox.js'

// Call this inside the transaction that commits the business change.
export function recordNotificationEvent({ eventType, payload, dedupeKey }, { transaction } = {}) {
  if (!transaction) throw new TypeError('A business transaction is required for notification events')
  return NotificationOutbox.create({ eventType, payload, dedupeKey }, { transaction })
}
