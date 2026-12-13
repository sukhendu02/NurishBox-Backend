import Redis from 'ioredis'
import { getRedisConfig } from '../../Config/redis.config.js'

function createConnection(options, role, url) {
  const connection = new Redis(url, options)
  connection.on('error', error => {
    // Do not log the connection URL because it may contain a password.
    console.error(`Redis ${role} connection error:`, error.code ?? error.name)
  })
  return connection
}

// Producers fail promptly so the database outbox can retry later.
export function createRedisProducerConnection() {
  const { url, producerOptions } = getRedisConfig()
  return createConnection(producerOptions, 'producer', url)
}

// BullMQ workers require their own connection and unlimited request retries.
export function createRedisWorkerConnection() {
  const { url, workerOptions } = getRedisConfig()
  return createConnection(workerOptions, 'worker', url)
}

export async function connectRedisConnection(connection) {
  try {
    await connection.connect()
    return connection
  } catch (error) {
    connection.disconnect()
    throw error
  }
}

// Call this after the queue or worker using the connection has closed.
export function closeRedisConnection(connection) {
  connection.disconnect()
}
