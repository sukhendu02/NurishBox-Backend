import assert from 'node:assert/strict'
import { test } from 'node:test'
import { Op } from 'sequelize'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { default: Product } = await import('../../../src/models/product.js')
const { default: KitchenInventory } = await import('../../../src/models/kitchenInventory.js')
const service = await import('../../../src/kitchenModule/kitchenCatalog/service/catalog.service.js')
const controller = await import('../../../src/kitchenModule/kitchenCatalog/controller/catalog.controller.js')
const { default: router } = await import('../../../src/kitchenModule/kitchenCatalog/route/catalog.route.js')

const res = () => ({ statusCode: 200, body: null, status(code) { this.statusCode = code; return this }, json(body) { this.body = body; return this } })

test('catalog routes require kitchen authentication', () => {
  for (const [method, path] of [['get', '/'], ['post', '/import'], ['get', '/imported'], ['patch', '/:id/availability'], ['patch', '/:id/quantity']]) {
    const route = router.stack.find(layer => layer.route?.path === path && layer.route.methods[method])?.route
    assert.ok(route)
    assert.equal(route.stack.length, 2)
  }
})

test('catalog excludes imported products and applies category, search, and pagination', async t => {
  t.mock.method(KitchenInventory, 'findAll', async query => {
    assert.deepEqual(query.where, { kitchenId: 'kitchen-1' })
    return [{ productId: 'product-1' }]
  })
  t.mock.method(Product, 'findAndCountAll', async query => {
    assert.deepEqual(query.where.id[Op.notIn], ['product-1'])
    assert.equal(query.where.category, 'LUNCH')
    assert.equal(query.where.name[Op.iLike], '%bowl%')
    assert.equal(query.limit, 5)
    assert.equal(query.offset, 5)
    return { rows: [{ id: 'product-2' }], count: 6 }
  })
  const result = await service.getKitchenCatalogService('kitchen-1', { category: 'LUNCH', search: 'bowl', page: 2, limit: 5 })
  assert.deepEqual(result.products, [{ id: 'product-2' }])
  assert.equal(result.pagination.totalPages, 2)
})

test('import rejects an empty product list before querying', async t => {
  const find = t.mock.method(Product, 'findAll', async () => { throw new Error('unexpected product query') })
  for (const ids of [null, [], 'product-1']) {
    await assert.rejects(service.importProductsToKitchenService('kitchen-1', ids), { statusCode: 400 })
  }
  assert.equal(find.mock.callCount(), 0)
})

test('import skips existing and invalid products and creates only new inventory', async t => {
  t.mock.method(Product, 'findAll', async query => {
    assert.deepEqual(query.where.id[Op.in], ['product-1', 'product-2', 'missing'])
    return [{ id: 'product-1' }, { id: 'product-2' }]
  })
  t.mock.method(KitchenInventory, 'findAll', async () => [{ productId: 'product-1' }])
  const create = t.mock.method(KitchenInventory, 'bulkCreate', async rows => {
    assert.deepEqual(rows, [{ kitchenId: 'kitchen-1', productId: 'product-2', quantity: 0, isAvailable: false }])
    return rows
  })
  const result = await service.importProductsToKitchenService('kitchen-1', ['product-1', 'product-2', 'missing'])
  assert.deepEqual(result, { imported: 1, skippedAlreadyImported: 1, skippedInvalid: 1, invalidIds: ['missing'] })
  assert.equal(create.mock.callCount(), 1)
})

test('inventory list scopes stock and maps display status', async t => {
  t.mock.method(KitchenInventory, 'findAndCountAll', async query => {
    assert.equal(query.where.kitchenId, 'kitchen-1')
    assert.equal(query.where.quantity[Op.gt], 0)
    assert.equal(query.where.isAvailable, true)
    return { count: 1, rows: [{ id: 'inventory-1', productId: 'product-1', quantity: 4, isAvailable: true, product: { name: 'Bowl', category: 'LUNCH', imageUrl: null } }] }
  })
  const result = await service.getKitchenInventoryListService('kitchen-1', { status: 'in_stock' })
  assert.equal(result.items[0].status, 'In Stock')
  assert.equal(result.items[0].inventoryId, 'inventory-1')
})

