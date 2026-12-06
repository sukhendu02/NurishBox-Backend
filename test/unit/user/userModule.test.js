import assert from 'node:assert/strict'
import { test } from 'node:test'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { sequelize } = await import('../../../src/Config/database.js')
const { User } = await import('../../../src/modules/auth/Models/user.js')
const { default: Address } = await import('../../../src/models/address.js')
const { default: Order } = await import('../../../src/models/order.js')
const { default: Delivery } = await import('../../../src/models/delivery.js')
const service = await import('../../../src/modules/user/service/userService.js')
const controller = await import('../../../src/modules/user/controller/userController.js')
const { default: router } = await import('../../../src/modules/user/route/userRoute.js')

const addressData = (overrides = {}) => ({
  label: 'HOME', line1: ' 1 Main St ', city: ' Bhopal ', state: ' MP ',
  pincode: '462001', receiversName: ' Asha ', receiversPhone: '9876543210',
  ...overrides,
})
const response = () => ({
  statusCode: 200, body: null,
  status(code) { this.statusCode = code; return this },
  json(body) { this.body = body; return this },
})

test('user routes protect profile, address, orders, and review operations', () => {
  for (const [method, path] of [
    ['get', '/me'], ['patch', '/me'], ['post', '/me/addresses'], ['get', '/me/addresses'],
    ['get', '/me/addresses/:addressId'], ['patch', '/me/addresses/:addressId'],
    ['delete', '/me/addresses/:addressId'], ['patch', '/me/addresses/:addressId/default'],
    ['get', '/my-orders'], ['post', '/my-orders/submit-review'],
  ]) {
    const route = router.stack.find(layer => layer.route?.path === path && layer.route.methods[method])?.route
    assert.ok(route, `${method.toUpperCase()} ${path} missing`)
    assert.equal(route.stack.length, 2)
  }
})

test('profile lookup returns selected fields and rejects a missing user', async t => {
  const find = t.mock.method(User, 'findByPk', async (id, query) => {
    assert.equal(id, 'user-1')
    assert.ok(query.attributes.includes('dietary_pref'))
    return { id: 'user-1', name: 'Asha' }
  })
  assert.equal((await service.getUserProfileServcie('user-1')).name, 'Asha')
  find.mock.restore()
  t.mock.method(User, 'findByPk', async () => null)
  await assert.rejects(service.getUserProfileServcie('user-1'), { statusCode: 404 })
})

test('profile update validates name and email and rejects a duplicate email', async t => {
  const find = t.mock.method(User, 'findByPk', async () => { throw new Error('unexpected user lookup') })
  for (const input of [{}, { name: 'A' }, { email: 'invalid' }]) {
    await assert.rejects(service.updateUserProfileService('user-1', input), { statusCode: 400 })
  }
  assert.equal(find.mock.callCount(), 0)
  t.mock.method(User, 'findOne', async query => {
    assert.deepEqual(query.where, { email: 'taken@example.com' })
    return { id: 'user-2' }
  })
  await assert.rejects(service.updateUserProfileService('user-1', { email: 'taken@example.com' }), { statusCode: 400 })
})

test('profile update accepts dietary preference alone and returns the updated field', async t => {
  const user = { id: 'user-1', name: 'Asha', email: 'asha@example.com', dietary_pref: null,
    async update(values) { Object.assign(this, values) },
  }
  t.mock.method(User, 'findByPk', async () => user)
  const result = await service.updateUserProfileService('user-1', { dietary_pref: ' Vegan ' })
  assert.equal(user.dietary_pref, 'Vegan')
  assert.equal(result.dietary_pref, 'Vegan')
})

test('date-of-birth validation rejects users younger than 13', async t => {
  const find = t.mock.method(User, 'findByPk', async () => { throw new Error('unexpected user lookup') })
  const underage = new Date()
  underage.setFullYear(underage.getFullYear() - 12)
  assert.equal(service.isAtLeastYearsOld(underage.toISOString().slice(0, 10)), false)
  await assert.rejects(service.updateUserProfileService('user-1', { dob: underage.toISOString().slice(0, 10) }), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 0)
})

test('address creation rejects invalid fields and an address limit before writing', async t => {
  const count = t.mock.method(Address, 'count', async () => 20)
  for (const input of [
    addressData({ line1: '' }), addressData({ pincode: '123' }),
    addressData({ receiversPhone: '123' }), addressData({ latitude: 91 }),
    addressData({ label: 'OTHER', customLabel: '' }),
  ]) {
    await assert.rejects(service.createUserAddressService('user-1', input), { statusCode: 400 })
  }
  assert.equal(count.mock.callCount(), 0)
  await assert.rejects(service.createUserAddressService('user-1', addressData()), { statusCode: 400 })
})

test('first address is created as default inside a transaction', async t => {
  t.mock.method(Address, 'count', async query => {
    assert.deepEqual(query.where, { userId: 'user-1' })
    return 0
  })
  const tx = { id: 'tx-1' }
  t.mock.method(sequelize, 'transaction', async callback => callback(tx))
  const unset = t.mock.method(Address, 'update', async (values, query) => {
    assert.deepEqual(values, { isDefault: false })
    assert.deepEqual(query.where, { userId: 'user-1' })
    assert.equal(query.transaction, tx)
  })
  const create = t.mock.method(Address, 'create', async (values, query) => {
    assert.equal(values.isDefault, true)
    assert.equal(values.line1, '1 Main St')
    assert.equal(values.city, 'Bhopal')
    assert.equal(query.transaction, tx)
    return { id: 'address-1', ...values }
  })
  const result = await service.createUserAddressService('user-1', addressData())
  assert.equal(result.id, 'address-1')
  assert.equal(unset.mock.callCount(), 1)
  assert.equal(create.mock.callCount(), 1)
})

