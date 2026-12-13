import { cleanupExpiredTokens } from '../src/utils/cleanupRefreshTokes.js'
import { QUEUE_NAMES, createWorker, getQueue } from '../src/insfrastrucure/bullmq/index.js'
import { TOKEN_CLEANUP_JOB, scheduleTokenCleanup } from '../src/insfrastrucure/bullmq/system.jobs.js'

// Jobs handled by the system queue. Keep business delivery jobs in their own workers.
const processors = {
  ping: async () => ({ ok: true }),
  failOnce: async (_data, job) => {
    if (job.attemptsMade === 0) throw new Error('Intentional first-attempt failure')
    return { ok: true, retried: true }
  },
  [TOKEN_CLEANUP_JOB]: async () => cleanupExpiredTokens(),
}

export async function startSystemWorker() {
  const handle = await createWorker(QUEUE_NAMES.system, processors)
  try {
    const queue = await getQueue(QUEUE_NAMES.system)
    await scheduleTokenCleanup(queue)
    console.log('System job worker ready')
    return handle
  } catch (error) {
    await handle.close()
    throw error
  }
}
