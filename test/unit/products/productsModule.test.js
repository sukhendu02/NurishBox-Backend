import assert from 'node:assert/strict'
import { test } from 'node:test'
import { Op } from 'sequelize'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { default: Product } = await import('../../../src/models/product.js')
const { default: Kitchen } = await import('../../../src/models/kitchen.js')
const { default: KitchenInventory } = await import('../../../src/models/kitchenInventory.js')
const { default: Address } = await import('../../../src/models/address.js')
const { default: Cart } = await import('../../../src/models/cart.js')
const { getallItemsService, getSuggestedItemsService } = await import('../../../src/modules/products/service/productService.js')
const { getAllItems, getSuggestedItems } = await import('../../../src/modules/products/controller/productController.js')
const { default: router } = await import('../../../src/modules/products/route/productRoute.js')

const kitchen = (id = 'k1', overrides = {}) => ({
  id, name: id, isActive: true, acceptingOrders: true,
  latitude: 22.5, longitude: 88.3, radiusKm: 10,
  ...overrides,
  toJSON() { const { toJSON, ...values } = this; return values },
})

function catalogue(t, count = 0, rows = []) {
  return t.mock.method(Product, 'findAndCountAll', async () => ({ count, rows }))
}

function response() {
  return {
    statusCode: null, body: null,
    status(code) { this.statusCode = code; return this },
    json(body) { this.body = body; return this },
  }
}

test('router exposes both GET endpoints with optional authentication', () => {
  for (const path of ['/', '/suggested']) {
    const route = router.stack.find(layer => layer.route?.path === path)?.route
    assert.ok(route, `${path} missing`)
    assert.equal(route.methods.get, true)
    assert.equal(route.stack.length, 2)
    assert.equal(route.stack[0].name, 'optionalAuth')
  }
})

test('catalogue without a location returns master products and pagination', async t => {
  const query = catalogue(t, 21, [{ id: 'p1' }])
  const result = await getallItemsService({ page: '2', limit: '10' })
  assert.equal(result.status, 'no_location')
  assert.equal(result.canOrder, false)
  assert.equal(result.kitchen, null)
  assert.deepEqual(result.data, [{ id: 'p1' }])
  assert.deepEqual(result.pagination, {
    total: 21, page: 2, limit: 10, totalPages: 3,
    hasNextPage: true, hasPrevPage: true,
  })
  const options = query.mock.calls[0].arguments[0]
  assert.deepEqual(options.include, [])
  assert.equal(options.offset, 10)
  assert.equal(options.distinct, true)
  assert.deepEqual(options.where, { discontinued: false, deletedAt: null })
  assert.deepEqual(options.order, [['isFeatured', 'DESC'], ['isPopular', 'DESC']])
})

test('empty catalogue has zero pages and no navigation', async t => {
  catalogue(t)
  const result = await getallItemsService({})
  assert.deepEqual(result.data, [])
  assert.equal(result.pagination.totalPages, 0)
  assert.equal(result.pagination.hasNextPage, false)
  assert.equal(result.pagination.hasPrevPage, false)
})

test('catalogue filters single and multiple values, flags, ranges and search', async t => {
  const find = catalogue(t)
  await getallItemsService({
    category: ' lunch, dinner ', type: ' veg ', goal: 'Gain,Maintain',
    featured: 'true', popular: 'true', discounted: 'true',
    minPrice: '0', maxPrice: '99.5', minCalories: '0', maxCalories: '500',
    search: '  bowl  ', sortBy: 'price_desc',
  })
  const { where, order } = find.mock.calls[0].arguments[0]
  assert.deepEqual(where.category[Op.in], ['LUNCH', 'DINNER'])
  assert.equal(where.type, 'VEG')
  assert.deepEqual(where.goal[Op.in], ['Gain', 'Maintain'])
  assert.equal(where.isFeatured, true)
  assert.equal(where.isPopular, true)
  assert.equal(where.basePrice[Op.gte], 0)
  assert.equal(where.basePrice[Op.lte], 99.5)
  assert.equal(where.caloriesKcal[Op.gte], 0)
  assert.equal(where.caloriesKcal[Op.lte], 500)
  assert.equal(where.discountPrice[Op.ne], null)
  assert.equal(where.name[Op.iLike], '%bowl%')
  assert.deepEqual(order[0], ['basePrice', 'DESC'])
  await getallItemsService({ category: ' lunch ', goal: 'Gain', featured: 'false', popular: 'false', discounted: 'false' })
  const plain = find.mock.calls[1].arguments[0].where
  assert.equal(plain.category, 'LUNCH')
  assert.equal(plain.goal, 'Gain')
  assert.equal(plain.isFeatured, undefined)
  assert.equal(plain.discountPrice, undefined)
})

