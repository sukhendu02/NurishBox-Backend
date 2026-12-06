'use strict'
const { readFileSync } = require('node:fs')
const path = require('node:path')

// Snapshot of the schema that existed when Sequelize CLI migrations began.
// Existing installations are validated; empty installations receive the
// versioned SQL snapshot. Later schema changes must use new migrations.
const applicationTables = [
  'addresses',
  'cart_items',
  'carts',
  'cash_deposits',
  'coupon_redemptions',
  'coupons',
  'deliveries',
  'delivery_status_logs',
  'driver_documents',
  'driver_kitchens',
  'driver_otps',
  'driver_review',
  'drivers',
  'kitchen_inventory',
  'kitchen_users',
  'kitchens',
  'login_history',
  'order_items',
  'orders',
  'payments',
  'product_review',
  'products',
  'refunds',
  'sessions',
  'users',
]

const requiredColumns = {
  users: ['id', 'phone'],
  addresses: ['id', 'user_id'],
  orders: ['id', 'user_id', 'address_id', 'status', 'total_amt'],
  payments: ['id', 'order_id', 'method', 'status'],
  refunds: ['id', 'payment_id', 'status'],
}

module.exports = {
  async up(queryInterface) {
    const existingTables = new Set((await queryInterface.showAllTables()).map(table =>
      typeof table === 'string' ? table : table.tableName))
    const presentTables = applicationTables.filter(table => existingTables.has(table))

    if (presentTables.length === 0) {
      const source = readFileSync(path.join(__dirname, '202612040000-baseline-schema.sql'), 'utf8')
      const sql = source
        .replace(/^\\(?:un)?restrict[^\r\n]*\r?\n/gm, '')
        .replace(/set_config\('search_path', '', false\)/, "set_config('search_path', '', true)")
      if (/^\\/m.test(sql)) throw new Error('Baseline SQL contains an unsupported psql command')
      await queryInterface.sequelize.transaction(async transaction => {
        await queryInterface.sequelize.query(sql, { transaction, logging: false })
      })
      return
    }

    const missingTables = applicationTables.filter(table => !existingTables.has(table))
    if (missingTables.length) {
      throw new Error(`Existing schema baseline cannot run: missing tables: ${missingTables.join(', ')}`)
    }

    for (const [table, columns] of Object.entries(requiredColumns)) {
      const existingColumns = await queryInterface.describeTable(table)
      const missingColumns = columns.filter(column => !existingColumns[column])
      if (missingColumns.length) {
        throw new Error(`Existing schema baseline cannot run: ${table} is missing: ${missingColumns.join(', ')}`)
      }
    }
  },

  async down() {
    // The baseline did not create these tables, so rollback must not drop them.
  },
}
