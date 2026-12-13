import { Op } from 'sequelize'
import DriverNotification from '../../../models/driverNotification.js'
import { BadRequestError } from '../../../middleware/ErrorHandler.js'
import { getUnreadCount } from './getUnreadCount.service.js'
import { UUID } from './notificationValidation.js'

const ISO_DATE = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z$/
const DEFAULT_LIMIT = 20
const MAX_LIMIT = 100

function parseLimit(value) {
  if (value === undefined) return DEFAULT_LIMIT
  if (typeof value !== 'string' || !/^[1-9]\d*$/.test(value)) throw BadRequestError('limit must be an integer from 1 to 100')
  const limit = Number(value)
  if (limit > MAX_LIMIT) throw BadRequestError('limit must be an integer from 1 to 100')
  return limit
}

// The cursor contains the last row's ordering fields, never a driver ID.
function encodeCursor(row) {
  return Buffer.from(JSON.stringify({ createdAt: row.createdAt.toISOString(), id: row.id })).toString('base64url')
}

function parseCursor(value) {
  if (value === undefined) return null
  if (typeof value !== 'string' || !/^[A-Za-z0-9_-]{1,256}$/.test(value)) throw BadRequestError('Invalid notification cursor')
  try {
    const decoded = Buffer.from(value, 'base64url')
    if (decoded.toString('base64url') !== value) throw new Error('Noncanonical cursor')
    const cursor = JSON.parse(decoded.toString('utf8'))
    if (!cursor || Array.isArray(cursor) || Object.keys(cursor).sort().join(',') !== 'createdAt,id'
      || typeof cursor.createdAt !== 'string' || !ISO_DATE.test(cursor.createdAt)
      || Number.isNaN(Date.parse(cursor.createdAt)) || new Date(cursor.createdAt).toISOString() !== cursor.createdAt
      || typeof cursor.id !== 'string' || !UUID.test(cursor.id)) throw new Error('Invalid cursor fields')
    return cursor
  } catch {
    throw BadRequestError('Invalid notification cursor')
  }
}

function toItem(row) {
  return {
    id: row.id,
    type: row.type,
    title: row.title,
    body: row.body,
    data: row.data,
    readAt: row.readAt ? row.readAt.toISOString() : null,
    createdAt: row.createdAt.toISOString(),
  }
}

export async function listDriverNotifications(driverId, { limit: rawLimit, before } = {}) {
  const limit = parseLimit(rawLimit)
  const cursor = parseCursor(before)
  const where = { driverId }
  if (cursor) {
    where[Op.or] = [
      { createdAt: { [Op.lt]: cursor.createdAt } },
      { createdAt: cursor.createdAt, id: { [Op.lt]: cursor.id } },
    ]
  }

  // Fetch one extra row to determine whether a next page exists.
  const rows = await DriverNotification.findAll({ where, order: [['createdAt', 'DESC'], ['id', 'DESC']], limit: limit + 1 })
  const page = rows.slice(0, limit)
  return {
    items: page.map(toItem),
    nextCursor: rows.length > limit ? encodeCursor(page.at(-1)) : null,
    unreadCount: await getUnreadCount(driverId),
  }
}
