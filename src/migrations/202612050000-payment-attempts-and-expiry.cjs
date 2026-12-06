'use strict'

module.exports = {
  async up(queryInterface, Sequelize) {
    const orders = await queryInterface.describeTable('orders')
    if (!orders.payment_expires_at) {
      await queryInterface.addColumn('orders', 'payment_expires_at', {
        type: Sequelize.DATE,
        allowNull: true,
      })
    }

    // Preserve an existing deadline and leave COD and already placed orders alone.
    await queryInterface.sequelize.query(`
      UPDATE orders AS o
      SET payment_expires_at = o.created_at + INTERVAL '5 minutes'
      WHERE o.status = 'PENDING'
        AND o.payment_expires_at IS NULL
        AND EXISTS (
          SELECT 1 FROM payments AS p
          WHERE p.order_id = o.id AND p.method = 'RAZORPAY'
        )
    `)

    // An old one-payment schema may own a unique constraint or an ordinary unique index.
    const [constraints] = await queryInterface.sequelize.query(`
      SELECT c.conname AS name
      FROM pg_constraint AS c
      JOIN pg_class AS t ON t.oid = c.conrelid
      JOIN pg_namespace AS n ON n.oid = t.relnamespace
      WHERE t.relname = 'payments' AND n.nspname = current_schema()
        AND c.contype = 'u' AND pg_get_constraintdef(c.oid) = 'UNIQUE (order_id)'
    `)
    for (const constraint of constraints) {
      await queryInterface.removeConstraint('payments', constraint.name)
    }
    const indexes = await queryInterface.showIndex('payments')
    for (const index of indexes) {
      if (index.unique && index.fields?.length === 1 &&
          (index.fields[0].attribute || index.fields[0].name) === 'order_id') {
        await queryInterface.removeIndex('payments', index.name)
      }
    }
  },

  async down() {
    // Historical deadlines and a multi-attempt payment history cannot be safely undone.
    // Roll forward with a corrective migration if this change needs adjustment.
  },
}
