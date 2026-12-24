import {
  countUnreadNotifications,
  listInboxNotifications,
  markInboxNotificationRead,
} from '../service/notificationInbox.service.js'
import { NOTIFICATION_AUDIENCES } from '../notification.events.js'

export async function listKitchenNotifications(req, res) {
  const result = await listInboxNotifications(NOTIFICATION_AUDIENCES.KITCHEN, req.kitchenAuth.kitchenId, req.query)
  res.status(200).json({ success: true, ...result })
}

export async function getKitchenUnreadCount(req, res) {
  const unreadCount = await countUnreadNotifications(NOTIFICATION_AUDIENCES.KITCHEN, req.kitchenAuth.kitchenId)
  res.status(200).json({ success: true, unreadCount })
}

export async function markKitchenNotificationRead(req, res) {
  const notification = await markInboxNotificationRead(
    NOTIFICATION_AUDIENCES.KITCHEN, req.kitchenAuth.kitchenId, req.params.id,
  )
  res.status(200).json({ success: true, notification })
}