test('every supported sort uses its mapped column and direction', async t => {
  const find = catalogue(t)
  const sorts = {
    price_asc: ['basePrice', 'ASC'], price_desc: ['basePrice', 'DESC'],
    calories_asc: ['caloriesKcal', 'ASC'], calories_desc: ['caloriesKcal', 'DESC'],
    popular: ['totalOrders', 'DESC'], newest: ['createdAt', 'DESC'],
    unknown: ['isFeatured', 'DESC'],
  }
  for (const [sortBy, expected] of Object.entries(sorts)) await getallItemsService({ sortBy })
  find.mock.calls.forEach((call, index) => {
    assert.deepEqual(call.arguments[0].order[0], Object.values(sorts)[index])
  })
})

test('pagination clamps page and limit boundaries', async t => {
  const find = catalogue(t)
  const first = await getallItemsService({ page: '-4', limit: '0' })
  assert.equal(first.pagination.page, 1)
  assert.equal(first.pagination.limit, 1)
  const second = await getallItemsService({ page: '3', limit: '1000' })
  assert.equal(second.pagination.limit, 50)
  assert.equal(find.mock.calls[1].arguments[0].offset, 100)
  const malformed = await getallItemsService({ page: 'oops', limit: 'NaN' })
  assert.equal(malformed.pagination.page, 1)
  assert.equal(malformed.pagination.limit, 10)
  assert.equal(find.mock.calls[2].arguments[0].offset, 0)
})

test('invalid and reversed numeric filters fail before querying', async t => {
  const find = catalogue(t)
  for (const query of [
    { minPrice: 'nope' }, { maxPrice: '-1' }, { minCalories: 'Infinity' },
    { minPrice: '20', maxPrice: '10' }, { minCalories: '100', maxCalories: '20' },
  ]) await assert.rejects(getallItemsService(query), { code: 'BAD_REQUEST' })
  assert.equal(find.mock.callCount(), 0)
})

test('mapped operational kitchen restricts products to its inventory', async t => {
  const mapped = kitchen()
  const findKitchen = t.mock.method(Kitchen, 'findOne', async () => mapped)
  const find = catalogue(t, 1, [{ id: 'p1' }])
  const result = await getallItemsService({}, { kitchenId: 'k1' })
  assert.equal(result.status, 'open')
  assert.equal(result.canOrder, true)
  assert.deepEqual(result.kitchen, { id: 'k1', name: 'k1' })
  assert.deepEqual(findKitchen.mock.calls[0].arguments[0].where, { id: 'k1' })
  const inventory = find.mock.calls[0].arguments[0].include[0]
  assert.equal(inventory.model, KitchenInventory)
  assert.equal(inventory.required, true)
  assert.deepEqual(inventory.where, { kitchenId: 'k1' })
})

test('paused mapped kitchen reports not accepting without coordinates', async t => {
  t.mock.method(Kitchen, 'findOne', async () => kitchen('k1', { acceptingOrders: false }))
  catalogue(t)
  const result = await getallItemsService({}, { kitchenId: 'k1' })
  assert.equal(result.status, 'not_accepting')
  assert.equal(result.canOrder, false)
  assert.equal(result.kitchen, null)
})

test('missing or inactive mapped kitchen is not serviceable without a fallback', async t => {
  let mapped = null
  t.mock.method(Kitchen, 'findOne', async () => mapped)
  catalogue(t)
  assert.equal((await getallItemsService({}, { kitchenId: 'missing' })).status, 'not_serviceable')
  mapped = kitchen('k1', { isActive: false })
  assert.equal((await getallItemsService({}, { kitchenId: 'k1' })).status, 'not_serviceable')
})

