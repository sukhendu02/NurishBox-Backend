import assert from 'node:assert/strict'
import { test } from 'node:test'
import { Op } from 'sequelize'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { default: Order } = await import('../../../src/models/order.js')
const { default: Product } = await import('../../../src/models/product.js')
const { default: KitchenInventory } = await import('../../../src/models/kitchenInventory.js')
const service = await import('../../../src/kitchenModule/kitchenReport/service/report.service.js')
const { default: router } = await import('../../../src/kitchenModule/kitchenReport/route/report.route.js')

test('report routes require kitchen authentication', () => {
  for (const path of ['/stats', '/hourly-trend', '/product-stats']) {
    const route = router.stack.find(layer => layer.route?.path === path)?.route
    assert.ok(route)
    assert.equal(route.stack.length, 2)
  }
})

test('hourly trend returns all 24 hours including empty buckets', async t => {
  t.mock.method(Order, 'findAll', async query => {
    assert.equal(query.where.kitchenId, 'kitchen-1')
    assert.equal(query.where.createdAt[Op.between].length, 2)
    return [{ createdAt: new Date('2026-12-01T10:15:00') }, { createdAt: new Date('2026-12-01T10:30:00') }]
  })
  const result = await service.getKitchenHourlyTrendService('kitchen-1', { date: '2026-12-01' })
  assert.equal(result.length, 24)
  assert.equal(result[10].value, 2)
  assert.equal(result[9].value, 0)
})

test('hourly trend maps midnight and noon labels and keeps all empty hours', async t => {
  t.mock.method(Order, 'findAll', async () => [
    { createdAt: new Date('2026-12-01T00:05:00') },
    { createdAt: new Date('2026-12-01T12:05:00') },
  ])
  const result = await service.getKitchenHourlyTrendService('kitchen-1', { date: '2026-12-01' })
  assert.deepEqual(result[0], { hour: '12 AM', value: 1 })
  assert.deepEqual(result[12], { hour: '12 PM', value: 1 })
  assert.equal(result.reduce((sum, hour) => sum + hour.value, 0), 2)
})

test('report services reject invalid dates before querying orders', async t => {
  const find = t.mock.method(Order, 'findAll', async () => { throw new Error('unexpected order query') })
  await assert.rejects(service.getKitchenHourlyTrendService('kitchen-1', { date: 'not-a-date' }), { statusCode: 400 })
  await assert.rejects(service.getKitchenDashboardStatsService('kitchen-1', { date: 'not-a-date' }), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 0)
})

test('dashboard stats count delivered revenue and exclude cancelled orders', async t => {
  t.mock.method(Order, 'findAll', async () => [
    { status: 'DELIVERED', totalAmt: '125.50' },
    { status: 'PREPARING', totalAmt: '90' },
    { status: 'PREPARED', totalAmt: '80' },
    { status: 'CANCELLED', totalAmt: '50' },
  ])
  assert.deepEqual(await service.getKitchenDashboardStatsService('kitchen-1'), {
    todaysOrders: 4, revenue: 125.5, preparing: 1, ready: 1,
    delivered: 1, cancelled: 1, acceptanceRate: 75,
  })
})

test('empty dashboard returns zero counts and no divide-by-zero error', async t => {
  t.mock.method(Order, 'findAll', async () => [])
  const result = await service.getKitchenDashboardStatsService('kitchen-1')
  assert.equal(result.todaysOrders, 0)
  assert.equal(result.revenue, 0)
  assert.equal(result.acceptanceRate, 100)
})

test('product stats scope inventory counts to the kitchen and threshold', async t => {
  t.mock.method(Product, 'count', async query => { assert.deepEqual(query.where, { discontinued: false }); return 20 })
  const count = t.mock.method(KitchenInventory, 'count', async query => {
    assert.equal(query.where.kitchenId, 'kitchen-1')
    if (query.where.quantity === 0) return 2
    if (query.where.quantity) { assert.equal(query.where.quantity[Op.lte], 3); return 4 }
    return 10
  })
  assert.deepEqual(await service.getKitchenProductStatsService('kitchen-1', { lowStockThreshold: 3 }), {
    totalProducts: 20, totalImported: 10, lowStock: 4, noStock: 2, lowStockThreshold: 3,
  })
  assert.equal(count.mock.callCount(), 3)
})
