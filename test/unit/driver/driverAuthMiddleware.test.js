import assert from 'node:assert/strict'
import { test } from 'node:test'
import jwt from 'jsonwebtoken'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'
process.env.DRIVER_JWT_SECRET = 'driver-middleware-test-secret'

const { default: Driver } = await import('../../../src/models/driver.js')
const { driverAuth, requireActive } = await import('../../../src/middleware/driverAuth.js')
const response = () => ({ statusCode: 200, body: null, status(code) { this.statusCode = code; return this }, json(body) { this.body = body; return this } })
const token = (sv = 2) => jwt.sign({ sub: 'driver-1', sv }, process.env.DRIVER_JWT_SECRET)

test('driver middleware rejects missing and invalid tokens before querying', async t => {
  const find = t.mock.method(Driver, 'findByPk', async () => { throw new Error('unexpected driver query') })
  for (const authorization of ['', 'Bearer invalid']) {
    const res = response()
    await driverAuth({ headers: { authorization } }, res, assert.fail)
    assert.equal(res.statusCode, 401)
  }
  assert.equal(find.mock.callCount(), 0)
})

test('driver middleware rejects a stale session or blocked account', async t => {
  const find = t.mock.method(Driver, 'findByPk', async () => ({ sessionVersion: 3, status: 'ACTIVE' }))
  const stale = response()
  await driverAuth({ headers: { authorization: `Bearer ${token()}` } }, stale, assert.fail)
  assert.equal(stale.body.code, 'SESSION_EXPIRED')
  find.mock.restore()
  t.mock.method(Driver, 'findByPk', async () => ({ sessionVersion: 2, status: 'SUSPENDED' }))
  const blocked = response()
  await driverAuth({ headers: { authorization: `Bearer ${token()}` } }, blocked, assert.fail)
  assert.equal(blocked.statusCode, 403)
})

test('driver middleware attaches a valid driver and active guard enforces verification', async t => {
  const driver = { id: 'driver-1', sessionVersion: 2, status: 'ACTIVE' }
  t.mock.method(Driver, 'findByPk', async id => { assert.equal(id, 'driver-1'); return driver })
  const req = { headers: { authorization: `Bearer ${token()}` } }
  let called = false
  await driverAuth(req, response(), () => { called = true })
  assert.equal(called, true)
  assert.equal(req.driver, driver)
  let activeCalled = false
  requireActive(req, response(), () => { activeCalled = true })
  assert.equal(activeCalled, true)
  const inactive = response()
  requireActive({ driver: { status: 'PENDING' } }, inactive, assert.fail)
  assert.equal(inactive.statusCode, 403)
})
