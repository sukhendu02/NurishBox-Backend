import 'dotenv/config'
import assert from 'node:assert/strict'
import { randomUUID } from 'node:crypto'
import { test } from 'node:test'
import { sequelize } from '../../../src/Config/database.js'
import { User } from '../../../src/modules/auth/Models/user.js'
import Kitchen from '../../../src/models/kitchen.js'
import Address from '../../../src/models/address.js'
import Order from '../../../src/models/order.js'
import Driver from '../../../src/models/driver.js'
import DriverKitchen from '../../../src/models/driverKitchen.js'
import DriverOrderAlert from '../../../src/models/driverOrderAlert.js'
import DriverNotification from '../../../src/models/driverNotification.js'
import NotificationOutbox from '../../../src/models/notificationOutbox.js'
import { updateKitchenOrderStatusService } from '../../../src/kitchenModule/kitchenOrders/service/order.service.js'
import { processNewOrderEvent } from '../../../src/driverModule/notification/worker/processNewOrderEvent.js'

test('kitchen confirmation commits one new-order event and creates only transient eligible alerts', async () => {
  const priorPush = process.env.PUSH_ENABLED
  process.env.PUSH_ENABLED = 'false'
  const suffix = randomUUID()
  const phoneDigits = Math.floor(Math.random() * 1_000_000_000).toString().padStart(9, '0')
  let user, kitchen, address, order, pushedOrder, driver
  try {
    await sequelize.authenticate()
    user = await User.create({ phone: `8${phoneDigits}`, name: 'New order test' })
    kitchen = await Kitchen.create({ name: 'New order test kitchen', line1: 'Test street', city: 'Delhi',
      state: 'Delhi', pincode: '110001', latitude: 28.6, longitude: 77.2,
      openTime: '08:00:00', closeTime: '22:00:00' })
    address = await Address.create({ userId: user.id, kitchenId: kitchen.id,
      line1: 'Test street', city: 'Delhi', state: 'Delhi', pincode: '110001' })
    driver = await Driver.create({ name: 'New order test driver', mobile: `9${phoneDigits}`,
      status: 'ACTIVE', isOnline: true, sessionVersion: 1,
      fcmToken: `test-fcm-${suffix}`, fcmSessionVersion: 1 })
    await DriverKitchen.create({ driverId: driver.id, kitchenId: kitchen.id, isActive: true })
    order = await Order.create({ userId: user.id, addressId: address.id, kitchenId: kitchen.id,
      orderNumber: `NEW-ORDER-TEST-${suffix}`, status: 'PLACED', subtotal: '100.00', totalAmt: '100.00', placedAt: new Date() })

    // Force the outbox insert to fail after the status UPDATE; the transaction must roll back.
    await NotificationOutbox.create({ eventType: 'NEW_ORDER', payload: { orderId: order.id, kitchenId: kitchen.id },
      dedupeKey: `new-order:${order.id}` })
    await assert.rejects(updateKitchenOrderStatusService(kitchen.id, order.id, 'CONFIRMED'),
      { name: 'SequelizeUniqueConstraintError' })
    assert.equal((await Order.findByPk(order.id)).status, 'PLACED')
    await NotificationOutbox.destroy({ where: { dedupeKey: `new-order:${order.id}` } })

    await updateKitchenOrderStatusService(kitchen.id, order.id, 'CONFIRMED')
    const event = await NotificationOutbox.findOne({ where: { dedupeKey: `new-order:${order.id}` } })
    assert.ok(event)
    assert.equal((await Order.findByPk(order.id)).status, 'CONFIRMED')
    await assert.rejects(updateKitchenOrderStatusService(kitchen.id, order.id, 'CONFIRMED'), { statusCode: 400 })
    assert.equal(await NotificationOutbox.count({ where: { dedupeKey: `new-order:${order.id}` } }), 1)

    const first = await processNewOrderEvent({ eventId: event.id })
    const replay = await processNewOrderEvent({ eventId: event.id })
    assert.equal(first.alertsCreated, 1)
    assert.equal(replay.alertsCreated, 0)
    const alert = await DriverOrderAlert.findOne({ where: { orderId: order.id, driverId: driver.id } })
    assert.equal(alert.status, 'SUPPRESSED')
    assert.ok(alert.expiresAt > new Date())
    assert.equal(await DriverNotification.count({ where: { driverId: driver.id } }), 0)

    process.env.PUSH_ENABLED = 'true'
    pushedOrder = await Order.create({ userId: user.id, addressId: address.id, kitchenId: kitchen.id,
      orderNumber: `NEW-ORDER-PUSH-TEST-${suffix}`, status: 'PLACED', subtotal: '100.00', totalAmt: '100.00', placedAt: new Date() })
    await updateKitchenOrderStatusService(kitchen.id, pushedOrder.id, 'CONFIRMED')
    const pushedEvent = await NotificationOutbox.findOne({ where: { dedupeKey: `new-order:${pushedOrder.id}` } })
    let sends = 0
    await processNewOrderEvent({ eventId: pushedEvent.id }, { send: async message => {
      sends++
      assert.equal(message.token, `test-fcm-${suffix}`)
      assert.equal(message.channelId, 'new_orders')
      assert.equal(message.priority, 'high')
      assert.equal(message.data.type, 'NEW_ORDER')
      assert.equal(message.data.orderId, pushedOrder.id)
      assert.ok(message.ttlMs > 0 && message.ttlMs <= 120_000)
      return 'mock-fcm-message-id'
    } })
    await processNewOrderEvent({ eventId: pushedEvent.id }, { send: async () => assert.fail('sent alert must not replay') })
    assert.equal(sends, 1)
    assert.equal((await DriverOrderAlert.findOne({ where: { orderId: pushedOrder.id, driverId: driver.id } })).status, 'SENT')
    assert.equal(await DriverNotification.count({ where: { driverId: driver.id } }), 0)
  } finally {
    if (pushedOrder) {
      await DriverOrderAlert.destroy({ where: { orderId: pushedOrder.id } })
      await NotificationOutbox.destroy({ where: { dedupeKey: `new-order:${pushedOrder.id}` } })
      await Order.destroy({ where: { id: pushedOrder.id } })
    }
    if (order) {
      await DriverOrderAlert.destroy({ where: { orderId: order.id } })
      await NotificationOutbox.destroy({ where: { dedupeKey: `new-order:${order.id}` } })
      await Order.destroy({ where: { id: order.id } })
    }
    if (driver && kitchen) await DriverKitchen.destroy({ where: { driverId: driver.id, kitchenId: kitchen.id } })
    if (driver) await Driver.destroy({ where: { id: driver.id } })
    if (address) await Address.destroy({ where: { id: address.id } })
    if (kitchen) await Kitchen.destroy({ where: { id: kitchen.id } })
    if (user) await User.destroy({ where: { id: user.id } })
    await sequelize.close()
    if (priorPush === undefined) delete process.env.PUSH_ENABLED
    else process.env.PUSH_ENABLED = priorPush
  }
})
