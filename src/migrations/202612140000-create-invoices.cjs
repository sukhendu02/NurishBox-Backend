'use strict'

module.exports = {
  async up(queryInterface, Sequelize) {
    await queryInterface.sequelize.transaction(async transaction => {
      await queryInterface.createTable('invoices', {
        id: {
          type: Sequelize.UUID,
          allowNull: false,
          primaryKey: true,
          defaultValue: Sequelize.literal('gen_random_uuid()'),
        },
        order_id: {
          type: Sequelize.UUID,
          allowNull: false,
          references: { model: 'orders', key: 'id' },
          onUpdate: 'CASCADE',
          onDelete: 'RESTRICT',
        },
        invoice_number: { type: Sequelize.STRING(16), allowNull: true },
        is_sample: { type: Sequelize.BOOLEAN, allowNull: false, defaultValue: true },
        status: { type: Sequelize.STRING(20), allowNull: false, defaultValue: 'DRAFT' },
        currency: { type: Sequelize.STRING(3), allowNull: false, defaultValue: 'INR' },
        total_amount: { type: Sequelize.DECIMAL(10, 2), allowNull: false },
        snapshot: { type: Sequelize.JSONB, allowNull: false },
        pdf_storage_key: { type: Sequelize.STRING(500), allowNull: true },
        generated_at: { type: Sequelize.DATE, allowNull: true },
        created_at: { type: Sequelize.DATE, allowNull: false, defaultValue: Sequelize.literal('CURRENT_TIMESTAMP') },
        updated_at: { type: Sequelize.DATE, allowNull: false, defaultValue: Sequelize.literal('CURRENT_TIMESTAMP') },
      }, { transaction })

      await queryInterface.addIndex('invoices', ['order_id'], {
        name: 'invoices_order_id_unique', unique: true, transaction,
      })
      await queryInterface.addIndex('invoices', ['invoice_number'], {
        name: 'invoices_invoice_number_unique', unique: true, transaction,
      })
      await queryInterface.sequelize.query(`
        ALTER TABLE invoices ADD CONSTRAINT invoices_sample_only_check
        CHECK (is_sample = TRUE AND status IN ('DRAFT', 'GENERATED', 'FAILED')
          AND total_amount >= 0)
      `, { transaction })
    })
  },

  async down(queryInterface) {
    await queryInterface.dropTable('invoices')
  },
}
