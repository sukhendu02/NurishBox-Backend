import assert from 'node:assert/strict'
import { randomUUID } from 'node:crypto'
import { spawnSync } from 'node:child_process'
import { test } from 'node:test'
import path from 'node:path'
import dotenv from 'dotenv'
import { Sequelize } from 'sequelize'

test('CLI migrations create the application schema on an empty database and can be rerun', { timeout: 120_000 }, async () => {
  dotenv.config()
  const source = new URL(process.env.DATABASE_URL)
  if (!['localhost', '127.0.0.1'].includes(source.hostname)) {
    throw new Error('Baseline integration test requires a local PostgreSQL server')
  }
  const database = `codex_baseline_${randomUUID().replaceAll('-', '')}`
  const admin = new Sequelize(source.toString(), { logging: false })
  const isolated = new URL(source)
  isolated.pathname = `/${database}`
  let target
  try {
    await admin.query(`CREATE DATABASE "${database}"`)
    const cli = path.resolve('node_modules/sequelize-cli/lib/sequelize')
    const runMigrations = () => spawnSync(process.execPath, [cli, 'db:migrate', '--env', 'test'], {
      cwd: process.cwd(),
      env: { ...process.env, DATABASE_URL: isolated.toString(), NODE_ENV: 'test' },
      encoding: 'utf8', timeout: 90_000,
    })
    const firstRun = runMigrations()
    assert.equal(firstRun.status, 0, `${firstRun.stdout}\n${firstRun.stderr}`)

    target = new Sequelize(isolated.toString(), { logging: false })
    const query = target.getQueryInterface()
    const tables = new Set(await query.showAllTables())
    for (const table of ['users', 'addresses', 'orders', 'order_items', 'payments', 'refunds', 'kitchens', 'drivers']) {
      assert.ok(tables.has(table), `${table} was not created`)
    }
    const columns = await query.describeTable('orders')
    assert.ok(columns.payment_expires_at)
    assert.ok(columns.payment_retry_lease_until)
    const indexes = await query.showIndex('payments')
    assert.ok(!indexes.some(index => index.unique && index.fields.length === 1 &&
      (index.fields[0].attribute || index.fields[0].name) === 'order_id'))
    assert.ok(indexes.some(index => !index.unique && index.fields.length === 1 &&
      (index.fields[0].attribute || index.fields[0].name) === 'order_id'))
    const meta = query.queryGenerator.quoteIdentifier('SequelizeMeta')
    const applied = await target.query(`SELECT name FROM ${meta} ORDER BY name`, { type: Sequelize.QueryTypes.SELECT })
    assert.deepEqual(applied.map(row => row.name), [
      '202612040000-baseline-existing-schema.cjs',
      '202612050000-payment-attempts-and-expiry.cjs',
      '202612050001-payment-retry-lease.cjs',
      '202612050002-payment-order-id-index.cjs',
    ])

    const { default: baseline } = await import('../../../src/migrations/202612040000-baseline-existing-schema.cjs')
    await baseline.up(query)
    const secondRun = runMigrations()
    assert.equal(secondRun.status, 0, `${secondRun.stdout}\n${secondRun.stderr}`)
    const appliedAgain = await target.query(`SELECT name FROM ${meta}`, { type: Sequelize.QueryTypes.SELECT })
    assert.equal(appliedAgain.length, 4)
  } finally {
    if (target) await target.close()
    await admin.query(`DROP DATABASE IF EXISTS "${database}" WITH (FORCE)`)
    await admin.close()
  }
})
