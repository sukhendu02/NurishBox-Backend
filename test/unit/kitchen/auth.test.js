import assert from 'node:assert/strict'
import { test } from 'node:test'
import bcrypt from 'bcrypt'
import jwt from 'jsonwebtoken'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'
process.env.JWT_ACCESS_SECRET = 'kitchen-auth-test-secret'

const { default: Kitchen } = await import('../../../src/models/kitchen.js')
const { default: KitchenUser } = await import('../../../src/models/kitchenUser.js')
const { default: Session } = await import('../../../src/models/session.js')
const { default: LoginHistory } = await import('../../../src/models/loginHistory.js')
const service = await import('../../../src/kitchenModule/kitchenAuth/service/auth.service.js')
const controller = await import('../../../src/kitchenModule/kitchenAuth/controller/auth.controller.js')
const { default: router } = await import('../../../src/kitchenModule/kitchenAuth/routes/auth.route.js')
const { kitchenAuth, assertKitchenOwnership } = await import('../../../src/middleware/kitchenAuth.js')

const res = () => ({ statusCode: 200, body: null, status(code) { this.statusCode = code; return this }, json(body) { this.body = body; return this } })
const login = () => service.kitchenLoginService('K-1', 'secret', 'device-1', 'Tablet', false, '127.0.0.1', null)

test('auth routes expose login, refresh, logout, and registration', () => {
  for (const [path, layers] of [['/register', 1], ['/login', 1], ['/refresh', 1], ['/logout', 2]]) {
    const route = router.stack.find(layer => layer.route?.path === path)?.route
    assert.ok(route)
    assert.equal(route.stack.length, layers)
  }
})

test('unimplemented registration fails explicitly without creating a kitchen user', async t => {
  const create = t.mock.method(KitchenUser, 'create', async () => { throw new Error('unexpected user creation') })
  await assert.rejects(controller.kitchenRegister({ body: { kitchen_id: 'kitchen-1', password: 'secret' } }, res()), { statusCode: 501 })
  assert.equal(create.mock.callCount(), 0)
})

test('auth middleware uses verified database identity and enforces kitchen ownership', async t => {
  const token = jwt.sign({ sub: 'user-1', kitchenId: 'untrusted' }, process.env.JWT_ACCESS_SECRET)
  t.mock.method(KitchenUser, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'user-1', isActive: true })
    return { id: 'user-1', kitchenId: 'kitchen-1', role: 'MANAGER' }
  })
  const req = { headers: { authorization: `Bearer ${token}` } }
  let nextCalled = false
  await kitchenAuth(req, res(), () => { nextCalled = true })
  assert.equal(nextCalled, true)
  assert.equal(req.kitchenAuth.kitchenId, 'kitchen-1')
  assert.doesNotThrow(() => assertKitchenOwnership('kitchen-1', 'kitchen-1'))
  assert.throws(() => assertKitchenOwnership('other', 'kitchen-1'), { statusCode: 403 })
})

test('login records unknown kitchen codes without checking a password', async t => {
  t.mock.method(Kitchen, 'findOne', async () => null)
  const history = t.mock.method(LoginHistory, 'create', async values => { assert.equal(values.failureReason, 'unknown_code') })
  const user = t.mock.method(KitchenUser, 'findOne', async () => { throw new Error('unexpected user query') })
  await assert.rejects(login(), { statusCode: 400 })
  assert.equal(history.mock.callCount(), 1)
  assert.equal(user.mock.callCount(), 0)
})

test('login records an inactive or missing kitchen user as an unknown credential', async t => {
  t.mock.method(Kitchen, 'findOne', async () => ({ id: 'kitchen-1' }))
  t.mock.method(KitchenUser, 'findOne', async query => {
    assert.deepEqual(query.where, { kitchenId: 'kitchen-1', isActive: true })
    return null
  })
  const history = t.mock.method(LoginHistory, 'create', async values => { assert.equal(values.failureReason, 'unknown_code') })
  await assert.rejects(login(), { statusCode: 400 })
  assert.equal(history.mock.callCount(), 1)
})

test('auth middleware rejects missing, malformed, and disabled kitchen identities', async t => {
  const find = t.mock.method(KitchenUser, 'findOne', async () => { throw new Error('unexpected user query') })
  await assert.rejects(kitchenAuth({ headers: {} }, res(), assert.fail), { statusCode: 401 })
  await assert.rejects(kitchenAuth({ headers: { authorization: 'Bearer bad' } }, res(), assert.fail), { statusCode: 401 })
  assert.equal(find.mock.callCount(), 0)
  find.mock.restore()
  t.mock.method(KitchenUser, 'findOne', async () => null)
  const token = jwt.sign({ sub: 'user-1' }, process.env.JWT_ACCESS_SECRET)
  await assert.rejects(kitchenAuth({ headers: { authorization: `Bearer ${token}` } }, res(), assert.fail), { statusCode: 403 })
})

