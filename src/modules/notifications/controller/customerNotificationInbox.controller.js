import {
  countUnreadNotifications,
  listInboxNotifications,
  markInboxNotificationRead,
  markAllInboxNotificationsRead,
} from '../service/notificationInbox.service.js'
import { NOTIFICATION_AUDIENCES } from '../notification.events.js'

const audience = NOTIFICATION_AUDIENCES.USER

export async function listCustomerNotifications(req, res) {
  const result = await listInboxNotifications(audience, req.user.id, req.query)
  res.status(200).json({ success: true, ...result })
}

export async function getCustomerUnreadCount(req, res) {
  const unreadCount = await countUnreadNotifications(audience, req.user.id)
  res.status(200).json({ success: true, unreadCount })
}

export async function markCustomerNotificationRead(req, res) {
  const notification = await markInboxNotificationRead(audience, req.user.id, req.params.id)
  const unreadCount = await countUnreadNotifications(audience, req.user.id)
  res.status(200).json({ success: true, notification, unreadCount })
}

export async function markAllCustomerNotificationsRead(req, res) {
  const result = await markAllInboxNotificationsRead(audience, req.user.id)
  res.status(200).json({ success: true, ...result })
}
