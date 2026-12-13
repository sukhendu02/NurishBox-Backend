import { Op, UniqueConstraintError } from 'sequelize'
import { sequelize } from '../../../Config/database.js'
import Driver from '../../../models/driver.js'
import { BadRequestError, ForbiddenError, NotFoundError, UnauthorizedError, ConflictError } from '../../../middleware/ErrorHandler.js'

export function validateFcmToken(token) {
  if (token === null) return null
  if (typeof token !== 'string' || !token.trim() || token !== token.trim() || Buffer.byteLength(token, 'utf8') > 2048) {
    throw BadRequestError('Invalid FCM token')
  }
  return token
}

// Push workers must check this again just before sending.
export function getCurrentFcmToken(driver) {
  return driver?.fcmToken && driver.fcmSessionVersion === driver.sessionVersion
    ? driver.fcmToken : null
}

// The unique DB index is the final guard when two drivers register one token.
export async function retryFcmTransfer(action) {
  for (let attempt = 0; attempt < 3; attempt++) {
    try { return await action() }
    catch (error) {
      if (!(error instanceof UniqueConstraintError) && error.parent?.code !== '40P01') throw error
      if (attempt === 2) throw ConflictError('FCM token registration conflicted; retry')
    }
  }
}

export async function bindFcmToken(driver, token, version, transaction, values = {}) {
  if (token) {
    await Driver.update({ fcmToken: null, fcmSessionVersion: null, fcmTokenUpdatedAt: null }, {
      where: { fcmToken: token, id: { [Op.ne]: driver.id } }, transaction,
    })
  }
  await driver.update({
    ...values,
    fcmToken: token,
    fcmSessionVersion: token ? version : null,
    fcmTokenUpdatedAt: token ? new Date() : null,
  }, { transaction })
}

export async function updateDriverFcmTokenService(driverId, expectedVersion, input) {
  if (!Object.hasOwn(input ?? {}, 'token')) throw BadRequestError('token is required')
  const token = validateFcmToken(input.token)
  return retryFcmTransfer(() => sequelize.transaction(async transaction => {
    const driver = await Driver.findByPk(driverId, { transaction, lock: transaction.LOCK.UPDATE })
    if (!driver) throw NotFoundError('Driver')
    if (driver.sessionVersion !== expectedVersion) throw UnauthorizedError('Session expired')
    if (['SUSPENDED', 'INACTIVE'].includes(driver.status)) throw ForbiddenError('Account is not active')
    await bindFcmToken(driver, token, driver.sessionVersion, transaction)
    return { success: true }
  }))
}
