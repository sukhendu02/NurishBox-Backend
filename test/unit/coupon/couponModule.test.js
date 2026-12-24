import assert from 'node:assert/strict'
import { test } from 'node:test'
import { Op } from 'sequelize'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { default: Coupon } = await import('../../../src/models/coupon.js')
const { default: CouponRedemption } = await import('../../../src/models/couponRedemption.js')
const { default: Order } = await import('../../../src/models/order.js')
const { default: Cart } = await import('../../../src/models/cart.js')
const { User } = await import('../../../src/modules/auth/Models/user.js')
const { generateAccessToken } = await import('../../../src/utils/token.js')
const service = await import('../../../src/modules/coupon/service/couponService.js')
const controller = await import('../../../src/modules/coupon/controller/couponController.js')
const { default: router } = await import('../../../src/modules/coupon/route/couponRoutes.js')

const coupon = (overrides = {}) => ({
  id: 'coupon-1', code: 'SAVE20', scope: 'GLOBAL', userId: null,
  isActive: true, startAt: null, endAt: null, firstOrderOnly: false,
  minOrderValue: 0, usageLimitTotal: null, usageLimitPerUser: null,
  discountType: 'FLAT', discountValue: '20', maxDiscountAmount: null,
  ...overrides,
})
const cartSummary = (overrides = {}) => ({ subtotal: 200, deliveryFee: 30, ...overrides })
const response = () => ({
  statusCode: 200, body: null,
  setHeader() {},
  status(code) { this.statusCode = code; return this },
  json(body) { this.body = body; return this },
})

test('coupon routes protect apply and remove while allowing public listings', () => {
  for (const [method, path, layers] of [
    ['post', '/', 2], ['post', '/remove', 2], ['get', '/available', 2],
  ]) {
    const route = router.stack.find(layer => layer.route?.path === path && layer.route.methods[method])?.route
    assert.ok(route, `${method.toUpperCase()} ${path} missing`)
    assert.equal(route.stack.length, layers)
  }
})

test('validateCoupon normalizes the code and rejects unknown or inactive coupons', async t => {
  const find = t.mock.method(Coupon, 'findOne', async query => {
    assert.deepEqual(query.where, { code: 'SAVE20' })
    return null
  })
  assert.equal((await service.validateCoupon(' save20 ', 'user-1', cartSummary())).reason, 'INVALID_CODE')
  find.mock.restore()
  t.mock.method(Coupon, 'findOne', async () => coupon({ isActive: false }))
  assert.equal((await service.validateCoupon('save20', 'user-1', cartSummary())).reason, 'INACTIVE')
})

test('validateCoupon rejects a coupon before its start or after its end', async t => {
  const find = t.mock.method(Coupon, 'findOne', async () => coupon({ startAt: new Date(Date.now() + 86400000) }))
  assert.equal((await service.validateCoupon('save20', 'user-1', cartSummary())).reason, 'NOT_STARTED')
  find.mock.restore()
  t.mock.method(Coupon, 'findOne', async () => coupon({ endAt: new Date(Date.now() - 86400000) }))
  assert.equal((await service.validateCoupon('save20', 'user-1', cartSummary())).reason, 'EXPIRED')
})

test('user coupons are restricted to their assigned user', async t => {
  t.mock.method(Coupon, 'findOne', async () => coupon({ scope: 'USER', userId: 'owner-1' }))
  assert.equal((await service.validateCoupon('save20', 'other-1', cartSummary())).reason, 'NOT_APPLICABLE_TO_USER')
  assert.equal((await service.validateCoupon('save20', 'owner-1', cartSummary())).valid, true)
})

test('first-order coupons reject users with a prior order', async t => {
  t.mock.method(Coupon, 'findOne', async () => coupon({ firstOrderOnly: true }))
  const count = t.mock.method(Order, 'count', async query => {
    assert.deepEqual(query.where, { userId: 'user-1' })
    return 1
  })
  assert.equal((await service.validateCoupon('save20', 'user-1', cartSummary())).reason, 'FIRST_ORDER_ONLY')
  count.mock.restore()
  t.mock.method(Order, 'count', async () => 0)
  assert.equal((await service.validateCoupon('save20', 'user-1', cartSummary())).valid, true)
})

