import assert from 'node:assert/strict'
import { test } from 'node:test'
import { Op } from 'sequelize'

// Model methods are mocked; no database connection is opened.
process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { default: Cart } = await import('../../../src/models/cart.js')
const { default: CartItem } = await import('../../../src/models/cartItems.js')
const { default: Product } = await import('../../../src/models/product.js')
const { default: KitchenInventory } = await import('../../../src/models/kitchenInventory.js')
const { default: Kitchen } = await import('../../../src/models/kitchen.js')
const { default: Address } = await import('../../../src/models/address.js')
const service = await import('../../../src/modules/cart/service/cartService.js')
const controller = await import('../../../src/modules/cart/controller/cartController.js')
const { default: router } = await import('../../../src/modules/cart/route/cartRoute.js')

const item = (quantity = 2) => ({
  id: 'item-1', quantity,
  product: { id: 'product-1', name: 'Bowl', imageUrl: null, basePrice: '100', discountPrice: '80', isAvailable: true },
})

const response = () => ({
  statusCode: 200, body: null,
  status(code) { this.statusCode = code; return this },
  json(body) { this.body = body; return this },
})

test('cart routes expose read, add, update, remove, clear, and availability operations', () => {
  for (const [method, path] of [
    ['get', '/'], ['post', '/'], ['patch', '/:itemId'],
    ['delete', '/:itemId'], ['delete', '/'], ['post', '/check-availability'],
  ]) {
    const route = router.stack.find(layer => layer.route?.path === path && layer.route.methods[method])?.route
    assert.ok(route, `${method.toUpperCase()} ${path} missing`)
    assert.equal(route.stack.length, 2)
  }
})

test('identity selects the user over the guest session', () => {
  assert.deepEqual(controller.getIdentity({ user: { id: 'user-1' }, sessionId: 'guest-1' }), { userId: 'user-1', sessionId: null })
  assert.deepEqual(controller.getIdentity({ sessionId: 'guest-1' }), { userId: null, sessionId: 'guest-1' })
})

test('getOrCreateCart finds an existing cart or creates one for the correct identity', async t => {
  const found = { id: 'cart-1' }
  const find = t.mock.method(Cart, 'findOne', async query => {
    assert.deepEqual(query.where, { userId: 'user-1' })
    return found
  })
  const create = t.mock.method(Cart, 'create', async values => ({ id: 'cart-2', ...values }))
  assert.equal(await service.getOrCreateCart({ userId: 'user-1', sessionId: 'guest-1' }), found)
  assert.equal(create.mock.callCount(), 0)
  find.mock.restore()
  t.mock.method(Cart, 'findOne', async query => {
    assert.deepEqual(query.where, { sessionId: 'guest-1' })
    return null
  })
  assert.deepEqual(await service.getOrCreateCart({ sessionId: 'guest-1' }), { id: 'cart-2', sessionId: 'guest-1' })
})

test('getCartService returns an empty summary and prices an existing cart', async t => {
  const find = t.mock.method(Cart, 'findOne', async query => {
    assert.deepEqual(query.where, { sessionId: 'guest-1' })
    return null
  })
  const empty = await service.getCartService({ sessionId: 'guest-1' })
  assert.deepEqual(empty.items, [])
  assert.equal(empty.totalAmount, 0)
  find.mock.restore()
  t.mock.method(Cart, 'findOne', async () => ({ items: [item()] }))
  const filled = await service.getCartService({ sessionId: 'guest-1' })
  assert.equal(filled.itemCount, 2)
  assert.equal(filled.subtotal, 160)
  assert.equal(filled.totalSavings, 40)
  assert.equal(filled.items[0].unitPrice, 80)
})

test('getCartService2 marks all items unavailable when no kitchen is selected', async t => {
  t.mock.method(Cart, 'findOne', async () => ({ items: [item()] }))
  const result = await service.getCartService2({ userId: 'user-1' }, null)
  assert.deepEqual(result.unavailableItems, ['product-1'])
  assert.equal(result.eta, null)
  assert.equal(result.subtotal, 160)
})

test('addToCartService rejects missing, unavailable, and invalid quantities before writing', async t => {
  const product = t.mock.method(Product, 'findByPk', async () => null)
  const cartFind = t.mock.method(Cart, 'findOne', async () => { throw new Error('should not query cart') })
  await assert.rejects(service.addToCartService({ userId: 'user-1' }, 'missing'), { statusCode: 404 })
  product.mock.restore()
  t.mock.method(Product, 'findByPk', async () => ({ isAvailable: false }))
  await assert.rejects(service.addToCartService({ userId: 'user-1' }, 'product-1'), { statusCode: 400 })
  Product.findByPk.mock.restore()
  t.mock.method(Product, 'findByPk', async () => ({ isAvailable: true }))
  for (const quantity of [0, 21]) {
    await assert.rejects(service.addToCartService({ userId: 'user-1' }, 'product-1', quantity), { statusCode: 400 })
  }
  assert.equal(cartFind.mock.callCount(), 0)
})

