import assert from 'node:assert/strict'
import { test } from 'node:test'

const { sequelize } = await import('../../../src/Config/database.js')
const { default: Kitchen } = await import('../../../src/models/kitchen.js')
const { default: KitchenUser } = await import('../../../src/models/kitchenUser.js')
const { default: KitchenInventory } = await import('../../../src/models/kitchenInventory.js')
const { default: Session } = await import('../../../src/models/session.js')
const { default: LoginHistory } = await import('../../../src/models/loginHistory.js')
const { default: Order } = await import('../../../src/models/order.js')

test('live database has the kitchen tables and core columns', async () => {
  try {
    await sequelize.authenticate()
    const query = sequelize.getQueryInterface()
    const tables = await query.showAllTables()
    for (const model of [Kitchen, KitchenUser, KitchenInventory, Session, LoginHistory, Order]) {
      assert.ok(tables.includes(model.getTableName()), `${model.getTableName()} table missing`)
    }
    const kitchens = await query.describeTable(Kitchen.getTableName())
    for (const column of ['id', 'kitchen_code', 'is_active', 'accepting_orders', 'radius_km']) {
      assert.ok(kitchens[column], `kitchens.${column} missing`)
    }
    const inventory = await query.describeTable(KitchenInventory.getTableName())
    for (const column of ['kitchen_id', 'product_id', 'quantity', 'is_available']) {
      assert.ok(inventory[column], `kitchen inventory.${column} missing`)
    }
  } finally {
    await sequelize.close()
  }
})
