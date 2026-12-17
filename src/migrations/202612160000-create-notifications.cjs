'use strict'

module.exports = {
  async up(queryInterface, Sequelize) {
    await queryInterface.sequelize.transaction(async transaction => {
      await queryInterface.createTable('notifications', {
        id: {
          type: Sequelize.UUID,
          allowNull: false,
          primaryKey: true,
          defaultValue: Sequelize.literal('gen_random_uuid()'),
        },
        // No foreign key: the outbox and inbox may have different retention periods.
        event_id: { type: Sequelize.UUID, allowNull: false },
        event_type: { type: Sequelize.STRING(40), allowNull: false },
        audience: { type: Sequelize.STRING(20), allowNull: false },
        // Polymorphic ID: USER, KITCHEN, and ADMIN refer to different tables.
        recipient_id: { type: Sequelize.UUID, allowNull: false },
        title: { type: Sequelize.STRING(120), allowNull: false },
        body: { type: Sequelize.STRING(255), allowNull: false },
        data: { type: Sequelize.JSONB, allowNull: false, defaultValue: Sequelize.literal("'{}'::jsonb") },
        read_at: { type: Sequelize.DATE, allowNull: true },
        cleared_at: { type: Sequelize.DATE, allowNull: true },
        created_at: {
          type: Sequelize.DATE,
          allowNull: false,
          defaultValue: Sequelize.literal('CURRENT_TIMESTAMP'),
        },
      }, { transaction })

      await queryInterface.addIndex('notifications', ['event_id', 'audience', 'recipient_id'], {
        name: 'notifications_event_audience_recipient_unique', unique: true, transaction,
      })
      await queryInterface.sequelize.query(`
        CREATE INDEX notifications_page_idx
        ON notifications (audience, recipient_id, created_at DESC, id DESC)
        WHERE cleared_at IS NULL
      `, { transaction })
      await queryInterface.sequelize.query(`
        CREATE INDEX notifications_unread_idx
        ON notifications (audience, recipient_id)
        WHERE read_at IS NULL AND cleared_at IS NULL
      `, { transaction })
      await queryInterface.addIndex('notifications', ['created_at'], {
        name: 'notifications_retention_idx', transaction,
      })
      await queryInterface.sequelize.query(`
        ALTER TABLE notifications ADD CONSTRAINT notifications_content_check
        CHECK (audience IN ('USER', 'KITCHEN', 'ADMIN')
          AND length(btrim(title)) > 0 AND length(btrim(body)) > 0
          AND jsonb_typeof(data) = 'object')
      `, { transaction })
    })
  },

  async down(queryInterface) {
    await queryInterface.dropTable('notifications')
  },
}
