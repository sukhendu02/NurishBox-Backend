import 'dotenv/config'
import test from 'node:test'
import assert from 'node:assert/strict'
import { randomUUID } from 'node:crypto'
import { once } from 'node:events'
import { RateLimiterRedis } from 'rate-limiter-flexible'
import app from '../../../app.js'
import { rateLimitPolicies } from '../../../src/insfrastrucure/rate-limit/rate-limit.policies.js'
import { getRateLimitKey } from '../../../src/insfrastrucure/rate-limit/rate-limit.keys.js'
import { closeRateLimitService } from '../../../src/insfrastrucure/rate-limit/rate-limit.service.js'
import {
  createRedisProducerConnection,
  connectRedisConnection,
  closeRedisConnection,
} from '../../../src/insfrastrucure/redis/index.js'

test('HTTP requests return 429 with Retry-After and 503 during Redis outage', async () => {
  const originalUrl = process.env.REDIS_URL
  const originalSecret = process.env.RATE_LIMIT_KEY_SECRET
  process.env.RATE_LIMIT_KEY_SECRET = `test-${randomUUID()}`

  const phone = `9${randomUUID().replaceAll('-', '').replace(/\D/g, '').padEnd(9, '0').slice(0, 9)}`
  const phonePolicy = rateLimitPolicies.find(policy => policy.name === 'customer-otp-send-phone')
  const ipPolicy = rateLimitPolicies.find(policy => policy.name === 'customer-otp-send')
  const phoneKey = getRateLimitKey({ body: { phone } }, phonePolicy)
  const ipKey = getRateLimitKey({ ip: '127.0.0.1' }, ipPolicy)
  const peer = createRedisProducerConnection()
  let server
  let phoneLimiter
  let ipLimiter

  try {
    await connectRedisConnection(peer)
    phoneLimiter = new RateLimiterRedis({
      storeClient: peer,
      keyPrefix: `api_rate_limit_${phonePolicy.name}`,
      points: phonePolicy.points,
      duration: phonePolicy.duration,
    })
    ipLimiter = new RateLimiterRedis({
      storeClient: peer,
      keyPrefix: `api_rate_limit_${ipPolicy.name}`,
      points: ipPolicy.points,
      duration: ipPolicy.duration,
    })

    // Fill a unique phone counter so the HTTP request stops before OTP code runs.
    for (let attempt = 0; attempt < phonePolicy.points; attempt++) {
      await phoneLimiter.consume(phoneKey)
    }

    server = app.listen(0, '127.0.0.1')
    await once(server, 'listening')
    const baseUrl = `http://127.0.0.1:${server.address().port}`
    const limited = await fetch(`${baseUrl}/api/v1/auth/send-otp`, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ phone }),
    })
    assert.equal(limited.status, 429)
    assert.ok(Number(limited.headers.get('retry-after')) >= 1)
    assert.equal((await limited.json()).error.code, 'RATE_LIMITED')

    closeRateLimitService()
    process.env.REDIS_URL = 'redis://127.0.0.1:1'
    const unavailable = await fetch(`${baseUrl}/api/v1/menu`)
    assert.equal(unavailable.status, 503)
    assert.equal((await unavailable.json()).error.code, 'SERVICE_UNAVAILABLE')

    // The SSE route bypasses Redis and reaches its own authentication guard.
    const sse = await fetch(`${baseUrl}/api/v1/order/track/order-1`)
    assert.equal(sse.status, 401)
  } finally {
    process.env.REDIS_URL = originalUrl
    if (originalSecret === undefined) delete process.env.RATE_LIMIT_KEY_SECRET
    else process.env.RATE_LIMIT_KEY_SECRET = originalSecret
    closeRateLimitService()
    if (peer.status === 'ready') {
      await phoneLimiter?.delete(phoneKey)
      await ipLimiter?.delete(ipKey)
    }
    closeRedisConnection(peer)
    if (server) await new Promise(resolve => server.close(resolve))
  }
})
