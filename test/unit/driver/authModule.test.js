import assert from 'node:assert/strict'
import { test } from 'node:test'
import bcrypt from 'bcrypt'
import jwt from 'jsonwebtoken'
import { Op } from 'sequelize'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'
process.env.DRIVER_JWT_SECRET = 'driver-auth-test-secret'

const { sequelize } = await import('../../../src/Config/database.js')
const { default: Driver } = await import('../../../src/models/driver.js')
const { default: DriverOtp } = await import('../../../src/models/driverOtp.js')
const { default: Delivery } = await import('../../../src/models/delivery.js')
const service = await import('../../../src/driverModule/auth/service/driverAuth.service.js')
const fcmService = await import('../../../src/driverModule/auth/service/driverFcmToken.service.js')
const controller = await import('../../../src/driverModule/auth/controller/driverAuth.controller.js')
const { default: router } = await import('../../../src/driverModule/auth/route/driverauth.route.js')

const response = () => ({ statusCode: 200, body: null, status(code) { this.statusCode = code; return this }, json(body) { this.body = body; return this } })

test('driver auth routes protect profile, status, and logout', () => {
  for (const [method, path, layers] of [
    ['post', '/send-otp', 1], ['post', '/verify-otp', 1], ['post', '/logout', 2],
    ['get', '/profile', 2], ['patch', '/me/status', 2], ['patch', '/me/fcm-token', 2],
  ]) {
    const route = router.stack.find(layer => layer.route?.path === path && layer.route.methods[method])?.route
    assert.ok(route)
    assert.equal(route.stack.length, layers)
  }
})

test('OTP controller validates Indian mobile numbers before querying', async t => {
  const find = t.mock.method(Driver, 'findOne', async () => { throw new Error('unexpected lookup') })
  for (const mobile of [null, '0123456789', '12345', 'abcdefghij']) {
    await assert.rejects(controller.sendOtptoDriver({ body: { mobile } }, response()), { statusCode: 400 })
  }
  assert.equal(find.mock.callCount(), 0)
})

test('OTP request rejects missing drivers and rate limits repeated sends', async t => {
  const find = t.mock.method(Driver, 'findOne', async query => {
    assert.deepEqual(query.where, { mobile: '9876543210' })
    return null
  })
  await assert.rejects(service.sendOtptoDriverService('9876543210'), { statusCode: 404 })
  find.mock.restore()
  t.mock.method(Driver, 'findOne', async () => ({ id: 'driver-1', status: 'ACTIVE' }))
  t.mock.method(DriverOtp, 'count', async query => {
    assert.equal(query.where.mobile, '9876543210')
    assert.ok(query.where.createdAt[Op.gt] instanceof Date)
    return 10
  })
  const create = t.mock.method(DriverOtp, 'create', async () => { throw new Error('unexpected OTP write') })
  await assert.rejects(service.sendOtptoDriverService('9876543210'), { statusCode: 429 })
  assert.equal(create.mock.callCount(), 0)
})

test('OTP request stores a hash and expiry for an active driver', async t => {
  t.mock.method(Driver, 'findOne', async () => ({ id: 'driver-1', status: 'ACTIVE' }))
  t.mock.method(DriverOtp, 'count', async () => 0)
  const create = t.mock.method(DriverOtp, 'create', async values => {
    assert.equal(values.mobile, '9876543210')
    assert.match(values.otpHash, /^\$2/)
    assert.ok(values.expiresAt > new Date())
  })
  assert.match((await service.sendOtptoDriverService('9876543210')).message, /OTP sent/)
  assert.equal(create.mock.callCount(), 1)
})

test('OTP verification rejects missing input, expired codes, and too many attempts', async t => {
  const find = t.mock.method(DriverOtp, 'findOne', async () => null)
  await assert.rejects(service.verifyDriverOtpService({ mobile: '9876543210', otp: '', deviceId: 'device-1' }), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 0)
  await assert.rejects(service.verifyDriverOtpService({ mobile: '9876543210', otp: '123456', deviceId: 'device-1' }), { statusCode: 404 })
  find.mock.restore()
  t.mock.method(DriverOtp, 'findOne', async () => ({ attempts: 5 }))
  await assert.rejects(service.verifyDriverOtpService({ mobile: '9876543210', otp: '123456', deviceId: 'device-1' }), { statusCode: 429 })
})

test('wrong OTP increments attempts without starting a session', async t => {
  const hash = await bcrypt.hash('123456', 4)
  t.mock.method(DriverOtp, 'findOne', async () => ({ id: 'otp-1', otpHash: hash, attempts: 1 }))
  const update = t.mock.method(DriverOtp, 'update', async (values, query) => {
    assert.deepEqual(values, { attempts: 2 })
    assert.deepEqual(query.where, { id: 'otp-1' })
  })
  const transaction = t.mock.method(sequelize, 'transaction', async () => { throw new Error('unexpected transaction') })
  await assert.rejects(service.verifyDriverOtpService({ mobile: '9876543210', otp: '654321', deviceId: 'device-1' }), { statusCode: 401 })
  assert.equal(update.mock.callCount(), 1)
  assert.equal(transaction.mock.callCount(), 0)
})

