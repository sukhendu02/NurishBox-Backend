import { QUEUE_NAMES, createWorker } from '../src/insfrastrucure/bullmq/index.js'
import { NOTIFICATION_EVENT_JOB } from '../src/driverModule/notification/outbox/notificationOutbox.relay.js'
import { processNotificationEvent } from '../src/driverModule/notification/worker/processNotificationEvent.js'
import { processNewOrderEvent } from '../src/driverModule/notification/worker/processNewOrderEvent.js'
import NotificationOutbox from '../src/models/notificationOutbox.js'
import { getPushMessaging } from '../src/insfrastrucure/firebase/firebase.messaging.js'
import { getNotificationEvent, NOTIFICATION_AUDIENCES } from '../src/modules/notifications/notification.events.js'
import { processWebNotificationEvent } from '../src/modules/notifications/worker/processWebNotificationEvent.js'

export function startNotificationWorker() {
  if (process.env.PUSH_ENABLED === 'true') getPushMessaging()
  return createWorker(QUEUE_NAMES.notification, {
    [NOTIFICATION_EVENT_JOB]: async data => {
      // The event type is in PostgreSQL; jobs carry only an event ID.
      const event = await NotificationOutbox.findByPk(data.eventId, { attributes: ['eventType'] })
      if (!event) throw new Error('Notification outbox event missing')
      const definition = getNotificationEvent(event.eventType)
      if (definition.audience === NOTIFICATION_AUDIENCES.DRIVER) {
        if (event.eventType === 'NEW_ORDER') return processNewOrderEvent(data)
        return processNotificationEvent(data)
      }
      return processWebNotificationEvent(data)
    },
  })
}
