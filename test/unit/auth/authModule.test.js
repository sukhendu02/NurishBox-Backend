import assert from 'node:assert/strict'
import { test } from 'node:test'
import bcrypt from 'bcrypt'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'
process.env.NODE_ENV = 'development'
process.env.JWT_ACCESS_SECRET = 'auth-module-test-secret'
process.env.OTP_RESEND_INTERVAL = '60'
process.env.OTP_EXPIRATION_TIME_IN_MINS = '3'
process.env.OTP_MAX_ATTEMPTS = '3'

const { OTP } = await import('../../../src/modules/auth/Models/otp.js')
const { User } = await import('../../../src/modules/auth/Models/user.js')
const { default: RefreshToken } = await import('../../../src/modules/auth/Models/refreshTokenModel.js')
const auth = await import('../../../src/modules/auth/Service/authService.js')
const tokens = await import('../../../src/utils/token.js')
const { default: router } = await import('../../../src/modules/auth/Route/authRoute.js')
const { authenticate } = await import('../../../src/middleware/authenticate.js')
const { verifyTempToken } = await import('../../../src/middleware/verifyTemptoken.js')

test('auth router exposes all expected endpoints with guards', () => {
  const routes = Object.fromEntries(router.stack.filter((layer) => layer.route).map((layer) => [layer.route.path, layer.route]))
  for (const path of ['/send-otp', '/verify-otp', '/register-user', '/refresh-token', '/logout', '/logout-all', '/protected', '/verify-email']) {
    assert.ok(routes[path], `${path} route missing`)
  }
  assert.equal(routes['/register-user'].stack.length, 2)
  assert.equal(routes['/logout'].stack.length, 2)
  assert.equal(routes['/logout-all'].stack.length, 2)
})

test('OTP request validates phone and enforces resend interval', async (t) => {
  await assert.rejects(auth.otpService('123'), { code: 'BAD_REQUEST' })
  t.mock.method(OTP, 'findOne', async () => ({ createdAt: new Date() }))
  await assert.rejects(auth.otpService('9876543210'), { code: 'BAD_REQUEST' })
})

test('OTP request stores a hash and expiry for a valid phone', async (t) => {
  const log = t.mock.method(console, 'log', () => {})
  t.mock.method(OTP, 'findOne', async () => null)
  const destroy = t.mock.method(OTP, 'destroy', async () => 0)
  const create = t.mock.method(OTP, 'create', async (data) => ({ id: 'otp-1', ...data }))
  const queued = []
  const result = await auth.otpService('9876543210', async (record, code) => queued.push({ record, code }))
  assert.match(result.otp, /^\d{6}$/)
  assert.equal(result.message, 'OTP delivery queued')
  assert.equal(queued[0].record.id, 'otp-1')
  assert.equal(queued[0].code, result.otp)
  assert.equal(destroy.mock.callCount(), 1)
  assert.equal(create.mock.calls[0].arguments[0].phone, '9876543210')
  assert.notEqual(create.mock.calls[0].arguments[0].otp, result.otp)
  assert.ok(await bcrypt.compare(result.otp, create.mock.calls[0].arguments[0].otp))
  assert.ok(create.mock.calls[0].arguments[0].expires_at > new Date())
  assert.equal(log.mock.calls[0].arguments[0], `Development OTP for ****3210: ${result.otp}`)
})

test('OTP request removes the new code and reports an error when queueing fails', async (t) => {
  t.mock.method(OTP, 'findOne', async () => null)
  t.mock.method(OTP, 'create', async data => ({ id: 'otp-2', ...data }))
  const destroy = t.mock.method(OTP, 'destroy', async () => 1)
  await assert.rejects(
    auth.otpService('9876543210', async () => { throw new Error('Redis unavailable') }),
    { code: 'SERVICE_UNAVAILABLE' },
  )
  assert.deepEqual(destroy.mock.calls[0].arguments[0].where, { id: 'otp-2' })
})

