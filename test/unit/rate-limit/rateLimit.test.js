import test from 'node:test'
import assert from 'node:assert/strict'
import { getRateLimitPolicies } from '../../../src/insfrastrucure/rate-limit/rate-limit.policies.js'
import { getRateLimitKey } from '../../../src/insfrastrucure/rate-limit/rate-limit.keys.js'
import { createRateLimitMiddleware } from '../../../src/middleware/rate-limit.middleware.js'

process.env.RATE_LIMIT_KEY_SECRET = 'test-only-rate-limit-secret'

test('one route selects its IP and phone policies plus the default', () => {
  assert.deepEqual(
    getRateLimitPolicies({ method: 'POST', originalUrl: '/api/v1/auth/send-otp?x=1' }).map(policy => policy.name),
    ['customer-otp-send', 'customer-otp-send-phone', 'default'],
  )
  assert.deepEqual(
    getRateLimitPolicies({ method: 'GET', originalUrl: '/api/v1/order/123' }).map(policy => policy.name),
    ['default'],
  )
  assert.deepEqual(
    getRateLimitPolicies({ method: 'POST', originalUrl: '/api/v1/webhook' }).map(policy => policy.name),
    ['payment-webhook'],
  )
  assert.deepEqual(
    getRateLimitPolicies({ method: 'GET', originalUrl: '/api/v1/order/track/order-1?token=secret' }),
    [],
  )
})

test('SSE requests bypass Redis consumption', async () => {
  let consumed = false
  const middleware = createRateLimitMiddleware(async () => { consumed = true })
  await middleware(
    { method: 'GET', originalUrl: '/api/v1/order/track/order-1', ip: '192.0.2.10' },
    { set() {} },
    error => { assert.equal(error, undefined) },
  )
  assert.equal(consumed, false)
})

test('keys normalize and hash IP, phone, email, user, driver, and order IDs', () => {
  const req = {
    ip: '192.0.2.10', body: { phone: '+91 98765-43210', email: ' A@EXAMPLE.COM ' },
    user: { id: 'user-1' }, driver: { id: 'driver-1' }, params: { orderId: 'order-1' },
  }
  for (const type of ['ip', 'phone', 'email', 'user', 'driver', 'order']) {
    const key = getRateLimitKey(req, { key: type })
    assert.match(key, /^[0-9a-f]{64}$/)
    assert.equal(key, getRateLimitKey(req, { key: type }))
  }
  assert.equal(
    getRateLimitKey({ body: { phone: '919876543210' } }, { key: 'phone' }),
    getRateLimitKey(req, { key: 'phone' }),
  )
  assert.equal(
    getRateLimitKey({ body: { email: 'a@example.com' } }, { key: 'email' }),
    getRateLimitKey(req, { key: 'email' }),
  )
  assert.equal(getRateLimitKey({ body: { userId: 'spoofed' } }, { key: 'user' }), null)
})

test('allowed requests consume every matching policy and continue', async () => {
  const consumed = []
  let passedError
  const middleware = createRateLimitMiddleware(async (policy, key) => { consumed.push({ policy, key }) })
  await middleware(
    { method: 'POST', originalUrl: '/api/v1/auth/send-otp', ip: '192.0.2.10', body: { phone: '9876543210' } },
    { set() { throw new Error('Unexpected header') } },
    error => { passedError = error },
  )
  assert.deepEqual(consumed.map(item => item.policy.name), ['customer-otp-send', 'customer-otp-send-phone', 'default'])
  assert.notEqual(consumed[0].key, consumed[1].key)
  assert.equal(passedError, undefined)
})

test('missing phone skips only that optional counter', async () => {
  const consumed = []
  const middleware = createRateLimitMiddleware(async policy => { consumed.push(policy.name) })
  await middleware(
    { method: 'POST', originalUrl: '/api/v1/auth/send-otp', ip: '192.0.2.10', body: {} },
    { set() {} },
    error => { assert.equal(error, undefined) },
  )
  assert.deepEqual(consumed, ['customer-otp-send', 'default'])
})

test('exceeded limits return a 429 error and Retry-After', async () => {
  const headers = {}
  const logs = []
  let passedError
  const consumed = []
  const middleware = createRateLimitMiddleware(async policy => {
    consumed.push(policy.name)
    if (policy.name === 'customer-otp-send-phone') {
      throw { msBeforeNext: 1500, remainingPoints: -1 }
    }
  }, { warn: line => logs.push(JSON.parse(line)) })
  await middleware(
    { method: 'POST', originalUrl: '/api/v1/auth/send-otp?email=private@example.com', ip: '192.0.2.10', body: { phone: '9876543210' } },
    { set(name, value) { headers[name] = value } },
    error => { passedError = error },
  )
  assert.equal(headers['Retry-After'], '2')
  assert.equal(passedError.statusCode, 429)
  assert.equal(passedError.code, 'RATE_LIMITED')
  assert.deepEqual(consumed, ['customer-otp-send', 'customer-otp-send-phone'])
  assert.equal(logs[0].event, 'rate_limit_exceeded')
  assert.equal(logs[0].policy, 'customer-otp-send-phone')
  assert.equal(logs[0].route, '/api/v1/auth/send-otp')
  assert.equal(logs[0].retryAfterSeconds, 2)
  assert.ok(!JSON.stringify(logs).includes('9876543210'))
  assert.ok(!JSON.stringify(logs).includes('private@example.com'))
})

test('Redis failures return 503 instead of 429', async () => {
  let passedError
  const logs = []
  const middleware = createRateLimitMiddleware(
    async () => { throw Object.assign(new Error('Redis offline'), { code: 'ECONNREFUSED' }) },
    { error: line => logs.push(JSON.parse(line)) },
  )
  await middleware(
    { method: 'GET', originalUrl: '/api/v1/menu?phone=9876543210', ip: '192.0.2.10' },
    { set() { throw new Error('Unexpected header') } },
    error => { passedError = error },
  )
  assert.equal(passedError.statusCode, 503)
  assert.equal(passedError.code, 'SERVICE_UNAVAILABLE')
  assert.equal(logs[0].event, 'rate_limit_unavailable')
  assert.equal(logs[0].errorType, 'ECONNREFUSED')
  assert.equal(logs[0].route, '/api/v1/*')
  assert.ok(!JSON.stringify(logs).includes('9876543210'))
})
