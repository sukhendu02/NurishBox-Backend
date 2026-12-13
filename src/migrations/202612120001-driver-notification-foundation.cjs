'use strict'

module.exports = {
  async up(queryInterface, Sequelize) {
    const db = queryInterface.sequelize
    const id = { type: Sequelize.UUID, allowNull: false, primaryKey: true, defaultValue: Sequelize.literal('gen_random_uuid()') }
    const createdAt = { type: Sequelize.DATE, allowNull: false, defaultValue: Sequelize.literal('CURRENT_TIMESTAMP') }
    const attempts = { type: Sequelize.INTEGER, allowNull: false, defaultValue: 0 }
    const status = { type: Sequelize.STRING(20), allowNull: false, defaultValue: 'PENDING' }
    const driverId = { type: Sequelize.UUID, allowNull: false, references: { model: 'drivers', key: 'id' }, onUpdate: 'CASCADE', onDelete: 'CASCADE' }
    const orderId = { type: Sequelize.UUID, allowNull: false, references: { model: 'orders', key: 'id' }, onUpdate: 'CASCADE', onDelete: 'CASCADE' }

    await db.transaction(async transaction => {
      await queryInterface.createTable('notification_outbox', {
        id, event_type: { type: Sequelize.STRING(40), allowNull: false },
        payload: { type: Sequelize.JSONB, allowNull: false },
        dedupe_key: { type: Sequelize.STRING(200), allowNull: false },
        status, attempts,
        next_attempt_at: { type: Sequelize.DATE, allowNull: false, defaultValue: Sequelize.literal('CURRENT_TIMESTAMP') },
        lease_until: { type: Sequelize.DATE }, lease_owner: { type: Sequelize.STRING(100) },
        published_at: { type: Sequelize.DATE }, created_at: createdAt,
        last_error: { type: Sequelize.TEXT },
      }, { transaction })
      await queryInterface.addIndex('notification_outbox', ['dedupe_key'], { name: 'notification_outbox_dedupe_unique', unique: true, transaction })
      await queryInterface.addIndex('notification_outbox', ['status', 'next_attempt_at', 'id'], { name: 'notification_outbox_due_idx', transaction })
      await queryInterface.addIndex('notification_outbox', ['status', 'lease_until'], { name: 'notification_outbox_lease_idx', transaction })
      await queryInterface.addIndex('notification_outbox', ['created_at'], { name: 'notification_outbox_created_idx', transaction })

      await queryInterface.createTable('driver_notifications', {
        id, driver_id: driverId, event_id: { type: Sequelize.UUID, allowNull: false },
        type: { type: Sequelize.STRING(40), allowNull: false },
        title: { type: Sequelize.STRING(120), allowNull: false },
        body: { type: Sequelize.STRING(255), allowNull: false },
        data: { type: Sequelize.JSONB, allowNull: false },
        read_at: { type: Sequelize.DATE }, created_at: createdAt,
      }, { transaction })
      await queryInterface.addIndex('driver_notifications', ['driver_id', 'event_id'], { name: 'driver_notifications_driver_event_unique', unique: true, transaction })
      await db.query('CREATE INDEX driver_notifications_page_idx ON driver_notifications (driver_id, created_at DESC, id DESC)', { transaction })
      await db.query('CREATE INDEX driver_notifications_unread_idx ON driver_notifications (driver_id, created_at DESC, id DESC) WHERE read_at IS NULL', { transaction })
      await queryInterface.addIndex('driver_notifications', ['created_at'], { name: 'driver_notifications_retention_idx', transaction })

      await queryInterface.createTable('driver_order_alerts', {
        id, order_id: orderId, driver_id: driverId,
        event_id: { type: Sequelize.UUID, allowNull: false },
        status, attempts,
        next_attempt_at: { type: Sequelize.DATE, allowNull: false, defaultValue: Sequelize.literal('CURRENT_TIMESTAMP') },
        lease_until: { type: Sequelize.DATE }, lease_owner: { type: Sequelize.STRING(100) },
        sent_at: { type: Sequelize.DATE }, expires_at: { type: Sequelize.DATE, allowNull: false },
        last_error: { type: Sequelize.TEXT }, created_at: createdAt,
      }, { transaction })
      await queryInterface.addIndex('driver_order_alerts', ['order_id', 'driver_id'], { name: 'driver_order_alerts_order_driver_unique', unique: true, transaction })
      await queryInterface.addIndex('driver_order_alerts', ['status', 'next_attempt_at'], { name: 'driver_order_alerts_due_idx', transaction })
      await queryInterface.addIndex('driver_order_alerts', ['status', 'lease_until'], { name: 'driver_order_alerts_lease_idx', transaction })
      await queryInterface.addIndex('driver_order_alerts', ['expires_at'], { name: 'driver_order_alerts_expires_idx', transaction })

      await queryInterface.createTable('notification_push_attempts', {
        id, event_id: { type: Sequelize.UUID, allowNull: false }, driver_id: driverId,
        status, attempts,
        next_attempt_at: { type: Sequelize.DATE, allowNull: false, defaultValue: Sequelize.literal('CURRENT_TIMESTAMP') },
        lease_until: { type: Sequelize.DATE }, lease_owner: { type: Sequelize.STRING(100) },
        sent_at: { type: Sequelize.DATE }, inbox_created_at: { type: Sequelize.DATE },
        last_error: { type: Sequelize.TEXT }, created_at: createdAt,
      }, { transaction })
      await queryInterface.addIndex('notification_push_attempts', ['event_id', 'driver_id'], { name: 'notification_push_attempts_event_driver_unique', unique: true, transaction })
      await queryInterface.addIndex('notification_push_attempts', ['status', 'next_attempt_at'], { name: 'notification_push_attempts_due_idx', transaction })
      await queryInterface.addIndex('notification_push_attempts', ['status', 'lease_until'], { name: 'notification_push_attempts_lease_idx', transaction })
      await queryInterface.addIndex('notification_push_attempts', ['created_at'], { name: 'notification_push_attempts_retention_idx', transaction })

      await db.query(`ALTER TABLE notification_outbox ADD CONSTRAINT notification_outbox_status_check
        CHECK (status IN ('PENDING','PROCESSING','PUBLISHED','FAILED') AND attempts >= 0)`, { transaction })
      for (const table of ['driver_order_alerts', 'notification_push_attempts']) {
        await db.query(`ALTER TABLE ${table} ADD CONSTRAINT ${table}_status_check
          CHECK (status IN ('PENDING','PROCESSING','SENT','RETRYABLE','FAILED','SUPPRESSED','EXPIRED','SKIPPED') AND attempts >= 0)`, { transaction })
      }
    })
  },

  async down(queryInterface) {
    await queryInterface.sequelize.transaction(async transaction => {
      for (const table of ['notification_push_attempts', 'driver_order_alerts', 'driver_notifications', 'notification_outbox']) {
        await queryInterface.dropTable(table, { transaction })
      }
    })
  },
}
