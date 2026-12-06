'use strict'

module.exports = {
  async up(queryInterface) {
    const indexes = await queryInterface.showIndex('payments')
    const hasLookupIndex = indexes.some(index => !index.unique && index.fields?.length === 1 &&
      (index.fields[0].attribute || index.fields[0].name) === 'order_id')
    if (!hasLookupIndex) {
      await queryInterface.addIndex('payments', ['order_id'], { name: 'payments_order_id_idx' })
    }
  },

  async down() {
    // An existing non-unique index may have satisfied this migration.
  },
}
