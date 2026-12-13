import DriverNotification from '../../../models/driverNotification.js'

export async function clearDriverNotifications(driverId) {
  // Push attempt dedupe records are separate and remain intact.
  await DriverNotification.destroy({ where: { driverId } })
}
