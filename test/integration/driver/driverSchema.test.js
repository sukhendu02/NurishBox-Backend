import assert from 'node:assert/strict'
import { test } from 'node:test'
import { randomUUID } from 'node:crypto'

const { sequelize } = await import('../../../src/Config/database.js')
const { default: Driver } = await import('../../../src/models/driver.js')
const { default: DriverOtp } = await import('../../../src/models/driverOtp.js')
const { default: DriverKitchen } = await import('../../../src/models/driverKitchen.js')
const { default: DriverDocument } = await import('../../../src/models/driverDocument.js')
const { default: Delivery } = await import('../../../src/models/delivery.js')
const { default: DeliveryStatusLog } = await import('../../../src/models/deliveryStatusLog.js')
const { default: NotificationOutbox } = await import('../../../src/models/notificationOutbox.js')
const { default: DriverNotification } = await import('../../../src/models/driverNotification.js')
const { default: DriverOrderAlert } = await import('../../../src/models/driverOrderAlert.js')
const { default: NotificationPushAttempt } = await import('../../../src/models/notificationPushAttempt.js')

test('live database has the tables and columns used by driver auth and orders', async () => {
  try {
    await sequelize.authenticate()
    const query = sequelize.getQueryInterface()
    const tables = await query.showAllTables()
    for (const model of [Driver, DriverOtp, DriverKitchen, DriverDocument, Delivery, DeliveryStatusLog,
      NotificationOutbox, DriverNotification, DriverOrderAlert, NotificationPushAttempt]) {
      assert.ok(tables.includes(model.getTableName()), `${model.getTableName()} table missing`)
    }
    const drivers = await query.describeTable(Driver.getTableName())
    for (const column of ['id', 'mobile', 'status', 'is_online', 'session_version', 'current_device_id',
      'fcm_token', 'fcm_session_version', 'fcm_token_updated_at']) {
      assert.ok(drivers[column], `drivers.${column} missing`)
    }
    const indexes = await query.showIndex('drivers')
    assert.ok(indexes.some(index => index.name === 'drivers_fcm_token_unique' && index.unique))
    const deliveries = await query.describeTable(Delivery.getTableName())
    for (const column of ['id', 'driver_id', 'order_id', 'status', 'payment_mode', 'cod_amount', 'cod_collected_amount']) {
      assert.ok(deliveries[column], `deliveries.${column} missing`)
    }
    for (const [table, fields, uniqueIndex] of [
      ['notification_outbox', ['event_type', 'payload', 'dedupe_key', 'status', 'next_attempt_at', 'lease_until'], 'notification_outbox_dedupe_unique'],
      ['driver_notifications', ['driver_id', 'event_id', 'data', 'read_at', 'created_at'], 'driver_notifications_driver_event_unique'],
      ['driver_order_alerts', ['order_id', 'driver_id', 'event_id', 'status', 'expires_at'], 'driver_order_alerts_order_driver_unique'],
      ['notification_push_attempts', ['event_id', 'driver_id', 'status', 'inbox_created_at'], 'notification_push_attempts_event_driver_unique'],
    ]) {
      const columns = await query.describeTable(table)
      for (const field of fields) assert.ok(columns[field], `${table}.${field} missing`)
      const tableIndexes = await query.showIndex(table)
      assert.ok(tableIndexes.some(index => index.name === uniqueIndex && index.unique), `${uniqueIndex} missing`)
    }

    const dedupeKey = `schema-test-${randomUUID()}`
    await assert.rejects(sequelize.transaction(async transaction => {
      const event = { eventType: 'SCHEMA_TEST', payload: {}, dedupeKey }
      await NotificationOutbox.create(event, { transaction })
      await NotificationOutbox.create(event, { transaction })
    }), { name: 'SequelizeUniqueConstraintError' })
    assert.equal(await NotificationOutbox.count({ where: { dedupeKey } }), 0)
  } finally {
    await sequelize.close()
  }
})