test('addToCartService creates a new item and increments an existing one', async t => {
  t.mock.method(Product, 'findByPk', async () => ({ isAvailable: true }))
  t.mock.method(Cart, 'findOne', async () => ({ id: 'cart-1' }))
  t.mock.method(Cart, 'findByPk', async id => {
    assert.equal(id, 'cart-1')
    return { items: [item(3)] }
  })
  const existing = t.mock.method(CartItem, 'findOne', async () => null)
  const create = t.mock.method(CartItem, 'create', async values => values)
  const added = await service.addToCartService({ userId: 'user-1' }, 'product-1', 2)
  assert.deepEqual(create.mock.calls[0].arguments[0], { cartId: 'cart-1', productId: 'product-1', quantity: 2 })
  assert.equal(added.itemCount, 3)

  existing.mock.restore()
  const update = t.mock.fn(async () => {})
  t.mock.method(CartItem, 'findOne', async () => ({ quantity: 18, update }))
  await service.addToCartService({ userId: 'user-1' }, 'product-1', 2)
  assert.deepEqual(update.mock.calls[0].arguments[0], { quantity: 20 })
  await assert.rejects(service.addToCartService({ userId: 'user-1' }, 'product-1', 3), { statusCode: 400 })
  assert.equal(create.mock.callCount(), 1)
})

test('updateCartItemsService validates ownership and updates the requested item', async t => {
  const cart = t.mock.method(Cart, 'findOne', async query => {
    assert.deepEqual(query.where, { userId: 'user-1' })
    return { id: 'cart-1' }
  })
  const update = t.mock.fn(async () => {})
  const findItem = t.mock.method(CartItem, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'item-1', cartId: 'cart-1' })
    return { update }
  })
  t.mock.method(Cart, 'findByPk', async () => ({ items: [item(4)] }))
  await assert.rejects(service.updateCartItemsService({ userId: 'user-1' }, 'item-1', 0), { statusCode: 400 })
  assert.equal(cart.mock.callCount(), 0)
  const result = await service.updateCartItemsService({ userId: 'user-1' }, 'item-1', 4)
  assert.deepEqual(update.mock.calls[0].arguments[0], { quantity: 4 })
  assert.equal(result.itemCount, 4)
  findItem.mock.restore()
  t.mock.method(CartItem, 'findOne', async () => null)
  await assert.rejects(service.updateCartItemsService({ userId: 'user-1' }, 'other', 1), { statusCode: 404 })
})

test('removeItemfromCart deletes only an item belonging to the selected cart', async t => {
  t.mock.method(Cart, 'findOne', async query => {
    assert.deepEqual(query.where, { sessionId: 'guest-1' })
    return { id: 'cart-1' }
  })
  const destroy = t.mock.fn(async () => {})
  t.mock.method(CartItem, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'item-1', cartId: 'cart-1' })
    return { destroy }
  })
  t.mock.method(Cart, 'findByPk', async () => ({ items: [] }))
  const result = await service.removeItemfromCart({ sessionId: 'guest-1' }, 'item-1')
  assert.equal(destroy.mock.callCount(), 1)
  assert.deepEqual(result.items, [])
  assert.equal(result.itemCount, 0)
})

test('clearCartService removes items only from the selected cart', async t => {
  const find = t.mock.method(Cart, 'findOne', async () => null)
  const destroy = t.mock.method(CartItem, 'destroy', async () => 2)
  assert.match((await service.clearCartService({ userId: 'user-1' })).message, /already empty/)
  assert.equal(destroy.mock.callCount(), 0)
  find.mock.restore()
  t.mock.method(Cart, 'findOne', async query => {
    assert.deepEqual(query.where, { userId: 'user-1' })
    return { id: 'cart-1' }
  })
  await service.clearCartService({ userId: 'user-1' })
  assert.deepEqual(destroy.mock.calls[0].arguments[0], { where: { cartId: 'cart-1' } })
})

test('mergerCartService combines guest quantities, caps at 20, and removes the guest cart', async t => {
  const guestDestroy = t.mock.fn(async () => {})
  t.mock.method(Cart, 'findOne', async query => {
    if (query.where.sessionId) {
      assert.equal(query.where.sessionId, 'guest-1')
      return { id: 'guest-cart', items: [
        { productId: 'product-1', quantity: 3 },
        { productId: 'product-2', quantity: 2 },
      ], destroy: guestDestroy }
    }
    assert.deepEqual(query.where, { userId: 'user-1' })
    return query.include ? { id: 'user-cart', items: [item()] } : { id: 'user-cart' }
  })
  const update = t.mock.fn(async () => {})
  t.mock.method(CartItem, 'findOne', async query => {
    assert.equal(query.where.cartId, 'user-cart')
    return query.where.productId === 'product-1' ? { quantity: 19, update } : null
  })
  const create = t.mock.method(CartItem, 'create', async values => values)
  const destroyItems = t.mock.method(CartItem, 'destroy', async () => 2)
  const result = await service.mergerCartService('user-1', 'guest-1')
  assert.deepEqual(update.mock.calls[0].arguments[0], { quantity: 20 })
  assert.deepEqual(create.mock.calls[0].arguments[0], { cartId: 'user-cart', productId: 'product-2', quantity: 2 })
  assert.deepEqual(destroyItems.mock.calls[0].arguments[0], { where: { cartId: 'guest-cart' } })
  assert.equal(guestDestroy.mock.callCount(), 1)
  assert.equal(result.itemCount, 2)
})

