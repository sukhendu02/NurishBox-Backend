import { Op } from 'sequelize'
import Notification from '../../../models/notification.js'
import { BadRequestError, NotFoundError } from '../../../middleware/ErrorHandler.js'
import { NOTIFICATION_AUDIENCES } from '../notification.events.js'

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i
const MAX_LIMIT = 100
const DEFAULT_LIMIT = 20
const WEB_AUDIENCES = new Set([
  NOTIFICATION_AUDIENCES.USER,
  NOTIFICATION_AUDIENCES.KITCHEN,
  NOTIFICATION_AUDIENCES.ADMIN,
])

function scope(audience, recipientId) {
  if (!WEB_AUDIENCES.has(audience) || typeof recipientId !== 'string' || !UUID.test(recipientId)) {
    throw BadRequestError('Invalid notification recipient')
  }
  return { audience, recipientId, clearedAt: null }
}

function parseLimit(value) {
  if (value === undefined) return DEFAULT_LIMIT
  if (typeof value !== 'string' || !/^[1-9]\d*$/.test(value) || Number(value) > MAX_LIMIT) {
    throw BadRequestError('limit must be an integer from 1 to 100')
  }
  return Number(value)
}

function parseCursor(value) {
  if (value === undefined) return null
  if (typeof value !== 'string' || !/^[A-Za-z0-9_-]{1,256}$/.test(value)) {
    throw BadRequestError('Invalid notification cursor')
  }
  try {
    const bytes = Buffer.from(value, 'base64url')
    if (bytes.toString('base64url') !== value) throw new Error('Noncanonical cursor')
    const cursor = JSON.parse(bytes.toString('utf8'))
    if (!cursor || Array.isArray(cursor) || Object.keys(cursor).sort().join(',') !== 'createdAt,id' ||
      typeof cursor.id !== 'string' || !UUID.test(cursor.id) ||
      typeof cursor.createdAt !== 'string' ||
      new Date(cursor.createdAt).toISOString() !== cursor.createdAt) throw new Error('Invalid cursor')
    return cursor
  } catch {
    throw BadRequestError('Invalid notification cursor')
  }
}

function item(row) {
  return {
    id: row.id,
    eventType: row.eventType,
    title: row.title,
    body: row.body,
    data: row.data,
    readAt: row.readAt ? row.readAt.toISOString() : null,
    createdAt: row.createdAt.toISOString(),
  }
}

export function countUnreadNotifications(audience, recipientId) {
  return Notification.count({ where: { ...scope(audience, recipientId), readAt: null } })
}

// Stable pagination uses the last item's creation time and ID.
export async function listInboxNotifications(audience, recipientId, { limit: rawLimit, before, unreadOnly } = {}) {
  const limit = parseLimit(rawLimit)
  const cursor = parseCursor(before)
  const where = scope(audience, recipientId)
  if (unreadOnly !== undefined && !['true', 'false'].includes(unreadOnly)) {
    throw BadRequestError('unreadOnly must be true or false')
  }
  if (unreadOnly === 'true') where.readAt = null
  if (cursor) where[Op.or] = [
    { createdAt: { [Op.lt]: cursor.createdAt } },
    { createdAt: cursor.createdAt, id: { [Op.lt]: cursor.id } },
  ]

  const rows = await Notification.findAll({
    where,
    order: [['createdAt', 'DESC'], ['id', 'DESC']],
    limit: limit + 1,
  })
  const page = rows.slice(0, limit)
  const nextCursor = rows.length > limit
    ? Buffer.from(JSON.stringify({ createdAt: page.at(-1).createdAt.toISOString(), id: page.at(-1).id })).toString('base64url')
    : null
  return { items: page.map(item), nextCursor, unreadCount: await countUnreadNotifications(audience, recipientId) }
}

export async function markInboxNotificationRead(audience, recipientId, id) {
  const where = { ...scope(audience, recipientId), id }
  if (typeof id !== 'string' || !UUID.test(id)) throw BadRequestError('Invalid notification ID')
  await Notification.update({ readAt: new Date() }, { where: { ...where, readAt: null } })
  const row = await Notification.findOne({ where })
  if (!row) throw NotFoundError('Notification')
  return item(row)
}

// Only unread, visible notifications belonging to this recipient are updated.
export async function markAllInboxNotificationsRead(audience, recipientId) {
  const [updatedCount] = await Notification.update(
    { readAt: new Date() },
    { where: { ...scope(audience, recipientId), readAt: null } },
  )
  return { updatedCount, unreadCount: await countUnreadNotifications(audience, recipientId) }
}
