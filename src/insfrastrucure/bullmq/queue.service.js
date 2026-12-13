import { Queue } from 'bullmq'
import {
  createRedisProducerConnection,
  connectRedisConnection,
  closeRedisConnection,
} from '../redis/index.js'
import { isRegisteredQueue } from './queue.registry.js'
import { QUEUE_JOB_OPTIONS } from './job.options.js'

// Cache the initialization promise so concurrent callers create one Queue.
const queues = new Map()

async function createQueue(name) {
  const connection = createRedisProducerConnection()
  try {
    await connectRedisConnection(connection)
    const queue = new Queue(name, { connection, defaultJobOptions: QUEUE_JOB_OPTIONS[name] })
    queue.on('error', error => console.error('Queue error:', name, error.code ?? error.name))
    return { queue, connection }
  } catch (error) {
    closeRedisConnection(connection)
    throw error
  }
}

export async function getQueue(name) {
  if (!isRegisteredQueue(name)) throw new Error(`Unknown queue: ${name}`)
  if (!queues.has(name)) {
    const pending = createQueue(name).catch(error => {
      queues.delete(name)
      throw error
    })
    queues.set(name, pending)
  }
  return (await queues.get(name)).queue
}

// Feature modules call this instead of constructing BullMQ queues themselves.
export async function addJob(queueName, jobName, data = {}, options = {}) {
  if (typeof jobName !== 'string' || !jobName.trim()) throw new TypeError('jobName is required')
  const queue = await getQueue(queueName)
  return queue.add(jobName, data, options)
}

// Close queues first, then the Redis connections they share with BullMQ.
export async function closeQueues() {
  const pending = [...queues.values()]
  queues.clear()
  const results = await Promise.allSettled(pending)
  await Promise.all(results.filter(result => result.status === 'fulfilled').map(async result => {
    const { queue, connection } = result.value
    try {
      await queue.close()
    } finally {
      closeRedisConnection(connection)
    }
  }))
}