test('valid OTP consumes the code and signs the new driver session', async t => {
  const hash = await bcrypt.hash('123456', 4)
  const otpUpdate = t.mock.fn(async () => {})
  t.mock.method(DriverOtp, 'findOne', async () => ({ id: 'otp-1', otpHash: hash, attempts: 0, expiresAt: new Date(Date.now() + 300000), update: otpUpdate }))
  const driver = { id: 'driver-1', status: 'ACTIVE', sessionVersion: 3, fcmToken: null }
  const driverUpdate = t.mock.fn(async values => {
    assert.equal(values.currentDeviceId, 'device-1')
    assert.equal(values.isOnline, false)
    Object.assign(driver, values)
  })
  driver.update = driverUpdate
  t.mock.method(Driver, 'findOne', async () => driver)
  t.mock.method(Driver, 'findByPk', async () => driver)
  t.mock.method(Driver, 'update', async () => [0])
  t.mock.method(sequelize, 'transaction', async callback => callback({ id: 'tx-1', LOCK: { UPDATE: 'UPDATE' } }))
  const result = await service.verifyDriverOtpService({ mobile: '9876543210', otp: '123456', deviceId: 'device-1', fcmToken: 'device-token' })
  assert.equal(jwt.verify(result.token, process.env.DRIVER_JWT_SECRET).sub, 'driver-1')
  assert.equal(jwt.verify(result.token, process.env.DRIVER_JWT_SECRET).sv, 4)
  assert.equal(driver.fcmSessionVersion, 4)
  assert.equal(result.fcmToken, undefined)
  assert.equal(result.driver.fcmToken, undefined)
  assert.equal(otpUpdate.mock.callCount(), 1)
  assert.equal(driverUpdate.mock.callCount(), 1)
})

test('going offline is blocked by active deliveries', async t => {
  t.mock.method(sequelize, 'transaction', async callback => callback({ LOCK: { UPDATE: 'UPDATE' } }))
  t.mock.method(Driver, 'findByPk', async () => ({ id: 'driver-1', status: 'ACTIVE', isOnline: true }))
  t.mock.method(Delivery, 'count', async query => {
    assert.deepEqual(query.where.status[Op.in], ['ASSIGNED', 'PICKED_UP'])
    return 1
  })
  await assert.rejects(service.toggleDriverStatusServer('driver-1', false), {
    statusCode: 409,
    code: 'CONFLICT',
    message: 'Complete your active orders before going offline',
  })
})

test('logout clears device data and invalidates the session version', async t => {
  t.mock.method(sequelize, 'transaction', async callback => callback({ LOCK: { UPDATE: 'UPDATE' } }))
  const update = t.mock.fn(async values => {
    assert.equal(values.currentDeviceId, null)
    assert.equal(values.fcmToken, null)
    assert.equal(values.fcmSessionVersion, null)
    assert.equal(values.isOnline, false)
  })
  t.mock.method(Driver, 'findByPk', async () => ({ id: 'driver-1', sessionVersion: 4, update }))
  t.mock.method(Delivery, 'count', async () => 0)
  assert.match((await service.logoutDriverService('driver-1', 4)).message, /Logged out/)
  assert.equal(update.mock.callCount(), 1)
})

test('FCM token update binds to the current session and transfers ownership', async t => {
  const driver = { id: 'driver-1', status: 'ACTIVE', sessionVersion: 4,
    async update(values) { Object.assign(this, values) } }
  t.mock.method(sequelize, 'transaction', async callback => callback({ LOCK: { UPDATE: 'UPDATE' } }))
  t.mock.method(Driver, 'findByPk', async () => driver)
  const transfer = t.mock.method(Driver, 'update', async () => [1])
  assert.deepEqual(await fcmService.updateDriverFcmTokenService('driver-1', 4, { token: 'device-token' }), { success: true })
  assert.equal(driver.fcmToken, 'device-token')
  assert.equal(driver.fcmSessionVersion, 4)
  assert.equal(transfer.mock.callCount(), 1)
  assert.deepEqual(await fcmService.updateDriverFcmTokenService('driver-1', 4, { token: null }), { success: true })
  assert.equal(driver.fcmToken, null)
  assert.equal(driver.fcmSessionVersion, null)
})

test('FCM token update rejects a stale session after logout or replacement login', async t => {
  t.mock.method(sequelize, 'transaction', async callback => callback({ LOCK: { UPDATE: 'UPDATE' } }))
  t.mock.method(Driver, 'findByPk', async () => ({ id: 'driver-1', status: 'ACTIVE', sessionVersion: 5 }))
  const transfer = t.mock.method(Driver, 'update', async () => { throw new Error('unexpected write') })
  await assert.rejects(fcmService.updateDriverFcmTokenService('driver-1', 4, { token: 'old-token' }), { statusCode: 401 })
  assert.equal(transfer.mock.callCount(), 0)
  await assert.rejects(fcmService.updateDriverFcmTokenService('driver-1', 5, { token: ' ' }), { statusCode: 400 })
})

test('only a token bound to the active driver session can be used for push', () => {
  const driver = { fcmToken: 'device-token', fcmSessionVersion: 4, sessionVersion: 4 }
  assert.equal(fcmService.getCurrentFcmToken(driver), 'device-token')
  driver.sessionVersion = 5
  assert.equal(fcmService.getCurrentFcmToken(driver), null)
})