test('login rejects a wrong password and records the failed attempt', async t => {
  t.mock.method(Kitchen, 'findOne', async () => ({ id: 'kitchen-1' }))
  t.mock.method(KitchenUser, 'findOne', async () => ({ id: 'user-1', passwordHash: await bcrypt.hash('correct', 4) }))
  const history = t.mock.method(LoginHistory, 'create', async values => { assert.equal(values.failureReason, 'invalid_password') })
  await assert.rejects(login(), { statusCode: 400 })
  assert.equal(history.mock.callCount(), 1)
})

test('successful login creates a hashed refresh session and access token', async t => {
  t.mock.method(Kitchen, 'findOne', async () => ({ id: 'kitchen-1' }))
  const update = t.mock.fn(async () => {})
  t.mock.method(KitchenUser, 'findOne', async () => ({ id: 'user-1', kitchenId: 'kitchen-1', role: 'MANAGER', passwordHash: await bcrypt.hash('secret', 4), update }))
  t.mock.method(Session, 'findOne', async () => null)
  const create = t.mock.method(Session, 'create', async values => {
    assert.equal(values.status, 'active')
    assert.match(values.refreshTokenHash, /^[a-f0-9]{64}$/)
    return { id: 'session-1' }
  })
  t.mock.method(LoginHistory, 'create', async values => { assert.equal(values.success, true) })
  const result = await login()
  assert.equal(jwt.verify(result.accessToken, process.env.JWT_ACCESS_SECRET).kitchenId, 'kitchen-1')
  assert.notEqual(result.refreshToken, create.mock.calls[0].arguments[0].refreshTokenHash)
  assert.equal(update.mock.callCount(), 1)
})

test('login asks before replacing an existing session', async t => {
  t.mock.method(Kitchen, 'findOne', async () => ({ id: 'kitchen-1' }))
  t.mock.method(KitchenUser, 'findOne', async () => ({ id: 'user-1', kitchenId: 'kitchen-1', role: 'MANAGER', passwordHash: await bcrypt.hash('secret', 4) }))
  const old = { id: 'session-old', deviceLabel: 'Old tablet', issuedAt: new Date('2026-01-01'), update: t.mock.fn(async () => {}) }
  t.mock.method(Session, 'findOne', async () => old)
  const create = t.mock.method(Session, 'create', async () => { throw new Error('unexpected session creation') })
  const result = await login()
  assert.equal(result.conflict, true)
  assert.equal(result.activeSession.deviceLabel, 'Old tablet')
  assert.equal(old.update.mock.callCount(), 0)
  assert.equal(create.mock.callCount(), 0)
})

test('confirmed login revokes the old session, records its end, and notifies it', async t => {
  t.mock.method(Kitchen, 'findOne', async () => ({ id: 'kitchen-1' }))
  t.mock.method(KitchenUser, 'findOne', async () => ({ id: 'user-1', kitchenId: 'kitchen-1', role: 'MANAGER', passwordHash: await bcrypt.hash('secret', 4), update: async () => {} }))
  const oldUpdate = t.mock.fn(async values => { assert.equal(values.revokedReason, 'kicked_by_new_login') })
  t.mock.method(Session, 'findOne', async () => ({ id: 'session-old', update: oldUpdate }))
  t.mock.method(Session, 'create', async () => ({ id: 'session-new' }))
  const historyUpdate = t.mock.method(LoginHistory, 'update', async (values, query) => {
    assert.equal(values.sessionEndReason, 'kicked_by_new_login')
    assert.deepEqual(query.where, { sessionId: 'session-old' })
  })
  t.mock.method(LoginHistory, 'create', async () => {})
  let notified = false
  const io = { to(room) { assert.equal(room, 'session:session-old'); return { emit(event) { assert.equal(event, 'force_logout'); notified = true } } } }
  const result = await service.kitchenLoginService('K-1', 'secret', 'device-2', 'New tablet', true, '127.0.0.1', null, io)
  assert.ok(result.accessToken)
  assert.equal(oldUpdate.mock.callCount(), 1)
  assert.equal(historyUpdate.mock.callCount(), 1)
  assert.equal(notified, true)
})

test('refresh rejects missing and expired sessions', async t => {
  const find = t.mock.method(Session, 'findOne', async () => null)
  await assert.rejects(service.kitchenRefreshService(null), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 0)
  await assert.rejects(service.kitchenRefreshService('token'), { statusCode: 400 })
  find.mock.restore()
  const update = t.mock.fn(async values => { assert.equal(values.status, 'revoked') })
  t.mock.method(Session, 'findOne', async () => ({ expiresAt: new Date(0), update }))
  await assert.rejects(service.kitchenRefreshService('token'), { statusCode: 400 })
  assert.equal(update.mock.callCount(), 1)
})

