import { Op } from 'sequelize'
import DriverNotification from '../../../models/driverNotification.js'
import { BadRequestError } from '../../../middleware/ErrorHandler.js'
import { getUnreadCount } from './getUnreadCount.service.js'
import { UUID } from './notificationValidation.js'

const MAX_IDS = 100

export async function markNotificationsRead(driverId, selection) {
  if (!selection || typeof selection !== 'object' || Array.isArray(selection)) throw BadRequestError('Choose ids or all')
  const keys = Object.keys(selection)
  const all = keys.length === 1 && keys[0] === 'all' && selection.all === true
  const ids = keys.length === 1 && keys[0] === 'ids' && Array.isArray(selection.ids) ? selection.ids : null
  if (!all && (!ids || ids.length < 1 || ids.length > MAX_IDS || ids.some(id => typeof id !== 'string' || !UUID.test(id)))) {
    throw BadRequestError('Choose all: true or 1 to 100 notification ids')
  }

  const where = { driverId, readAt: null }
  if (!all) where.id = { [Op.in]: [...new Set(ids)] }
  await DriverNotification.update({ readAt: new Date() }, { where })
  return getUnreadCount(driverId)
}