test('inventory status filters build distinct stock conditions', async t => {
  const queries = []
  t.mock.method(KitchenInventory, 'findAndCountAll', async query => { queries.push(query); return { rows: [], count: 0 } })
  for (const status of ['out_of_stock', 'no_stock', 'low_stock']) {
    await service.getKitchenInventoryListService('kitchen-1', { status })
  }
  assert.equal(queries[0].where[Op.or][0].quantity[Op.lte], 0)
  assert.deepEqual(queries[0].where[Op.or][1], { isAvailable: false })
  assert.deepEqual(queries[1].where[Op.or], [{ isAvailable: false }])
  assert.equal(queries[2].where[Op.and][0].quantity[Op.gt], 0)
  assert.equal(queries[2].where[Op.and][1].quantity[Op.lt], 5)
})

test('inventory filters and sorting apply to joined product data', async t => {
  const queries = []
  t.mock.method(KitchenInventory, 'findAndCountAll', async query => { queries.push(query); return { rows: [], count: 0 } })
  await service.getKitchenInventoryListService('kitchen-1', { category: 'LUNCH', search: 'bowl', sort: 'quantity_desc', page: 2, limit: 5 })
  assert.equal(queries[0].include[0].where.category, 'LUNCH')
  assert.equal(queries[0].include[0].where.name[Op.iLike], '%bowl%')
  assert.deepEqual(queries[0].order, [['quantity', 'DESC']])
  assert.equal(queries[0].offset, 5)
  await service.getKitchenInventoryListService('kitchen-1', { sort: 'quantity_asc' })
  assert.deepEqual(queries[1].order, [['quantity', 'ASC']])
  await service.getKitchenInventoryListService('kitchen-1', { sort: 'name_asc' })
  assert.equal(queries[2].order[0][1], 'name')
})

test('inventory updates enforce ownership and validate quantity', async t => {
  const find = t.mock.method(KitchenInventory, 'findByPk', async () => ({ kitchenId: 'other-kitchen' }))
  await assert.rejects(service.updateInventoryAvailabilityService('kitchen-1', 'inventory-1', true), { statusCode: 403 })
  find.mock.restore()
  const row = { id: 'inventory-1', kitchenId: 'kitchen-1', productId: 'product-1', quantity: 1, isAvailable: true,
    async update(values) { Object.assign(this, values) } }
  t.mock.method(KitchenInventory, 'findByPk', async () => row)
  await assert.rejects(service.updateInventoryQuantityService('kitchen-1', 'inventory-1', -1), { statusCode: 400 })
  const result = await service.updateInventoryQuantityService('kitchen-1', 'inventory-1', 5)
  assert.equal(result.quantity, 5)
  assert.equal(result.status, 'In Stock')
})

test('inventory availability reports missing items and updates owned items', async t => {
  const find = t.mock.method(KitchenInventory, 'findByPk', async () => null)
  await assert.rejects(service.updateInventoryAvailabilityService('kitchen-1', 'missing', true), { statusCode: 404 })
  find.mock.restore()
  const row = { id: 'inventory-1', kitchenId: 'kitchen-1', productId: 'product-1', quantity: 0, isAvailable: true,
    async update(values) { Object.assign(this, values) } }
  t.mock.method(KitchenInventory, 'findByPk', async () => row)
  const result = await service.updateInventoryAvailabilityService('kitchen-1', 'inventory-1', false)
  assert.equal(result.isAvailable, false)
  assert.equal(result.status, 'Out of Stock')
})

test('inventory quantity rejects fractions, missing values, and nonnumbers before lookup', async t => {
  const find = t.mock.method(KitchenInventory, 'findByPk', async () => { throw new Error('unexpected lookup') })
  for (const quantity of [undefined, null, NaN, -1, 1.5, '5']) {
    await assert.rejects(service.updateInventoryQuantityService('kitchen-1', 'inventory-1', quantity), { statusCode: 400 })
  }
  assert.equal(find.mock.callCount(), 0)
})

test('inventory quantity reports missing and foreign inventory rows', async t => {
  const find = t.mock.method(KitchenInventory, 'findByPk', async () => null)
  await assert.rejects(service.updateInventoryQuantityService('kitchen-1', 'missing', 1), { statusCode: 404 })
  find.mock.restore()
  t.mock.method(KitchenInventory, 'findByPk', async () => ({ kitchenId: 'other-kitchen' }))
  await assert.rejects(service.updateInventoryQuantityService('kitchen-1', 'inventory-1', 1), { statusCode: 403 })
})

test('availability controller rejects a non-boolean value before writing', async t => {
  const find = t.mock.method(KitchenInventory, 'findByPk', async () => { throw new Error('unexpected inventory query') })
  await assert.rejects(controller.updateInventoryAvailability({ kitchenAuth: { kitchenId: 'kitchen-1' }, params: { id: 'inventory-1' }, body: { isAvailable: 'true' } }, res()), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 0)
})
