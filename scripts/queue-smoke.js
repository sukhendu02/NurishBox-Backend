import 'dotenv/config'
import { randomUUID } from 'node:crypto'
import { QUEUE_NAMES, addJob, closeQueues } from '../src/insfrastrucure/bullmq/index.js'

// Run `npm run worker` in another terminal, then run this script to check the
// full producer -> Redis -> worker path without touching business data.
let job
try {
  job = await addJob(QUEUE_NAMES.system, 'ping', {}, {
    jobId: `smoke-${randomUUID()}`,
  })
  const deadline = Date.now() + 10_000
  while (Date.now() < deadline) {
    const state = await job.getState()
    if (state === 'completed') {
      console.log('Smoke job completed')
      break
    }
    if (state === 'failed') throw new Error('Smoke job failed')
    await new Promise(resolve => setTimeout(resolve, 100))
  }
  if (await job.getState() !== 'completed') throw new Error('Smoke job timed out; is npm run worker running?')
} finally {
  if (job) {
    try { await job.remove() } catch { /* Active jobs cannot be removed. */ }
  }
  await closeQueues()
}