test('OTP verification rejects missing, used, blocked, and expired codes', async (t) => {
  await assert.rejects(auth.verifyOTPService('', '', {}, null), { code: 'BAD_REQUEST' })
  let record = null
  t.mock.method(OTP, 'findOne', async () => record)
  await assert.rejects(auth.verifyOTPService('9876543210', '123456', {}, null), { code: 'NOT_FOUND' })
  record = { isUsed: true }
  await assert.rejects(auth.verifyOTPService('9876543210', '123456', {}, null), { code: 'BAD_REQUEST' })
  record = { isBlocked: true }
  await assert.rejects(auth.verifyOTPService('9876543210', '123456', {}, null), { code: 'BAD_REQUEST' })
  record = { expires_at: new Date(0) }
  const destroy = t.mock.method(OTP, 'destroy', async () => 1)
  await assert.rejects(auth.verifyOTPService('9876543210', '123456', {}, null), { code: 'BAD_REQUEST' })
  assert.equal(destroy.mock.callCount(), 1)
})

test('wrong OTP increments attempts and blocks at the configured limit', async (t) => {
  const record = {
    otp: await bcrypt.hash('123456', 4), attempts: 2,
    expires_at: new Date(Date.now() + 60_000), isUsed: false, isBlocked: false,
    async save() {},
  }
  const save = t.mock.method(record, 'save', async () => {})
  t.mock.method(OTP, 'findOne', async () => record)
  await assert.rejects(auth.verifyOTPService('9876543210', '000000', {}, null), { code: 'BAD_REQUEST' })
  assert.equal(record.attempts, 3)
  assert.equal(record.isBlocked, true)
  assert.equal(save.mock.callCount(), 1)
})

test('valid OTP sends a new user to onboarding', async (t) => {
  const record = {
    otp: await bcrypt.hash('123456', 4), attempts: 0,
    expires_at: new Date(Date.now() + 60_000), isUsed: false, isBlocked: false,
    async update(values) { this.isUsed = values.isUsed },
  }
  t.mock.method(OTP, 'findOne', async () => record)
  t.mock.method(User, 'findOne', async () => null)
  const result = await auth.verifyOTPService('9876543210', '123456', {}, null)
  assert.equal(record.isUsed, true)
  assert.equal(result.isNewUser, true)
  assert.equal(tokens.verifyAccessToken(result.tempToken).purpose, 'onboarding')
})

test('valid OTP logs in an existing user and persists a refresh token', async (t) => {
  const record = {
    otp: await bcrypt.hash('123456', 4), attempts: 0,
    expires_at: new Date(Date.now() + 60_000), isUsed: false, isBlocked: false,
    async update() {},
  }
  const user = { id: 'user-1', phone: '9876543210', name: 'Asha', email: null, role: 'CUSTOMER' }
  t.mock.method(OTP, 'findOne', async () => record)
  t.mock.method(User, 'findOne', async () => user)
  const create = t.mock.method(RefreshToken, 'create', async () => {})
  const result = await auth.verifyOTPService(user.phone, '123456', { ipAddress: '127.0.0.1' }, null)
  assert.equal(result.isNewUser, false)
  assert.equal(result.user.id, user.id)
  assert.equal(tokens.verifyAccessToken(result.accessToken).id, user.id)
  assert.equal(result.refreshToken.length, 128)
  assert.equal(create.mock.calls[0].arguments[0].userId, user.id)
})

test('registration validates input and creates a user with tokens', async (t) => {
  await assert.rejects(auth.userRegistrationService('9876543210', { name: 'A', email: null }, {}, null), { code: 'BAD_REQUEST' })
  await assert.rejects(auth.userRegistrationService('9876543210', { name: 'Asha', email: 'bad' }, {}, null), { code: 'BAD_REQUEST' })
  t.mock.method(User, 'findOne', async () => null)
  const createUser = t.mock.method(User, 'create', async (data) => ({ id: 'user-2', ...data }))
  t.mock.method(RefreshToken, 'create', async () => {})
  t.mock.method(console, 'log', () => {})
  const result = await auth.userRegistrationService('9876543210', { name: ' Asha ', email: 'ASHA@example.com' }, {}, null)
  assert.equal(createUser.mock.calls[0].arguments[0].name, 'Asha')
  assert.equal(result.user.email, 'asha@example.com')
  assert.equal(result.user.role, 'CUSTOMER')
  assert.equal(tokens.verifyAccessToken(result.accessToken).id, 'user-2')
  assert.equal(result.refreshToken.length, 128)
})

