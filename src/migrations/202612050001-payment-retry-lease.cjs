'use strict'

module.exports = {
  async up(queryInterface, Sequelize) {
    const orders = await queryInterface.describeTable('orders')
    if (!orders.payment_retry_lease_until) {
      await queryInterface.addColumn('orders', 'payment_retry_lease_until', {
        type: Sequelize.DATE,
        allowNull: true,
      })
    }
  },
  async down() {
    // Existing databases may have had this column before migrations began.
  },
}