test('minimum order value is checked against the current subtotal', async t => {
  t.mock.method(Coupon, 'findOne', async () => coupon({ minOrderValue: 250 }))
  const result = await service.validateCoupon('save20', 'user-1', cartSummary())
  assert.equal(result.reason, 'MIN_ORDER_NOT_MET')
  assert.equal(result.minOrderValue, 250)
})

test('total and per-user redemption limits count active uses', async t => {
  const find = t.mock.method(Coupon, 'findOne', async () => coupon({ usageLimitTotal: 5, usageLimitPerUser: 2 }))
  const count = t.mock.method(CouponRedemption, 'count', async query => {
    assert.deepEqual(query.where, { couponId: 'coupon-1', status: 'ACTIVE' })
    return 5
  })
  assert.equal((await service.validateCoupon('save20', 'user-1', cartSummary())).reason, 'LIMIT_REACHED')
  find.mock.restore()
  count.mock.restore()
  t.mock.method(Coupon, 'findOne', async () => coupon({ usageLimitPerUser: 2 }))
  t.mock.method(CouponRedemption, 'count', async query => {
    assert.deepEqual(query.where, { couponId: 'coupon-1', userId: 'user-1', status: 'ACTIVE' })
    return 2
  })
  assert.equal((await service.validateCoupon('save20', 'user-1', cartSummary())).reason, 'USER_LIMIT_REACHED')
})

test('flat discount cannot exceed subtotal', async t => {
  t.mock.method(Coupon, 'findOne', async () => coupon({ discountValue: '300' }))
  const result = await service.validateCoupon('save20', 'user-1', cartSummary())
  assert.equal(result.discountAmount, 200)
  assert.equal(result.eligibleSubtotal, 200)
})

test('percent discount respects maximum discount amount', async t => {
  t.mock.method(Coupon, 'findOne', async () => coupon({ discountType: 'PERCENT', discountValue: '25', maxDiscountAmount: '40' }))
  assert.equal((await service.validateCoupon('save20', 'user-1', cartSummary())).discountAmount, 40)
})

test('free delivery discount requires a fee and equals that fee', async t => {
  t.mock.method(Coupon, 'findOne', async () => coupon({ discountType: 'FREE_DELIVERY', discountValue: null }))
  assert.equal((await service.validateCoupon('save20', 'user-1', cartSummary({ deliveryFee: 0 }))).reason, 'NO_FEE')
  assert.equal((await service.validateCoupon('save20', 'user-1', cartSummary())).discountAmount, 30)
})

test('applyCouponService stores only a valid coupon on the user cart', async t => {
  t.mock.method(Cart, 'findOne', async query => {
    assert.deepEqual(query.where, { userId: 'user-1' })
    return { items: [{ id: 'item-1', quantity: 2, product: {
      id: 'product-1', name: 'Bowl', imageUrl: null, basePrice: '100', discountPrice: null, isAvailable: true,
    } }] }
  })
  t.mock.method(Coupon, 'findOne', async () => coupon())
  const update = t.mock.method(Cart, 'update', async (values, query) => {
    assert.deepEqual(values, { appliedCouponId: 'coupon-1' })
    assert.deepEqual(query.where, { userId: 'user-1' })
  })
  const result = await service.applyCouponService('save20', 'user-1', 'kitchen-1')
  assert.equal(result.valid, true)
  assert.equal(result.discountAmount, 20)
  assert.equal(update.mock.callCount(), 1)
})

test('applyCouponService does not change the cart for an invalid code', async t => {
  t.mock.method(Cart, 'findOne', async () => null)
  t.mock.method(Coupon, 'findOne', async () => null)
  const update = t.mock.method(Cart, 'update', async () => { throw new Error('unexpected cart update') })
  assert.equal((await service.applyCouponService('bad', 'user-1', 'kitchen-1')).reason, 'INVALID_CODE')
  assert.equal(update.mock.callCount(), 0)
})

test('removeCouponService clears the applied coupon for the user', async t => {
  t.mock.method(Cart, 'findOne', async () => null)
  const update = t.mock.method(Cart, 'update', async (values, query) => {
    assert.deepEqual(values, { appliedCouponId: null })
    assert.deepEqual(query.where, { userId: 'user-1' })
  })
  const result = await service.removeCouponService('user-1')
  assert.equal(result.success, true)
  assert.equal(update.mock.callCount(), 1)
})

