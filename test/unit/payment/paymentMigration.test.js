import assert from 'node:assert/strict'
import { test } from 'node:test'

const { default: migration } = await import('../../../src/migrations/202612050000-payment-attempts-and-expiry.cjs')
const { default: baseline } = await import('../../../src/migrations/202612040000-baseline-existing-schema.cjs')
const { default: leaseMigration } = await import('../../../src/migrations/202612050001-payment-retry-lease.cjs')
const { default: indexMigration } = await import('../../../src/migrations/202612050002-payment-order-id-index.cjs')

test('existing schema baseline refuses a database without the application tables', async () => {
  await assert.rejects(
    baseline.up({ showAllTables: async () => ['orders', 'payments'] }),
    /missing tables:.*users/,
  )
})

test('lease migration accepts a column created earlier by development sync', async () => {
  let added = false
  await leaseMigration.up({
    describeTable: async () => ({ payment_retry_lease_until: { type: 'TIMESTAMP' } }),
    addColumn: async () => { added = true },
  }, { DATE: 'date' })
  assert.equal(added, false)
})

test('payment order lookup receives a regular index after uniqueness is removed', async () => {
  const added = []
  await indexMigration.up({
    showIndex: async () => [],
    addIndex: async (...args) => added.push(args),
  })
  assert.deepEqual(added, [['payments', ['order_id'], { name: 'payments_order_id_idx' }]])
})

test('payment migration backfills legacy online deadlines and removes one-payment uniqueness', async () => {
  const calls = []
  const queryInterface = {
    describeTable: async () => ({}),
    addColumn: async (...args) => calls.push(['addColumn', ...args]),
    removeConstraint: async (...args) => calls.push(['removeConstraint', ...args]),
    showIndex: async () => [
      { name: 'payments_order_id_unique', unique: true, fields: [{ attribute: 'order_id' }] },
      { name: 'payments_order_id_regular', unique: false, fields: [{ attribute: 'order_id' }] },
    ],
    removeIndex: async (...args) => calls.push(['removeIndex', ...args]),
    sequelize: {
      query: async sql => {
        calls.push(['query', sql])
        return sql.includes('FROM pg_constraint') ? [[{ name: 'payments_order_id_key' }]] : [[], null]
      },
    },
  }
  await migration.up(queryInterface, { DATE: 'date' })
  assert.equal(calls[0][0], 'addColumn')
  assert.equal(calls[0][2], 'payment_expires_at')
  assert.match(calls[1][1], /created_at \+ INTERVAL '5 minutes'/)
  assert.match(calls[1][1], /o\.status = 'PENDING'/)
  assert.match(calls[1][1], /p\.method = 'RAZORPAY'/)
  assert.ok(calls.some(call => call[0] === 'removeConstraint' && call[2] === 'payments_order_id_key'))
  assert.ok(calls.some(call => call[0] === 'removeIndex' && call[2] === 'payments_order_id_unique'))
  assert.ok(!calls.some(call => call[0] === 'removeIndex' && call[2] === 'payments_order_id_regular'))
})