test('refresh rotation revokes old token and rejects revoked tokens', async (t) => {
  const existing = {
    userId: 'user-1', isRevoked: false, expiresAt: new Date(Date.now() + 60_000),
    async update(values) { this.isRevoked = values.isRevoked },
  }
  t.mock.method(RefreshToken, 'findOne', async () => existing)
  const create = t.mock.method(RefreshToken, 'create', async () => {})
  t.mock.method(User, 'findByPk', async () => ({ id: 'user-1', phone: '9876543210', role: 'CUSTOMER', isActive: true }))
  const result = await auth.refreshTokenService('old-token', { userAgent: 'test' })
  assert.equal(existing.isRevoked, true)
  assert.equal(result.refreshToken.length, 128)
  assert.equal(create.mock.callCount(), 1)
  await assert.rejects(auth.refreshTokenService('old-token', {}), { code: 'UNAUTHORIZED' })
})

test('refresh rejects missing and expired tokens and deactivated users', async (t) => {
  await assert.rejects(auth.refreshTokenService(null, {}), { code: 'BAD_REQUEST' })
  let record = { userId: 'user-1', isRevoked: false, expiresAt: new Date(0) }
  t.mock.method(RefreshToken, 'findOne', async () => record)
  await assert.rejects(auth.refreshTokenService('expired', {}), { code: 'UNAUTHORIZED' })
  record = {
    userId: 'user-1', isRevoked: false, expiresAt: new Date(Date.now() + 60_000),
    async update() {},
  }
  t.mock.method(RefreshToken, 'create', async () => {})
  t.mock.method(User, 'findByPk', async () => ({ id: 'user-1', isActive: false }))
  await assert.rejects(auth.refreshTokenService('valid', {}), { code: 'UNAUTHORIZED' })
})

test('access and onboarding guards accept their intended tokens', async (t) => {
  const user = { id: 'user-1', phone: '9876543210', role: 'CUSTOMER' }
  t.mock.method(User, 'findByPk', async (id) => {
    assert.equal(id, user.id)
    return user
  })
  const accessReq = { headers: { authorization: `Bearer ${tokens.generateAccessToken(user)}` } }
  let accessNext = false
  await authenticate(accessReq, {}, () => { accessNext = true })
  assert.equal(accessNext, true)
  assert.equal(accessReq.user, user)

  const onboardingReq = { headers: { authorization: `Bearer ${tokens.generateTempToken(user.phone)}` } }
  let onboardingNext = false
  verifyTempToken(onboardingReq, {}, () => { onboardingNext = true })
  assert.equal(onboardingNext, true)
  assert.equal(onboardingReq.phone, user.phone)
})

test('access and onboarding guards reject missing or wrong token types', async () => {
  await assert.rejects(authenticate({ headers: {} }, {}, () => {}), { code: 'UNAUTHORIZED' })
  assert.throws(() => verifyTempToken({ headers: {} }, {}, () => {}), { code: 'UNAUTHORIZED' })
  const accessToken = tokens.generateAccessToken({ id: 'user-1', phone: '9876543210', role: 'CUSTOMER' })
  assert.throws(() => verifyTempToken({ headers: { authorization: `Bearer ${accessToken}` } }, {}, () => {}), { code: 'FORBIDDEN' })
  assert.throws(() => tokens.verifyAccessToken('invalid'), { code: 'UNAUTHORIZED' })
})

test('logout and logout-all revoke stored refresh tokens', async (t) => {
  t.mock.method(console, 'log', () => {})
  let revoked = false
  t.mock.method(RefreshToken, 'findOne', async () => ({ async update(values) { revoked = values.isRevoked } }))
  const update = t.mock.method(RefreshToken, 'update', async () => [2])
  assert.equal((await auth.logoutService('token')).message, 'Logged out successfully')
  assert.equal(revoked, true)
  assert.equal((await auth.logoutAllService('user-1')).message, 'Logged out from all devices')
  assert.deepEqual(update.mock.calls[0].arguments[1].where, { userId: 'user-1' })
})