test('mergerCartService leaves carts untouched without a guest session', async t => {
  const find = t.mock.method(Cart, 'findOne', async () => { throw new Error('unexpected cart query') })
  assert.equal(await service.mergerCartService('user-1', null), undefined)
  assert.equal(find.mock.callCount(), 0)
})

test('getCartService2 includes kitchen availability, ETA, and totals', async t => {
  t.mock.method(Cart, 'findOne', async query => {
    assert.deepEqual(query.where, { sessionId: 'guest-1' })
    return { items: [item()], appliedCouponId: null }
  })
  t.mock.method(Kitchen, 'findByPk', async () => ({ latitude: 23.2, longitude: 77.4 }))
  t.mock.method(KitchenInventory, 'findAll', async () => [])
  const result = await service.getCartService2(
    { sessionId: 'guest-1' },
    { kitchenId: 'kitchen-1', latitude: 23.2, longitude: 77.4 },
  )
  assert.equal(result.eta, 15)
  assert.equal(result.etaDistance, 0)
  assert.deepEqual(result.unavailableItems, ['product-1'])
  assert.equal(result.subtotal, 160)
  assert.equal(result.totalAmount, result.subtotal + result.deliveryFee)
})

test('availability classifies missing, disabled, empty, and insufficient stock', async t => {
  t.mock.method(KitchenInventory, 'findAll', async query => {
    assert.equal(query.where.kitchenId, 'kitchen-1')
    assert.deepEqual(query.where.productId[Op.in], ['missing', 'disabled', 'empty', 'short', 'ready'])
    return [
      { productId: 'disabled', isAvailable: false, quantity: 10 },
      { productId: 'empty', isAvailable: true, quantity: 0 },
      { productId: 'short', isAvailable: true, quantity: 1 },
      { productId: 'ready', isAvailable: true, quantity: 5 },
    ]
  })
  const result = await service.checkItemAvailabilityService('kitchen-1', [
    { productId: 'missing', quantity: 1 }, { productId: 'disabled', quantity: 1 },
    { productId: 'empty', quantity: 1 }, { productId: 'short', quantity: 2 },
    { productId: 'ready', quantity: 2 },
  ])
  assert.deepEqual(result.unavailable, [
    { productId: 'missing', reason: 'not_in_kitchen' },
    { productId: 'disabled', reason: 'not_available' },
    { productId: 'empty', reason: 'out_of_stock' },
    { productId: 'short', reason: 'insufficient_stock' },
  ])
  assert.deepEqual(result.available, [{ productId: 'ready', quantity: 2, availableQty: 5 }])
})

test('ETA uses kitchen and selected address coordinates', async t => {
  t.mock.method(Kitchen, 'findByPk', async (id, options) => {
    assert.equal(id, 'kitchen-1')
    assert.deepEqual(options.attributes, ['latitude', 'longitude'])
    return { latitude: 23.2, longitude: 77.4 }
  })
  const result = await service.calculateEtaService2('kitchen-1', { latitude: 23.2, longitude: 77.4 })
  assert.deepEqual(result, { distanceKm: 0, etaMinutes: 15 })
})

test('cart controller resolves a selected address only for the authenticated user', async t => {
  const address = { kitchenId: 'kitchen-1', latitude: 23.2, longitude: 77.4 }
  const find = t.mock.method(Address, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'address-1', userId: 'user-1' })
    return address
  })
  t.mock.method(Cart, 'findOne', async query => {
    assert.deepEqual(query.where, { userId: 'user-1' })
    return null
  })
  const res = response()
  await controller.getCart2({ user: { id: 'user-1' }, sessionId: 'guest-1', headers: { 'x-address-id': 'address-1' }, query: {} }, res)
  assert.equal(find.mock.callCount(), 1)
  assert.equal(res.body.success, true)
  assert.deepEqual(res.body.data.items, [])
})

test('availability controller returns no-kitchen results without querying inventory', async t => {
  const inventory = t.mock.method(KitchenInventory, 'findAll', async () => { throw new Error('unexpected inventory query') })
  const res = response()
  await controller.checkItemAvailability({ body: { kitchenId: null, items: [{ productId: 'product-1' }] } }, res)
  assert.deepEqual(res.body.unavailable, [{ productId: 'product-1', reason: 'no_kitchen' }])
  assert.equal(inventory.mock.callCount(), 0)
})
