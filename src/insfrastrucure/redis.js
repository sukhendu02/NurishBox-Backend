import Redis from 'ioredis'

function redisUrl() {
    const value = process.env.REDIS_URL
    if (!value) throw new Error('REDIS_URL is required for notification workers')

    let parsed
    try {
        parsed = new URL(value)
    } catch {
        throw new Error('REDIS_URL must be a valid redis:// or rediss:// URL')
    }
    if (parsed.protocol !== 'redis:' && parsed.protocol !== 'rediss:') {
        throw new Error('REDIS_URL must use redis:// or rediss://')
    }
    return value
}

// API/relay calls should fail promptly if Redis is unavailable. The database
// outbox retains events so a later relay attempt can publish them.
export function createRedisProducerConnection() {
    return new Redis(redisUrl(), {
        lazyConnect: true,
        connectTimeout: 5000,
        enableOfflineQueue: false,
        maxRetriesPerRequest: 1,
    })
}

// BullMQ workers need an independent connection that keeps retrying after a
// Redis outage. BullMQ requires maxRetriesPerRequest: null for worker clients.
export function createRedisWorkerConnection() {
    return new Redis(redisUrl(), {
        lazyConnect: true,
        connectTimeout: 5000,
        maxRetriesPerRequest: null,
    })
}
