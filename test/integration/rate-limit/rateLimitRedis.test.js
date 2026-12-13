import 'dotenv/config'
import test from 'node:test'
import assert from 'node:assert/strict'
import { randomUUID } from 'node:crypto'
import { RateLimiterRedis } from 'rate-limiter-flexible'
import {
  createRedisProducerConnection,
  connectRedisConnection,
  closeRedisConnection,
} from '../../../src/insfrastrucure/redis/index.js'
import {
  consumeRateLimit,
  closeRateLimitService,
} from '../../../src/insfrastrucure/rate-limit/rate-limit.service.js'
import { rateLimitMiddleware } from '../../../src/middleware/rate-limit.middleware.js'

// Both limiter instances share Redis, as two API processes would. A unique
// policy name and key keep this test away from application counters.
test('concurrent clients enforce one shared Redis limit', async () => {
  const policy = { name: `integration-${randomUUID()}`, points: 5, duration: 60 }
  const key = randomUUID()
  const peerConnection = createRedisProducerConnection()
  try {
    await connectRedisConnection(peerConnection)
    const peerLimiter = new RateLimiterRedis({
      storeClient: peerConnection,
      keyPrefix: `api_rate_limit_${policy.name}`,
      points: policy.points,
      duration: policy.duration,
    })

    const attempts = await Promise.allSettled(Array.from({ length: 30 }, (_, index) =>
      index % 2 === 0 ? consumeRateLimit(policy, key) : peerLimiter.consume(key)
    ))
    const allowed = attempts.filter(result => result.status === 'fulfilled')
    const blocked = attempts.filter(result => result.status === 'rejected')

    assert.equal(allowed.length, policy.points)
    assert.equal(blocked.length, 30 - policy.points)
    assert.ok(blocked.every(result => Number.isFinite(result.reason?.msBeforeNext)))

    await peerLimiter.delete(key)
  } finally {
    closeRateLimitService()
    closeRedisConnection(peerConnection)
  }
})

// Point only this test at an unused local port. It verifies a failed connect
// does not leave the service stuck when the real Redis URL is restored.
test('the service rejects Redis outages and reconnects afterward', async () => {
  const originalUrl = process.env.REDIS_URL
  const policy = { name: `outage-${randomUUID()}`, points: 1, duration: 10 }
  const key = randomUUID()
  closeRateLimitService()
  try {
    process.env.REDIS_URL = 'redis://127.0.0.1:1'
    let outageError
    await rateLimitMiddleware(
      { method: 'GET', originalUrl: '/api/v1/menu', ip: '192.0.2.10' },
      { set() {} },
      error => { outageError = error },
    )
    assert.equal(outageError?.statusCode, 503)

    process.env.REDIS_URL = originalUrl
    const result = await consumeRateLimit(policy, key)
    assert.equal(result.remainingPoints, 0)
  } finally {
    process.env.REDIS_URL = originalUrl
    closeRateLimitService()
  }
})