test('cart summary ignores a coupon without a user or coupon ID', async t => {
  const find = t.mock.method(Coupon, 'findByPk', async () => { throw new Error('unexpected coupon query') })
  assert.deepEqual(await service.applyCouponToCartSummary(null, 'coupon-1', cartSummary(), 'kitchen-1'),
    { appliedCoupon: null, couponDiscount: 0, deliveryFee: 30 })
  assert.deepEqual(await service.applyCouponToCartSummary('user-1', null, cartSummary(), 'kitchen-1'),
    { appliedCoupon: null, couponDiscount: 0, deliveryFee: 30 })
  assert.equal(find.mock.callCount(), 0)
})

test('cart summary removes a coupon that no longer exists', async t => {
  t.mock.method(Coupon, 'findByPk', async () => null)
  const update = t.mock.method(Cart, 'update', async (values, query) => {
    assert.deepEqual(values, { appliedCouponId: null })
    assert.deepEqual(query.where, { userId: 'user-1' })
  })
  const result = await service.applyCouponToCartSummary('user-1', 'coupon-1', cartSummary(), 'kitchen-1')
  assert.deepEqual(result, { appliedCoupon: null, couponDiscount: 0, deliveryFee: 30 })
  assert.equal(update.mock.callCount(), 1)
})

test('cart summary applies a valid coupon discount', async t => {
  t.mock.method(Coupon, 'findByPk', async () => coupon())
  t.mock.method(Coupon, 'findOne', async () => coupon())
  const result = await service.applyCouponToCartSummary('user-1', 'coupon-1', cartSummary(), 'kitchen-1')
  assert.deepEqual(result, { appliedCoupon: { code: 'SAVE20', discountAmount: 20 }, couponDiscount: 20, deliveryFee: 30 })
})

test('available coupons query limits guests to public active coupons', async t => {
  t.mock.method(Coupon, 'findAll', async query => {
    assert.equal(query.where.isActive, true)
    assert.deepEqual(query.where.scope[Op.notIn], ['PROMOTER', 'KITCHEN'])
    assert.deepEqual(query.where[Op.and][2], { userId: null, scope: 'GLOBAL' })
    return [{ id: 'public-1', userId: null }]
  })
  assert.deepEqual(await service.getAvailableCouponsService(), {
    userCoupon: [], availableCoupon: [{ id: 'public-1', userId: null }],
  })
})

test('available coupons separate a user’s coupons from public coupons', async t => {
  t.mock.method(Coupon, 'findAll', async query => {
    assert.deepEqual(query.where[Op.and][2][Op.or], [{ userId: 'user-1', scope: 'USER' }, { userId: null, scope: 'GLOBAL' }])
    assert.ok(query.attributes.includes('title'))
    return [{ id: 'private-1', userId: 'user-1' }, { id: 'public-1', userId: null }]
  })
  assert.deepEqual(await service.getAvailableCouponsService('user-1'), {
    userCoupon: [{ id: 'private-1', userId: 'user-1' }],
    availableCoupon: [{ id: 'public-1', userId: null }],
  })
})

test('apply controller rejects an empty coupon code', async () => {
  await assert.rejects(controller.applyCoupon({ body: {}, user: { id: 'user-1' } }, response()), { statusCode: 400 })
})

test('available controller supports a guest request', async t => {
  t.mock.method(Coupon, 'findAll', async () => [{ id: 'public-1', userId: null }])
  const res = response()
  await controller.getAvailableCoupons({}, res)
  assert.equal(res.statusCode, 200)
  assert.deepEqual(res.body.data.availableCoupon, [{ id: 'public-1', userId: null }])
})

test('available route authenticates supplied access tokens and keeps guest access', async t => {
  process.env.JWT_ACCESS_SECRET ||= 'coupon-test-access-secret'
  const route = router.stack.find(layer => layer.route?.path === '/available').route
  const authenticateIfPresent = route.stack[0].handle
  const user = { id: 'user-1', role: 'USER' }
  const find = t.mock.method(User, 'findByPk', async id => {
    assert.equal(id, user.id)
    return user
  })
  const guest = { headers: {} }
  await authenticateIfPresent(guest, {}, () => {})
  assert.equal(guest.user, undefined)
  assert.equal(find.mock.callCount(), 0)

  const req = { headers: { authorization: `Bearer ${generateAccessToken(user)}` } }
  await authenticateIfPresent(req, {}, () => {})
  assert.equal(req.user, user)
  await assert.rejects(authenticateIfPresent({ headers: { authorization: 'Bearer invalid' } }, {}, () => {}), { statusCode: 401 })
})
