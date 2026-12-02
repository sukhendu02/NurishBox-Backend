import assert from 'node:assert/strict'
import { test } from 'node:test'

const { sequelize } = await import('../../../src/Config/database.js')
const { default: Driver } = await import('../../../src/models/driver.js')
const { default: DriverOtp } = await import('../../../src/models/driverOtp.js')
const { default: DriverKitchen } = await import('../../../src/models/driverKitchen.js')
const { default: DriverDocument } = await import('../../../src/models/driverDocument.js')
const { default: Delivery } = await import('../../../src/models/delivery.js')
const { default: DeliveryStatusLog } = await import('../../../src/models/deliveryStatusLog.js')

test('live database has the tables and columns used by driver auth and orders', async () => {
  try {
    await sequelize.authenticate()
    const query = sequelize.getQueryInterface()
    const tables = await query.showAllTables()
    for (const model of [Driver, DriverOtp, DriverKitchen, DriverDocument, Delivery, DeliveryStatusLog]) {
      assert.ok(tables.includes(model.getTableName()), `${model.getTableName()} table missing`)
    }
    const drivers = await query.describeTable(Driver.getTableName())
    for (const column of ['id', 'mobile', 'status', 'is_online', 'session_version', 'current_device_id']) {
      assert.ok(drivers[column], `drivers.${column} missing`)
    }
    const deliveries = await query.describeTable(Delivery.getTableName())
    for (const column of ['id', 'driver_id', 'order_id', 'status', 'payment_mode', 'cod_amount', 'cod_collected_amount']) {
      assert.ok(deliveries[column], `deliveries.${column} missing`)
    }
  } finally {
    await sequelize.close()
  }
})
