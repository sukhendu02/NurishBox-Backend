'use strict'

module.exports = {
  async up(queryInterface, Sequelize) {
    await queryInterface.sequelize.transaction(async transaction => {
      // Backfill through the order so this works for existing invoice rows.
      await queryInterface.addColumn('invoices', 'user_id', {
        type: Sequelize.UUID,
        allowNull: true,
      }, { transaction })

      await queryInterface.sequelize.query(`
        UPDATE invoices AS i
        SET user_id = o.user_id
        FROM orders AS o
        WHERE i.order_id = o.id
      `, { transaction })

      await queryInterface.changeColumn('invoices', 'user_id', {
        type: Sequelize.UUID,
        allowNull: false,
        references: { model: 'users', key: 'id' },
        onUpdate: 'CASCADE',
        onDelete: 'RESTRICT',
      }, { transaction })

      await queryInterface.addIndex('invoices', ['user_id'], {
        name: 'invoices_user_id_idx', transaction,
      })
    })
  },

  async down(queryInterface) {
    await queryInterface.sequelize.transaction(async transaction => {
      await queryInterface.removeIndex('invoices', 'invoices_user_id_idx', { transaction })
      await queryInterface.removeColumn('invoices', 'user_id', { transaction })
    })
  },
}
