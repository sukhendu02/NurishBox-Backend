import { RateLimiterRedis } from 'rate-limiter-flexible'
import {
  createRedisProducerConnection,
  connectRedisConnection,
  closeRedisConnection,
} from '../redis/index.js'

let client
let connectionPromise
const limiters = new Map()

// Share one Redis connection and one limiter instance per policy in this process.
async function getClient() {
  if (connectionPromise) return connectionPromise
  // ioredis reconnects an established client itself. Commands fail promptly
  // while it is offline because the shared producer disables its offline queue.
  if (client && client.status !== 'end' && client.status !== 'wait') return client

  if (client) closeRedisConnection(client)

  client = createRedisProducerConnection()
  const connectingClient = client
  connectionPromise = connectRedisConnection(connectingClient)
    .catch(error => {
      if (client === connectingClient) {
        client = undefined
        limiters.clear()
      }
      throw error
    })
    .finally(() => { connectionPromise = undefined })
  return connectionPromise
}

export async function consumeRateLimit(policy, key) {
  const redis = await getClient()
  let limiter = limiters.get(policy.name)
  if (!limiter) {
    limiter = new RateLimiterRedis({
      storeClient: redis,
      keyPrefix: `api_rate_limit_${policy.name}`,
      points: policy.points,
      duration: policy.duration,
    })
    limiters.set(policy.name, limiter)
  }
  return limiter.consume(key)
}

// Call during graceful shutdown, after the HTTP server stops accepting requests.
export function closeRateLimitService() {
  if (client) closeRedisConnection(client)
  client = undefined
  connectionPromise = undefined
  limiters.clear()
}
