import { sequelize } from '../../../Config/database.js'
import NotificationOutbox from '../../../models/notificationOutbox.js'
import { getNotificationEvent, NOTIFICATION_AUDIENCES } from '../notification.events.js'
import { createNotification } from '../service/notification.service.js'

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i
const RECIPIENT_FIELD = Object.freeze({
  [NOTIFICATION_AUDIENCES.USER]: 'userId',
  [NOTIFICATION_AUDIENCES.KITCHEN]: 'kitchenId',
  [NOTIFICATION_AUDIENCES.ADMIN]: 'adminId',
})

// The event may name one recipient or provide a list for the same audience.
function recipientsFrom(payload, audience) {
  if (!payload || typeof payload !== 'object' || Array.isArray(payload)) {
    throw new TypeError('Invalid notification payload')
  }
  const field = RECIPIENT_FIELD[audience]
  if (!field) throw new TypeError('Unsupported web notification audience')
  const ids = payload.recipients ?? (payload[field] ? [payload[field]] : null)
  if (!Array.isArray(ids) || ids.length < 1 || ids.length > 100 ||
      ids.some(id => typeof id !== 'string' || !UUID.test(id))) {
    throw new TypeError('Invalid notification recipients')
  }
  return [...new Set(ids)]
}

// A failed batch rolls back all inbox rows, so BullMQ can retry the whole event.
export async function processWebNotificationEvent({ eventId }) {
  if (typeof eventId !== 'string' || !UUID.test(eventId)) throw new TypeError('Invalid notification event ID')
  const event = await NotificationOutbox.findByPk(eventId)
  if (!event) throw new Error('Notification outbox event missing')
  const definition = getNotificationEvent(event.eventType)
  if (!RECIPIENT_FIELD[definition.audience] || !definition.persistent) {
    throw new TypeError(`Unsupported web notification event: ${event.eventType}`)
  }
  const recipients = recipientsFrom(event.payload, definition.audience)

  const created = await sequelize.transaction(async transaction => {
    let count = 0
    for (const recipientId of recipients) {
      const result = await createNotification({
        eventId: event.id,
        eventType: event.eventType,
        recipientId,
        payload: event.payload,
      }, { transaction })
      if (result.created) count++
    }
    return count
  })

  console.info(JSON.stringify({
    event: 'web_notification_event_processed',
    eventType: event.eventType,
    audience: definition.audience,
    recipients: recipients.length,
    inboxCreated: created,
  }))
  return { recipients: recipients.length, inboxCreated: created }
}
