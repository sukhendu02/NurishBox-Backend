import 'dotenv/config'
import test from 'node:test'
import assert from 'node:assert/strict'
import { randomUUID } from 'node:crypto'
import { QUEUE_NAMES, addJob, getQueue, closeQueues, createWorker } from '../../../src/insfrastrucure/bullmq/index.js'

async function waitForState(job, wanted, timeoutMs = 10_000) {
  const deadline = Date.now() + timeoutMs
  while (Date.now() < deadline) {
    const state = await job.getState()
    if (state === wanted) return
    if (state === 'failed' && wanted !== 'failed') throw new Error(`Job failed: ${job.id}`)
    await new Promise(resolve => setTimeout(resolve, 25))
  }
  throw new Error(`Timed out waiting for ${job.id} to reach ${wanted}`)
}

test('jobs run, retry, deduplicate, respect concurrency, and retain final failures', async () => {
  const id = randomUUID()
  const jobs = []
  let pingCalls = 0
  let retryCalls = 0
  let active = 0
  let peakActive = 0

  const handle = await createWorker(QUEUE_NAMES.test, {
    ping: async () => { pingCalls++; return { ok: true } },
    failOnce: async (_data, job) => {
      retryCalls++
      if (job.attemptsMade === 0) throw new Error('Expected first attempt failure')
      return { ok: true }
    },
    alwaysFail: async () => { throw new Error('Expected permanent failure') },
    slow: async () => {
      active++
      peakActive = Math.max(peakActive, active)
      try { await new Promise(resolve => setTimeout(resolve, 60)) }
      finally { active-- }
    },
  }, { concurrency: 2 })

  try {
    const queue = await getQueue(QUEUE_NAMES.test)
    const ping = await addJob(QUEUE_NAMES.test, 'ping', {}, { jobId: `ping-${id}`, removeOnComplete: false })
    jobs.push(ping)
    const duplicate = await addJob(QUEUE_NAMES.test, 'ping', {}, { jobId: ping.id, removeOnComplete: false })
    assert.equal(duplicate.id, ping.id)
    await waitForState(ping, 'completed')
    assert.equal(pingCalls, 1)

    const retry = await addJob(QUEUE_NAMES.test, 'failOnce', {}, {
      jobId: `retry-${id}`, attempts: 2, backoff: { type: 'fixed', delay: 25 }, removeOnComplete: false,
    })
    jobs.push(retry)
    await waitForState(retry, 'completed')
    assert.equal(retryCalls, 2)

    const failed = await addJob(QUEUE_NAMES.test, 'alwaysFail', {}, {
      jobId: `failed-${id}`, attempts: 2, backoff: { type: 'fixed', delay: 25 }, removeOnFail: false,
    })
    jobs.push(failed)
    await waitForState(failed, 'failed')
    assert.ok(await queue.getJob(failed.id))

    const slowJobs = await Promise.all(Array.from({ length: 4 }, (_, index) =>
      addJob(QUEUE_NAMES.test, 'slow', {}, { jobId: `slow-${index}-${id}`, removeOnComplete: false })
    ))
    jobs.push(...slowJobs)
    await Promise.all(slowJobs.map(job => waitForState(job, 'completed')))
    assert.equal(peakActive, 2)
  } finally {
    await handle.close()
    for (const job of jobs) {
      try { await job.remove() } catch { /* Do not hide the test result. */ }
    }
    await closeQueues()
  }
})

test('producer fails promptly when Redis is unavailable, then recovers', async () => {
  const originalUrl = process.env.REDIS_URL
  await closeQueues()
  try {
    process.env.REDIS_URL = 'redis://127.0.0.1:1'
    await assert.rejects(addJob(QUEUE_NAMES.test, 'ping', {}))
  } finally {
    process.env.REDIS_URL = originalUrl
    await closeQueues()
  }

  const job = await addJob(QUEUE_NAMES.test, 'ping', {}, { jobId: `recovered-${randomUUID()}` })
  try {
    assert.ok(job.id)
  } finally {
    await job.remove()
    await closeQueues()
  }
})
