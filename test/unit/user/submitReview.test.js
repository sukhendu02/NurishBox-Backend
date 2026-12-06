import assert from 'node:assert/strict'
import { test } from 'node:test'
import { UniqueConstraintError } from 'sequelize'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { sequelize } = await import('../../../src/Config/database.js')
const { default: Order } = await import('../../../src/models/order.js')
const { default: OrderItem } = await import('../../../src/models/orderItem.js')
const { default: Product } = await import('../../../src/models/product.js')
const { default: ProductReview } = await import('../../../src/models/productReview.js')
const { default: Delivery } = await import('../../../src/models/delivery.js')
const { default: Driver } = await import('../../../src/models/driver.js')
const { default: DriverReview } = await import('../../../src/models/driverReview.js')
const { submitReviewService } = await import('../../../src/modules/user/service/submitReview.js')
const { submitReview } = await import('../../../src/modules/user/controller/userController.js')

const response = () => ({
  statusCode: 200, body: null,
  status(code) { this.statusCode = code; return this },
  json(body) { this.body = body; return this },
})

test('review models use distinct tables', () => {
  assert.equal(ProductReview.getTableName(), 'product_review')
  assert.equal(DriverReview.getTableName(), 'driver_review')
})

test('review service validates ratings before opening a transaction', async t => {
  const transaction = t.mock.method(sequelize, 'transaction', async () => { throw new Error('unexpected transaction') })
  for (const items of [[{ orderItemId: 'item-1', rating: 0 }], [{ orderItemId: 'item-1', rating: 6 }]]) {
    await assert.rejects(submitReviewService('order-1', 'user-1', items), { statusCode: 400 })
  }
  await assert.rejects(submitReviewService('order-1', 'user-1', [], { rating: 2.5 }), { statusCode: 400 })
  assert.equal(transaction.mock.callCount(), 0)
})

test('review service requires an owned delivered or refunded order', async t => {
  t.mock.method(sequelize, 'transaction', async callback => callback({}))
  t.mock.method(Order, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'order-1', userId: 'user-1', status: ['DELIVERED', 'REFUNDED'] })
    return null
  })
  await assert.rejects(submitReviewService('order-1', 'user-1', []), { statusCode: 403 })
})

test('product review verifies order item ownership and increments its rating', async t => {
  const tx = { id: 'tx-1' }
  t.mock.method(sequelize, 'transaction', async callback => callback(tx))
  t.mock.method(Order, 'findOne', async () => ({ id: 'order-1' }))
  const findItem = t.mock.method(OrderItem, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'item-1', orderId: 'order-1' })
    return { id: 'item-1', productId: 'product-1' }
  })
  const create = t.mock.method(ProductReview, 'create', async (values, query) => {
    assert.deepEqual(values, {
      order_item_id: 'item-1', product_id: 'product-1', user_id: 'user-1',
      rating: 5, review: 'Great',
    })
    assert.equal(query.transaction, tx)
  })
  const increment = t.mock.method(Product, 'increment', async (values, query) => {
    assert.deepEqual(values, { rating_sum: 5, rating_count: 1 })
    assert.deepEqual(query.where, { id: 'product-1' })
  })
  const result = await submitReviewService('order-1', 'user-1', [{ orderItemId: 'item-1', rating: 5, review: ' Great ' }])
  assert.match(result.message, /Thanks/)
  for (const mock of [findItem, create, increment]) assert.equal(mock.mock.callCount(), 1)
})

test('review service rejects an order item from another order', async t => {
  t.mock.method(sequelize, 'transaction', async callback => callback({}))
  t.mock.method(Order, 'findOne', async () => ({ id: 'order-1' }))
  t.mock.method(OrderItem, 'findOne', async () => null)
  const create = t.mock.method(ProductReview, 'create', async () => { throw new Error('unexpected review creation') })
  await assert.rejects(submitReviewService('order-1', 'user-1', [{ orderItemId: 'other-item', rating: 4 }]), { statusCode: 400 })
  assert.equal(create.mock.callCount(), 0)
})

test('review service reports a clear error for a previously reviewed item', async t => {
  t.mock.method(sequelize, 'transaction', async callback => callback({}))
  t.mock.method(Order, 'findOne', async () => ({ id: 'order-1' }))
  t.mock.method(OrderItem, 'findOne', async () => ({ id: 'item-1', productId: 'product-1' }))
  t.mock.method(ProductReview, 'create', async () => { throw new UniqueConstraintError({}) })
  const increment = t.mock.method(Product, 'increment', async () => {})

  await assert.rejects(
    submitReviewService('order-1', 'user-1', [{ orderItemId: 'item-1', rating: 5 }]),
    { statusCode: 400, message: 'This order has already been reviewed' },
  )
  assert.equal(increment.mock.callCount(), 0)
})

test('driver-only review finds the delivery and increments the driver rating', async t => {
  t.mock.method(sequelize, 'transaction', async callback => callback({ id: 'tx-1' }))
  t.mock.method(Order, 'findOne', async () => ({ id: 'order-1' }))
  t.mock.method(Delivery, 'findOne', async query => {
    assert.deepEqual(query.where, { orderId: 'order-1' })
    return { id: 'delivery-1', driverId: 'driver-1' }
  })
  const create = t.mock.method(DriverReview, 'create', async values => {
    assert.deepEqual(values, {
      delivery_id: 'delivery-1', driver_id: 'driver-1', user_id: 'user-1',
      rating: 4, review: 'On time',
    })
  })
  const increment = t.mock.method(Driver, 'increment', async (values, query) => {
    assert.deepEqual(values, { rating_sum: 4, rating_count: 1 })
    assert.deepEqual(query.where, { id: 'driver-1' })
  })
  await submitReviewService('order-1', 'user-1', [], { rating: 4, review: ' On time ' })
  assert.equal(create.mock.callCount(), 1)
  assert.equal(increment.mock.callCount(), 1)
})

test('review controller maps the storefront payload to product and driver reviews', async t => {
  t.mock.method(sequelize, 'transaction', async callback => callback({}))
  t.mock.method(Order, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'order-1', userId: 'user-1', status: ['DELIVERED', 'REFUNDED'] })
    return { id: 'order-1' }
  })
  t.mock.method(OrderItem, 'findOne', async query => {
    assert.equal(query.where.id, 'item-1')
    return { id: 'item-1', productId: 'product-1' }
  })
  const productReview = t.mock.method(ProductReview, 'create', async values => {
    assert.equal(values.rating, 5)
    assert.equal(values.review, 'Loved it')
  })
  t.mock.method(Product, 'increment', async () => {})
  t.mock.method(Delivery, 'findOne', async () => ({ id: 'delivery-1', driverId: 'driver-1' }))
  const driverReview = t.mock.method(DriverReview, 'create', async values => {
    assert.equal(values.rating, 4)
    assert.equal(values.review, 'Loved it')
  })
  t.mock.method(Driver, 'increment', async () => {})
  const res = response()
  await submitReview({ user: { id: 'user-1' }, body: {
    orderId: 'order-1', dishes: [{ dishId: 'item-1', stars: 5 }, { dishId: 'item-2', stars: 0 }],
    delivery: { stars: 4 }, review: 'Loved it',
  } }, res)
  assert.equal(res.statusCode, 200)
  assert.equal(productReview.mock.callCount(), 1)
  assert.equal(driverReview.mock.callCount(), 1)
})
