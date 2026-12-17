import Notification from '../../../models/notification.js'
import { getNotificationEvent, NOTIFICATION_AUDIENCES } from '../notification.events.js'

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i
const WEB_AUDIENCES = new Set([
  NOTIFICATION_AUDIENCES.USER,
  NOTIFICATION_AUDIENCES.KITCHEN,
  NOTIFICATION_AUDIENCES.ADMIN,
])

// Save one web inbox item for an outbox event and recipient. The unique database
// key makes retries return the original row, even after the recipient clears it.
export async function createNotification({ eventId, eventType, recipientId, payload }, { transaction } = {}) {
  if (typeof eventId !== 'string' || !UUID.test(eventId)) throw new TypeError('Valid eventId is required')
  if (typeof recipientId !== 'string' || !UUID.test(recipientId)) throw new TypeError('Valid recipientId is required')
  if (!payload || typeof payload !== 'object' || Array.isArray(payload)) {
    throw new TypeError('Notification payload must be an object')
  }

  const definition = getNotificationEvent(eventType)
  if (!WEB_AUDIENCES.has(definition.audience) || !definition.persistent) {
    throw new TypeError('This event does not use the shared web inbox')
  }

  const { resource, idField } = definition.target
  const targetId = payload[idField]
  if (!Object.hasOwn(payload, idField) || typeof targetId !== 'string' || !UUID.test(targetId)) {
    throw new TypeError(`Valid ${idField} is required for ${eventType}`)
  }

  const [notification, created] = await Notification.findOrCreate({
    where: { eventId, audience: definition.audience, recipientId },
    defaults: {
      eventType,
      title: definition.title,
      body: definition.body,
      data: {
        [idField]: targetId,
        target: { resource, id: targetId },
      },
    },
    transaction,
  })

  return { notification, created }
}
