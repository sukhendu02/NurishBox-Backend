import assert from 'node:assert/strict'
import { test } from 'node:test'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { default: Kitchen } = await import('../../../src/models/kitchen.js')
const { default: Session } = await import('../../../src/models/session.js')
const { default: LoginHistory } = await import('../../../src/models/loginHistory.js')
const service = await import('../../../src/kitchenModule/kitchenSettings/service/setting.service.js')
const { default: router } = await import('../../../src/kitchenModule/kitchenSettings/route/setting.route.js')

test('settings routes require kitchen authentication', () => {
  for (const [method, path] of [['get', '/'], ['patch', '/'], ['patch', '/accepting-orders'], ['get', '/security']]) {
    const route = router.stack.find(layer => layer.route?.path === path && layer.route.methods[method])?.route
    assert.ok(route)
    assert.equal(route.stack.length, 2)
  }
})

test('settings lookup selects operational fields and rejects missing kitchen', async t => {
  const find = t.mock.method(Kitchen, 'findByPk', async (id, query) => {
    assert.equal(id, 'kitchen-1')
    assert.ok(query.attributes.includes('acceptingOrders'))
    return null
  })
  await assert.rejects(service.getKitchenSettingsService('kitchen-1'), { statusCode: 404 })
  find.mock.restore()
  t.mock.method(Kitchen, 'findByPk', async () => ({ id: 'kitchen-1' }))
  assert.deepEqual(await service.getKitchenSettingsService('kitchen-1'), { id: 'kitchen-1' })
})

test('accepting orders requires a boolean and persists the new state', async t => {
  const find = t.mock.method(Kitchen, 'findByPk', async () => { throw new Error('unexpected query') })
  await assert.rejects(service.updateAcceptingOrdersService('kitchen-1', 'true'), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 0)
  find.mock.restore()
  const kitchen = { id: 'kitchen-1', acceptingOrders: true, async update(values) { Object.assign(this, values) } }
  t.mock.method(Kitchen, 'findByPk', async () => kitchen)
  assert.deepEqual(await service.updateAcceptingOrdersService('kitchen-1', false), { id: 'kitchen-1', acceptingOrders: false })
})

test('accepting orders reports a missing kitchen', async t => {
  t.mock.method(Kitchen, 'findByPk', async () => null)
  await assert.rejects(service.updateAcceptingOrdersService('kitchen-1', true), { statusCode: 404 })
})

test('security info returns active session and limited login history', async t => {
  t.mock.method(Session, 'findOne', async query => {
    assert.deepEqual(query.where, { kitchenUserId: 'user-1', status: 'active' })
    return { id: 'session-1' }
  })
  t.mock.method(LoginHistory, 'findAll', async query => {
    assert.deepEqual(query.where, { kitchenUserId: 'user-1' })
    assert.equal(query.limit, 5)
    return [{ id: 'login-1' }]
  })
  assert.deepEqual(await service.getKitchenSecurityInfoService('user-1', { historyLimit: 5 }), {
    currentSession: { id: 'session-1' }, loginHistory: [{ id: 'login-1' }],
  })
})

test('security history limit rejects invalid and excessive values before querying', async t => {
  const find = t.mock.method(Session, 'findOne', async () => { throw new Error('unexpected session query') })
  for (const historyLimit of [0, -1, 101, 'abc', 1.5]) {
    await assert.rejects(service.getKitchenSecurityInfoService('user-1', { historyLimit }), { statusCode: 400 })
  }
  assert.equal(find.mock.callCount(), 0)
})

test('security info returns null when there is no active session', async t => {
  t.mock.method(Session, 'findOne', async () => null)
  t.mock.method(LoginHistory, 'findAll', async () => [])
  assert.deepEqual(await service.getKitchenSecurityInfoService('user-1'), { currentSession: null, loginHistory: [] })
})

test('basic settings reject unsupported and invalid values before querying', async t => {
  const find = t.mock.method(Kitchen, 'findByPk', async () => { throw new Error('unexpected query') })
  for (const payload of [{ name: 'Other' }, { radiusKm: 0 }, { radiusKm: 25 }, { contactPhone: 123 }, { openTime: '25:00' }]) {
    await assert.rejects(service.updateKitchenBasicSettingsService('kitchen-1', payload), { statusCode: 400 })
  }
  assert.equal(find.mock.callCount(), 0)
})

test('basic settings update only editable fields', async t => {
  const kitchen = { id: 'kitchen-1', contactPhone: '123', radiusKm: 5, openTime: '08:00', closeTime: '22:00',
    async update(values) { Object.assign(this, values) } }
  t.mock.method(Kitchen, 'findByPk', async () => kitchen)
  const result = await service.updateKitchenBasicSettingsService('kitchen-1', { radiusKm: '10', openTime: '09:00', name: 'Ignored' })
  assert.equal(result.radiusKm, 10)
  assert.equal(result.openTime, '09:00')
  assert.equal(kitchen.name, undefined)
})

test('basic settings reject a missing kitchen and accept boundary-valid times', async t => {
  const find = t.mock.method(Kitchen, 'findByPk', async () => null)
  await assert.rejects(service.updateKitchenBasicSettingsService('kitchen-1', { openTime: '00:00' }), { statusCode: 404 })
  find.mock.restore()
  const kitchen = { id: 'kitchen-1', openTime: '08:00', closeTime: '22:00', async update(values) { Object.assign(this, values) } }
  t.mock.method(Kitchen, 'findByPk', async () => kitchen)
  const result = await service.updateKitchenBasicSettingsService('kitchen-1', { openTime: '00:00', closeTime: '23:59:59' })
  assert.equal(result.openTime, '00:00')
  assert.equal(result.closeTime, '23:59:59')
})
