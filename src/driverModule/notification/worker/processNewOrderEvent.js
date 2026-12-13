import { randomUUID } from 'node:crypto'
import { fn, col, Op } from 'sequelize'
import { sequelize } from '../../../Config/database.js'
import NotificationOutbox from '../../../models/notificationOutbox.js'
import DriverOrderAlert from '../../../models/driverOrderAlert.js'
import DriverKitchen from '../../../models/driverKitchen.js'
import Driver from '../../../models/driver.js'
import Delivery from '../../../models/delivery.js'
import Order from '../../../models/order.js'
import { ACTIVE_DELIVERY_STATES, OPEN_ORDER_STATUSES } from '../../../constant/orderStatus.js'
import { UUID } from '../service/notificationValidation.js'
import { getCurrentFcmToken } from '../../auth/service/driverFcmToken.service.js'
import { deliverPushAttempt } from './deliverPushAttempt.js'

const ELIGIBILITY_MS = 30 * 60 * 1000
const ALERT_TTL_MS = 120 * 1000
const MAX_ACTIVE_DELIVERIES = 3

async function sendNewOrderAlert(alertId, send) {
  return deliverPushAttempt(DriverOrderAlert, alertId, async (alert, transaction) => {
    const now = new Date()
    if (alert.expiresAt <= now) return { outcome: 'EXPIRED' }
    const order = await Order.findByPk(alert.orderId, { transaction })
    const driver = await Driver.findByPk(alert.driverId, { transaction })
    if (!order || !driver || !OPEN_ORDER_STATUSES.includes(order.status) || !order.confirmedAt ||
        new Date(order.confirmedAt).getTime() + ELIGIBILITY_MS <= now.getTime() ||
        driver.status !== 'ACTIVE' || !driver.isOnline) return { outcome: 'SKIPPED' }
    const token = getCurrentFcmToken(driver)
    if (!token) return { outcome: 'SKIPPED' }
    const mapped = await DriverKitchen.count({ where: { driverId: driver.id, kitchenId: order.kitchenId, isActive: true }, transaction })
    const deliveryCount = await Delivery.count({ where: { orderId: order.id }, transaction })
    const activeCount = await Delivery.count({ where: { driverId: driver.id,
      status: { [Op.in]: ACTIVE_DELIVERY_STATES } }, transaction })
    if (!mapped || deliveryCount || activeCount >= MAX_ACTIVE_DELIVERIES) return { outcome: 'SKIPPED' }
    const ttlMs = Math.floor(Math.min(ALERT_TTL_MS, alert.expiresAt.getTime() - now.getTime(),
      new Date(order.confirmedAt).getTime() + ELIGIBILITY_MS - now.getTime()))
    if (ttlMs < 1) return { outcome: 'EXPIRED' }
    return {
      identity: { driverId: driver.id, token, sessionVersion: driver.sessionVersion },
      message: { token, title: 'New order available', body: 'A new order is available.',
        data: { type: 'NEW_ORDER', eventId: alert.eventId, orderId: order.id },
        channelId: 'new_orders', priority: 'high', ttlMs },
    }
  }, { send })
}

export async function processNewOrderEvent({ eventId }, { send } = {}) {
  if (typeof eventId !== 'string' || !UUID.test(eventId)) throw new TypeError('Invalid notification event ID')
  const event = await NotificationOutbox.findByPk(eventId)
  if (!event || event.eventType !== 'NEW_ORDER') throw new TypeError('NEW_ORDER outbox event required')
  const { orderId, kitchenId } = event.payload ?? {}
  if (typeof orderId !== 'string' || !UUID.test(orderId) || typeof kitchenId !== 'string' || !UUID.test(kitchenId)) {
    throw new TypeError('Invalid NEW_ORDER payload')
  }

  const result = await sequelize.transaction(async transaction => {
    // Lock the order so acceptance or cancellation cannot race alert creation.
    const order = await Order.findByPk(orderId, { transaction, lock: transaction.LOCK.UPDATE })
    if (!order || order.kitchenId !== kitchenId || !OPEN_ORDER_STATUSES.includes(order.status) || !order.confirmedAt) {
      return { skipped: 'ORDER_UNAVAILABLE' }
    }
    const now = new Date()
    const eligibleUntil = new Date(new Date(order.confirmedAt).getTime() + ELIGIBILITY_MS)
    if (now >= eligibleUntil || new Date(order.confirmedAt) > now) return { skipped: 'ORDER_EXPIRED' }
    if (await Delivery.count({ where: { orderId }, transaction })) return { skipped: 'ORDER_TAKEN' }

    const mappings = await DriverKitchen.findAll({
      where: { kitchenId, isActive: true }, attributes: ['driverId'], raw: true, transaction,
    })
    const mappedIds = [...new Set(mappings.map(row => row.driverId))]
    if (!mappedIds.length) return { eligible: 0, alertsCreated: 0, alertIds: [] }

    const drivers = await Driver.findAll({
      where: { id: { [Op.in]: mappedIds }, status: 'ACTIVE', isOnline: true, fcmToken: { [Op.ne]: null } },
      attributes: ['id', 'fcmToken', 'fcmSessionVersion', 'sessionVersion'], transaction,
    })
    const tokenOwners = drivers.filter(driver =>
      typeof driver.fcmToken === 'string' && driver.fcmToken.length > 0 &&
      driver.fcmSessionVersion === driver.sessionVersion)
    if (!tokenOwners.length) return { eligible: 0, alertsCreated: 0, alertIds: [] }

    const counts = await Delivery.findAll({
      where: { driverId: { [Op.in]: tokenOwners.map(driver => driver.id) }, status: { [Op.in]: ACTIVE_DELIVERY_STATES } },
      attributes: ['driverId', [fn('COUNT', col('id')), 'activeCount']],
      group: ['driverId'], raw: true, transaction,
    })
    const activeByDriver = new Map(counts.map(row => [row.driverId, Number(row.activeCount)]))
    const eligible = tokenOwners.filter(driver => (activeByDriver.get(driver.id) ?? 0) < MAX_ACTIVE_DELIVERIES)
    const expiresAt = new Date(Math.min(now.getTime() + ALERT_TTL_MS, eligibleUntil.getTime()))
    let alertsCreated = 0
    const alertIds = []
    for (const driver of eligible) {
      const [alert, created] = await DriverOrderAlert.findOrCreate({
        where: { orderId, driverId: driver.id },
        defaults: { eventId: randomUUID(), expiresAt,
          status: process.env.PUSH_ENABLED === 'true' ? 'PENDING' : 'SUPPRESSED' },
        transaction,
      })
      if (created) alertsCreated++
      alertIds.push(alert.id)
    }
    return { eligible: eligible.length, alertsCreated, alertIds }
  })
  const { alertIds = [], ...publicResult } = result
  if (process.env.PUSH_ENABLED === 'true' && !result.skipped) {
    if (!result.eligible) throw Object.assign(new Error('No eligible drivers yet'), { code: 'NO_ELIGIBLE_DRIVERS' })
    let firstError
    for (const alertId of alertIds) {
      try { await sendNewOrderAlert(alertId, send) }
      catch (error) { firstError ??= error }
    }
    if (firstError) throw firstError
  }
  console.info(JSON.stringify({ event: 'new_order_alert_processed', ...publicResult }))
  return publicResult
}