test('coordinates select closest operational kitchen within its radius', async t => {
  const findAll = t.mock.method(Kitchen, 'findAll', async () => [
    kitchen('far', { latitude: 22.55 }), kitchen('near'),
  ])
  const find = catalogue(t)
  const result = await getallItemsService({}, { latitude: '22.5', longitude: '88.3' })
  assert.equal(result.kitchen.id, 'near')
  assert.equal(find.mock.calls[0].arguments[0].include[0].where.kitchenId, 'near')
  assert.deepEqual(findAll.mock.calls[0].arguments[0].where, { isActive: true, acceptingOrders: true })
})

test('paused mapped kitchen falls back to a nearby operational kitchen', async t => {
  t.mock.method(Kitchen, 'findOne', async () => kitchen('paused', { acceptingOrders: false }))
  t.mock.method(Kitchen, 'findAll', async () => [kitchen('backup')])
  catalogue(t)
  const result = await getallItemsService({}, { kitchenId: 'paused', latitude: '22.5', longitude: '88.3' })
  assert.equal(result.status, 'open')
  assert.equal(result.kitchen.id, 'backup')
})

test('paused mapped kitchen without a nearby fallback retains its paused status', async t => {
  t.mock.method(Kitchen, 'findOne', async () => kitchen('paused', { acceptingOrders: false }))
  t.mock.method(Kitchen, 'findAll', async () => [kitchen('distant', { latitude: 0 })])
  catalogue(t)
  const result = await getallItemsService({}, { kitchenId: 'paused', latitude: '22.5', longitude: '88.3' })
  assert.equal(result.status, 'not_accepting')
  assert.equal(result.kitchen, null)
})

test('catalogue propagates database failures', async t => {
  t.mock.method(Product, 'findAndCountAll', async () => { throw new Error('database unavailable') })
  await assert.rejects(getallItemsService({}), /database unavailable/)
})

test('out of range coordinates leave catalogue browsable but not orderable', async t => {
  t.mock.method(Kitchen, 'findAll', async () => [kitchen()])
  const find = catalogue(t)
  const result = await getallItemsService({}, { latitude: '0', longitude: '0' })
  assert.equal(result.status, 'not_serviceable')
  assert.equal(result.canOrder, false)
  assert.deepEqual(find.mock.calls[0].arguments[0].include, [])
})

test('suggestions require a kitchen and stocked available inventory', async t => {
  const inventory = t.mock.method(KitchenInventory, 'findAll', async () => [])
  const products = t.mock.method(Product, 'findAll', async () => [])
  assert.deepEqual(await getSuggestedItemsService(null, []), [])
  assert.deepEqual(await getSuggestedItemsService('k1', []), [])
  assert.equal(inventory.mock.callCount(), 1)
  assert.equal(products.mock.callCount(), 0)
  const where = inventory.mock.calls[0].arguments[0].where
  assert.equal(where.kitchenId, 'k1')
  assert.equal(where.isAvailable, true)
  assert.equal(where.quantity[Op.gt], 0)
})

test('suggestions prefer cart categories, exclude cart products, then backfill', async t => {
  t.mock.method(console, 'log', () => {})
  t.mock.method(KitchenInventory, 'findAll', async () => [{ productId: 'p1' }, { productId: 'p2' }, { productId: 'p3' }])
  const find = t.mock.method(Product, 'findAll', async options => options.where.category ? [{ id: 'p2' }] : [{ id: 'p3' }])
  const result = await getSuggestedItemsService('k1', [
    { product: { id: 'p1', category: 'LUNCH' } }, { product: null },
    { product: { id: 'p1', category: 'LUNCH' } },
  ])
  assert.deepEqual(result.map(p => p.id), ['p2', 'p3'])
  assert.deepEqual(find.mock.calls[0].arguments[0].where.category[Op.in], ['LUNCH'])
  assert.deepEqual(find.mock.calls[0].arguments[0].where.id[Op.notIn], ['p1', 'p1'])
  assert.deepEqual(find.mock.calls[1].arguments[0].where.id[Op.notIn], ['p1', 'p1', 'p2'])
  assert.equal(find.mock.calls[1].arguments[0].limit, 5)
})

test('six category matches need no backfill; an empty cart searches all categories', async t => {
  t.mock.method(console, 'log', () => {})
  t.mock.method(KitchenInventory, 'findAll', async () => [{ productId: 'p1' }])
  const six = Array.from({ length: 6 }, (_, i) => ({ id: `p${i}` }))
  const find = t.mock.method(Product, 'findAll', async () => six)
  assert.equal((await getSuggestedItemsService('k1', [])).length, 6)
  assert.equal(find.mock.callCount(), 1)
  assert.equal(find.mock.calls[0].arguments[0].where.category, undefined)
  assert.deepEqual(find.mock.calls[0].arguments[0].where.id[Op.notIn], [null])
  assert.equal(find.mock.calls[0].arguments[0].limit, 6)
})

