import {
  clearDriverNotifications,
  getUnreadCount,
  listDriverNotifications,
  markNotificationsRead,
} from '../service/index.js'

export async function listNotifications(req, res) {
  const result = await listDriverNotifications(req.driver.id, req.query)
  res.json({ success: true, ...result })
}

export async function unreadCount(req, res) {
  res.json({ success: true, unreadCount: await getUnreadCount(req.driver.id) })
}

export async function markRead(req, res) {
  const count = await markNotificationsRead(req.driver.id, req.body)
  res.json({ success: true, unreadCount: count })
}

export async function clearNotifications(req, res) {
  await clearDriverNotifications(req.driver.id)
  res.status(204).end()
}