test('address list and single address stay scoped to the user', async t => {
  t.mock.method(Address, 'findAll', async query => {
    assert.deepEqual(query.where, { userId: 'user-1' })
    return [{ id: 'address-1' }]
  })
  assert.equal((await service.getUserAllAddressesService('user-1')).count, 1)
  const find = t.mock.method(Address, 'findOne', async query => {
    assert.deepEqual(query.where, { userId: 'user-1', id: 'address-1' })
    return { id: 'address-1' }
  })
  assert.equal((await service.getSingleAddressService('user-1', 'address-1')).id, 'address-1')
  find.mock.restore()
  t.mock.method(Address, 'findOne', async () => null)
  await assert.rejects(service.getSingleAddressService('user-1', 'address-1'), { statusCode: 404 })
})

test('address update saves a valid new pincode', async t => {
  const update = t.mock.fn(async () => {})
  const reload = t.mock.fn(async () => {})
  t.mock.method(Address, 'findOne', async query => {
    assert.deepEqual(query.where, { userId: 'user-1', id: 'address-1' })
    return { id: 'address-1', update, reload }
  })
  t.mock.method(sequelize, 'transaction', async callback => callback({ id: 'tx-1' }))
  await service.updateUserAddressService('user-1', 'address-1', { pincode: ' 462002 ' })
  assert.deepEqual(update.mock.calls[0].arguments[0], { pincode: '462002' })
  assert.equal(reload.mock.callCount(), 1)
})

test('deleting a default address promotes the newest remaining address', async t => {
  const destroy = t.mock.fn(async () => {})
  const promote = t.mock.fn(async values => { assert.deepEqual(values, { isDefault: true }) })
  let calls = 0
  t.mock.method(Address, 'findOne', async query => {
    calls++
    if (calls === 1) {
      assert.deepEqual(query.where, { userId: 'user-1', id: 'address-1' })
      return { isDefault: true, destroy }
    }
    assert.deepEqual(query.where, { userId: 'user-1' })
    return { update: promote }
  })
  await service.deleteUserAddressService('user-1', 'address-1')
  assert.equal(destroy.mock.callCount(), 1)
  assert.equal(promote.mock.callCount(), 1)
})

test('setting a default address unsets other defaults for that user', async t => {
  const update = t.mock.fn(async () => {})
  t.mock.method(Address, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'address-1', userId: 'user-1' })
    return { isDefault: false, update }
  })
  t.mock.method(sequelize, 'transaction', async callback => callback({ id: 'tx-1' }))
  const unset = t.mock.method(Address, 'update', async (values, query) => {
    assert.deepEqual(values, { isDefault: false })
    assert.deepEqual(query.where, { userId: 'user-1' })
  })
  await service.setDefaultAddressService('user-1', 'address-1')
  assert.equal(unset.mock.callCount(), 1)
  assert.deepEqual(update.mock.calls[0].arguments[0], { isDefault: true })
})

test('order history uses user scope and pagination', async t => {
  t.mock.method(Delivery, 'findAll', async () => [])
  t.mock.method(Order, 'findAndCountAll', async query => {
    assert.deepEqual(query.where, { userId: 'user-1' })
    assert.equal(query.limit, 5)
    assert.equal(query.offset, 5)
    return { count: 12, rows: [{ id: 'order-6' }] }
  })
  t.mock.method(Order, 'findAll', async query => {
    assert.deepEqual(query.where, { id: ['order-6'], userId: 'user-1' })
    assert.deepEqual(query.include[0].include[0].attributes, ['rating', 'review'])
    return [{ id: 'order-6', status: 'PLACED', payments: [{ method: 'COD', status: 'PENDING' }] }]
  })
  const result = await service.getmyOrderService('user-1', { page: '2', limit: '5' })
  assert.equal(result.total, 12)
  assert.deepEqual(result.pagination, { page: 2, limit: 5, totalPage: 3, hasNext: true, hasPrev: true })
})

test('order history exposes a cancellation deadline and hides eligibility after pickup', async t => {
  const placedAt = new Date(Date.now() - 30_000).toISOString()
  const row = { id: 'order-1', status: 'PREPARING', placedAt,
    payments: [{ method: 'COD', status: 'PENDING' }], items: [] }
  t.mock.method(Order, 'findAndCountAll', async () => ({ count: 1, rows: [row] }))
  t.mock.method(Order, 'findAll', async () => [row])
  let deliveryStatus = 'ASSIGNED'
  t.mock.method(Delivery, 'findAll', async () => [{ orderId: row.id, status: deliveryStatus }])
  const accepted = await service.getmyOrderService('user-1')
  assert.equal(accepted.rows[0].canCancel, true)
  assert.equal(new Date(accepted.rows[0].cancelBefore).getTime(), new Date(placedAt).getTime() + 120_000)
  deliveryStatus = 'PICKED_UP'
  const pickedUp = await service.getmyOrderService('user-1')
  assert.equal(pickedUp.rows[0].canCancel, false)
})

test('delete controller reports successful deletion', async t => {
  t.mock.method(Address, 'findOne', async () => ({ isDefault: false, destroy: async () => {} }))
  const res = response()
  await controller.deleteUserAddress({ user: { id: 'user-1' }, params: { addressId: 'address-1' } }, res)
  assert.equal(res.body.message, 'Address deleted successfully')
})
