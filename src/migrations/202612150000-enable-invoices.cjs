'use strict'

module.exports = {
  async up(queryInterface) {
    await queryInterface.sequelize.transaction(async transaction => {
      // Preserve old test rows without exposing them through the live invoice model.
      await queryInterface.sequelize.query(`
        CREATE TABLE IF NOT EXISTS invoice_test_archive AS
        SELECT * FROM invoices WHERE FALSE
      `, { transaction })
      await queryInterface.sequelize.query(`
        INSERT INTO invoice_test_archive SELECT * FROM invoices WHERE is_sample = TRUE
      `, { transaction })
      await queryInterface.sequelize.query(
        'DELETE FROM invoices WHERE is_sample = TRUE', { transaction },
      )
      await queryInterface.sequelize.query(
        'ALTER TABLE invoices DROP CONSTRAINT invoices_sample_only_check', { transaction },
      )
      await queryInterface.removeColumn('invoices', 'is_sample', { transaction })
      await queryInterface.sequelize.query(`
        ALTER TABLE invoices ADD CONSTRAINT invoices_amount_status_check
        CHECK (status IN ('DRAFT', 'GENERATED', 'FAILED') AND total_amount >= 0)
      `, { transaction })
    })
  },

  async down(queryInterface, Sequelize) {
    await queryInterface.sequelize.transaction(async transaction => {
      await queryInterface.sequelize.query(
        'ALTER TABLE invoices DROP CONSTRAINT invoices_amount_status_check', { transaction },
      )
      await queryInterface.addColumn('invoices', 'is_sample', {
        type: Sequelize.BOOLEAN, allowNull: false, defaultValue: true,
      }, { transaction })
      await queryInterface.sequelize.query(`
        ALTER TABLE invoices ADD CONSTRAINT invoices_sample_only_check
        CHECK (is_sample = TRUE AND status IN ('DRAFT', 'GENERATED', 'FAILED')
          AND total_amount >= 0)
      `, { transaction })
    })
  },
}
