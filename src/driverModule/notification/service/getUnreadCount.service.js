import DriverNotification from '../../../models/driverNotification.js'

export async function getUnreadCount(driverId) {
  return DriverNotification.count({ where: { driverId, readAt: null } })
}
