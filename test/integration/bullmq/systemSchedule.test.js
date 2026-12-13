import 'dotenv/config'
import test from 'node:test'
import assert from 'node:assert/strict'
import { randomUUID } from 'node:crypto'
import { QUEUE_NAMES, getQueue, createWorker, closeQueues } from '../../../src/insfrastrucure/bullmq/index.js'
import { TOKEN_CLEANUP_JOB, scheduleTokenCleanup } from '../../../src/insfrastrucure/bullmq/system.jobs.js'

test('daily cleanup schedule survives registration twice without an extra run', async () => {
  const queue = await getQueue(QUEUE_NAMES.test)
  const schedulerId = `token-cleanup-test-${randomUUID()}`
  let cleanupCalls = 0
  const handle = await createWorker(QUEUE_NAMES.test, {
    [TOKEN_CLEANUP_JOB]: async () => { cleanupCalls++ },
  }, { concurrency: 1 })
  let firstJob

  try {
    firstJob = await scheduleTokenCleanup(queue, { schedulerId })
    const deadline = Date.now() + 10_000
    while (await firstJob.getState() !== 'completed' && Date.now() < deadline) {
      await new Promise(resolve => setTimeout(resolve, 25))
    }
    assert.equal(await firstJob.getState(), 'completed')

    await scheduleTokenCleanup(queue, { schedulerId })
    const schedulers = await queue.getJobSchedulers()
    assert.equal(schedulers.filter(scheduler => scheduler.key === schedulerId).length, 1)
    assert.equal(cleanupCalls, 1)
  } finally {
    await queue.removeJobScheduler(schedulerId)
    await handle.close()
    if (firstJob) {
      try { await firstJob.remove() } catch { /* Keep the test result visible. */ }
    }
    await closeQueues()
  }
})