test('valid refresh token returns a new access token for the active kitchen user', async t => {
  const update = t.mock.fn(async values => { assert.ok(values.lastActiveAt instanceof Date) })
  t.mock.method(Session, 'findOne', async query => {
    assert.equal(query.where.status, 'active')
    assert.match(query.where.refreshTokenHash, /^[a-f0-9]{64}$/)
    return { kitchenUserId: 'user-1', expiresAt: new Date(Date.now() + 60000), update }
  })
  t.mock.method(KitchenUser, 'findOne', async () => ({ id: 'user-1', kitchenId: 'kitchen-1', role: 'MANAGER' }))
  t.mock.method(Kitchen, 'findByPk', async () => ({ kitchenCode: 'K-1' }))
  const result = await service.kitchenRefreshService('refresh-token')
  assert.equal(jwt.verify(result.accessToken, process.env.JWT_ACCESS_SECRET).sub, 'user-1')
  assert.equal(result.kitchen.kitchenCode, 'K-1')
  assert.equal(update.mock.callCount(), 1)
})

test('refresh rejects sessions for disabled kitchen users', async t => {
  t.mock.method(Session, 'findOne', async () => ({ kitchenUserId: 'user-1', expiresAt: new Date(Date.now() + 60000) }))
  t.mock.method(KitchenUser, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'user-1', isActive: true })
    return null
  })
  await assert.rejects(service.kitchenRefreshService('token'), { statusCode: 400 })
})

test('login controller returns conflict response for a second device', async t => {
  t.mock.method(Kitchen, 'findOne', async () => ({ id: 'kitchen-1' }))
  t.mock.method(KitchenUser, 'findOne', async () => ({ id: 'user-1', kitchenId: 'kitchen-1', role: 'MANAGER', passwordHash: await bcrypt.hash('secret', 4) }))
  t.mock.method(Session, 'findOne', async () => ({ id: 'session-old', deviceLabel: 'Old tablet' }))
  const result = res()
  await controller.kitchenLogin({ body: { kitchenCode: 'K-1', password: 'secret', deviceId: 'device-2' }, ip: '127.0.0.1', app: { get: () => null } }, result)
  assert.equal(result.statusCode, 409)
  assert.equal(result.body.activeSession.deviceLabel, 'Old tablet')
})

test('login controller returns tokens for a valid first login', async t => {
  t.mock.method(Kitchen, 'findOne', async () => ({ id: 'kitchen-1' }))
  t.mock.method(KitchenUser, 'findOne', async () => ({ id: 'user-1', kitchenId: 'kitchen-1', role: 'MANAGER', passwordHash: await bcrypt.hash('secret', 4), update: async () => {} }))
  t.mock.method(Session, 'findOne', async () => null)
  t.mock.method(Session, 'create', async () => ({ id: 'session-1' }))
  t.mock.method(LoginHistory, 'create', async () => {})
  const result = res()
  await controller.kitchenLogin({ body: { kitchenCode: 'K-1', password: 'secret', deviceId: 'device-1' }, ip: '127.0.0.1', app: { get: () => null } }, result)
  assert.equal(result.statusCode, 200)
  assert.ok(result.body.accessToken)
  assert.ok(result.body.refreshToken)
})

test('logout rejects missing sessions and revokes active ones', async t => {
  const find = t.mock.method(Session, 'findOne', async () => null)
  await assert.rejects(service.kitchenLogoutService('user-1'), { statusCode: 400 })
  find.mock.restore()
  const update = t.mock.fn(async values => { assert.equal(values.status, 'revoked') })
  t.mock.method(Session, 'findOne', async () => ({ id: 'session-1', update }))
  const history = t.mock.method(LoginHistory, 'update', async (values, query) => {
    assert.equal(values.sessionEndReason, 'logout')
    assert.deepEqual(query.where, { sessionId: 'session-1' })
  })
  assert.deepEqual(await service.kitchenLogoutService('user-1'), { loggedOut: true })
  assert.equal(update.mock.callCount(), 1)
  assert.equal(history.mock.callCount(), 1)
})

test('profile lookup excludes secrets and rejects missing kitchen users', async t => {
  const find = t.mock.method(KitchenUser, 'findOne', async query => {
    assert.ok(!query.attributes.includes('passwordHash'))
    return null
  })
  await assert.rejects(service.getKitchenProfileService('user-1'), { statusCode: 400 })
  find.mock.restore()
  t.mock.method(KitchenUser, 'findOne', async () => ({ id: 'user-1' }))
  assert.deepEqual(await service.getKitchenProfileService('user-1'), { id: 'user-1' })
})