test('catalogue controller uses selected address and guards lookup by user', async t => {
  t.mock.method(console, 'log', () => {})
  const address = t.mock.method(Address, 'findOne', async () => ({ kitchenId: 'k1', latitude: 22.5, longitude: 88.3 }))
  t.mock.method(Kitchen, 'findOne', async () => kitchen())
  catalogue(t)
  const res = response()
  await getAllItems({ user: { id: 'u1' }, headers: { 'x-address-id': 'a1' }, query: { lat: '0', lng: '0' } }, res)
  assert.deepEqual(address.mock.calls[0].arguments[0].where, { id: 'a1', userId: 'u1' })
  assert.equal(res.statusCode, 200)
  assert.equal(res.body.success, true)
  assert.equal(res.body.kitchen.id, 'k1')
})

test('catalogue controller uses current coordinates for a signed-in user and a guest', async t => {
  t.mock.method(console, 'log', () => {})
  const address = t.mock.method(Address, 'findOne', async () => null)
  const allKitchens = t.mock.method(Kitchen, 'findAll', async () => [kitchen()])
  catalogue(t)
  const userRes = response()
  await getAllItems({ user: { id: 'u1' }, headers: {}, query: { lat: '22.5', lng: '88.3' } }, userRes)
  assert.equal(address.mock.callCount(), 0)
  assert.equal(userRes.body.status, 'open')
  const guestRes = response()
  await getAllItems({ headers: {}, query: { lat: '22.5', lng: '88.3' } }, guestRes)
  assert.equal(address.mock.callCount(), 0)
  assert.equal(allKitchens.mock.callCount(), 2)
  assert.equal(guestRes.body.success, true)
})

test('catalogue controller uses the default saved address when coordinates are absent', async t => {
  t.mock.method(console, 'log', () => {})
  const address = t.mock.method(Address, 'findOne', async () => ({ kitchenId: 'k1', latitude: 22.5, longitude: 88.3 }))
  t.mock.method(Kitchen, 'findOne', async () => kitchen())
  catalogue(t)
  const res = response()
  await getAllItems({ user: { id: 'u1' }, headers: {}, query: {} }, res)
  assert.deepEqual(address.mock.calls[0].arguments[0].where, { userId: 'u1', isDefault: true })
  assert.equal(res.body.kitchen.id, 'k1')
})

test('catalogue controller does not reuse a saved outlet when current location is unavailable', async t => {
  t.mock.method(console, 'log', () => {})
  const address = t.mock.method(Address, 'findOne', async () => ({ kitchenId: 'k1' }))
  catalogue(t)
  const res = response()
  await getAllItems({ user: { id: 'u1' }, headers: {}, query: { currentLocation: 'true' } }, res)
  assert.equal(address.mock.callCount(), 0)
  assert.equal(res.body.kitchen, null)
  assert.equal(res.body.canOrder, false)
})

test('suggestions controller handles a guest with no cart', async t => {
  t.mock.method(console, 'log', () => {})
  t.mock.method(Cart, 'findOne', async () => null)
  const res = response()
  await getSuggestedItems({ headers: {}, sessionId: 's1' }, res)
  assert.equal(res.statusCode, 200)
  assert.deepEqual(res.body, { success: true, suggestedItems: [] })
})

test('suggestions controller uses selected address and cart identity', async t => {
  t.mock.method(console, 'log', () => {})
  const address = t.mock.method(Address, 'findOne', async () => ({ kitchenId: 'k1' }))
  const cart = t.mock.method(Cart, 'findOne', async () => ({ items: [] }))
  t.mock.method(KitchenInventory, 'findAll', async () => [])
  const res = response()
  await getSuggestedItems({ user: { id: 'u1' }, headers: { 'x-address-id': 'a1' } }, res)
  assert.deepEqual(address.mock.calls[0].arguments[0].where, { id: 'a1', userId: 'u1' })
  assert.deepEqual(cart.mock.calls[0].arguments[0].where, { userId: 'u1' })
  assert.deepEqual(res.body.suggestedItems, [])
})
