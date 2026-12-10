import { Queue, Worker } from 'bullmq'
import { createRedisProducerConnection, createRedisWorkerConnection } from '../../insfrastrucure/redis.js'

export const NOTIFICATION_QUEUE_NAME = 'driver-notifications'
export const OUTBOX_JOB_NAME = 'process-outbox-event'

function concurrency() {
  const value = Number(process.env.NOTIFICATION_WORKER_CONCURRENCY ?? 5)
  if (!Number.isInteger(value) || value < 1 || value > 32) {
    throw new Error('NOTIFICATION_WORKER_CONCURRENCY must be an integer from 1 to 32')
  }
  return value
}

// The producer is intended for the outbox relay, never for an HTTP request's
// order transaction. Only the event ID goes into Redis; PostgreSQL keeps the
// event payload and the durable retry state.
export async function createNotificationQueue(name = NOTIFICATION_QUEUE_NAME) {
  const connection = createRedisProducerConnection()
  try {
    await connection.connect()
    const queue = new Queue(name, {
      connection,
      defaultJobOptions: {
        attempts: 1, // The database attempt record owns retries.
        removeOnComplete: { age: 24 * 60 * 60, count: 10000 },
        removeOnFail: false,
      },
    })
    queue.on('error', error => console.error('Notification queue error:', error.code ?? error.name))
    return {
      queue,
      async close() {
        try {
          await queue.close()
        } finally {
          connection.disconnect()
        }
      },
    }
  } catch (error) {
    connection.disconnect()
    throw error
  }
}

export async function enqueueOutboxEvent(queue, eventId) {
  if (typeof eventId !== 'string' || !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(eventId)) {
    throw new TypeError('eventId must be a UUID')
  }
  // BullMQ job IDs cannot contain colons. Database dedupe remains authoritative
  // after BullMQ's completed-job retention period ends.
  return queue.add(OUTBOX_JOB_NAME, { eventId }, { jobId: eventId.replaceAll('-', '') })
}

// The database-backed processor is added after the outbox migration. The
// callback receives only the event ID and must load/recheck the event itself.
export async function createNotificationWorker(processEvent, name = NOTIFICATION_QUEUE_NAME) {
  if (typeof processEvent !== 'function') throw new TypeError('processEvent must be a function')
  const workerConcurrency = concurrency()
  const connection = createRedisWorkerConnection()
  try {
    await connection.connect()
    const worker = new Worker(name, async job => {
      if (job.name !== OUTBOX_JOB_NAME || typeof job.data?.eventId !== 'string') {
        throw new Error('Invalid notification job')
      }
      return processEvent(job.data.eventId)
    }, { connection, concurrency: workerConcurrency })
    worker.on('error', error => console.error('Notification worker error:', error.code ?? error.name))
    return {
      worker,
      async close() {
        try {
          await worker.close()
        } finally {
          connection.disconnect()
        }
      },
    }
  } catch (error) {
    connection.disconnect()
    throw error
  }
}
