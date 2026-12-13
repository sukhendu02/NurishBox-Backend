import { Worker } from 'bullmq'
import {
  createRedisWorkerConnection,
  connectRedisConnection,
  closeRedisConnection,
} from '../redis/index.js'
import { isRegisteredQueue } from './queue.registry.js'
import { QUEUE_WORKER_CONCURRENCY } from './job.options.js'

// Every job name has one handler. Its data stays inside the worker and is not
// written to logs because it may eventually contain personal information.
export async function createWorker(queueName, processors, { concurrency } = {}) {
  if (!isRegisteredQueue(queueName)) throw new Error(`Unknown queue: ${queueName}`)
  if (!processors || !Object.keys(processors).length ||
      Object.values(processors).some(processor => typeof processor !== 'function')) {
    throw new TypeError('processors must contain job handler functions')
  }
  const workerConcurrency = concurrency ?? QUEUE_WORKER_CONCURRENCY[queueName]
  if (!Number.isInteger(workerConcurrency) || workerConcurrency < 1) {
    throw new TypeError('concurrency must be a positive integer')
  }

  const connection = createRedisWorkerConnection()
  try {
    await connectRedisConnection(connection)
    const worker = new Worker(queueName, async job => {
      const processor = processors[job.name]
      if (!processor) throw new Error(`No processor for job: ${job.name}`)
      return processor(job.data, job)
    }, { connection, concurrency: workerConcurrency })

    worker.on('error', error => console.error('Worker error:', queueName, error.code ?? error.name))
    worker.on('failed', (job, error) => {
      console.error('Job failed:', queueName, job?.name, job?.id, error.code ?? error.name)
    })

    let closed = false
    return {
      worker,
      async close() {
        if (closed) return
        closed = true
        try {
          await worker.close()
        } finally {
          closeRedisConnection(connection)
        }
      },
    }
  } catch (error) {
    closeRedisConnection(connection)
    throw error
  }
}
