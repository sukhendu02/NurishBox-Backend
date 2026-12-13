import 'dotenv/config'
import test from 'node:test'
import assert from 'node:assert/strict'
import { randomUUID } from 'node:crypto'
import { addJob, closeQueues, createWorker, getQueue, QUEUE_NAMES } from '../../../src/insfrastrucure/bullmq/index.js'
import { SEND_EMAIL_JOB } from '../../../src/insfrastrucure/email/email.job.js'
import { SEND_SMS_JOB } from '../../../src/insfrastrucure/sms/sms.job.js'
import { processEmail } from '../../../workers/email.worker.js'
import { processSms } from '../../../workers/sms.worker.js'

async function waitForState(job, wanted) {
  const deadline = Date.now() + 10_000
  while (Date.now() < deadline) {
    const state = await job.getState()
    if (state === wanted) return
    if (state === 'failed' && wanted !== 'failed') throw new Error(`Job failed: ${job.id}`)
    await new Promise(resolve => setTimeout(resolve, 25))
  }
  throw new Error(`Timed out waiting for ${job.id} to reach ${wanted}`)
}

test('email and SMS workers handle success, retry, and final failure without sending messages', async () => {
  const queue = await getQueue(QUEUE_NAMES.test)
  const jobs = []
  const calls = new Map()
  const fakeSend = async (channel, data) => {
    const key = `${channel}:${data.scenario}`
    const count = (calls.get(key) ?? 0) + 1
    calls.set(key, count)
    if (data.scenario === 'failure' || (data.scenario === 'retry' && count === 1)) {
      throw new Error('Fake transport failure')
    }
    return { simulated: true, channel }
  }

  // The isolated test queue has only fake senders; the app's email and SMS
  // queues and their configured transports are never used here.
  const handle = await createWorker(QUEUE_NAMES.test, {
    [SEND_EMAIL_JOB]: data => processEmail(data, payload => fakeSend('email', payload)),
    [SEND_SMS_JOB]: data => processSms(data, payload => fakeSend('sms', payload)),
  }, { concurrency: 1 })

  try {
    for (const [channel, jobName] of [['email', SEND_EMAIL_JOB], ['sms', SEND_SMS_JOB]]) {
      for (const scenario of ['success', 'retry', 'failure']) {
        const data = channel === 'email'
          ? { to: 'test@example.invalid', subject: 'Test', text: 'Test body', scenario }
          : { to: '0000000000', message: 'Test body', scenario }
        const job = await addJob(QUEUE_NAMES.test, jobName, data, {
          jobId: `${channel}-${scenario}-${randomUUID()}`,
          attempts: 3,
          backoff: { type: 'fixed', delay: 25 },
          removeOnComplete: false,
          removeOnFail: false,
        })
        jobs.push(job)
        const expectedState = scenario === 'failure' ? 'failed' : 'completed'
        await waitForState(job, expectedState)
        assert.equal(calls.get(`${channel}:${scenario}`),
          scenario === 'success' ? 1 : scenario === 'retry' ? 2 : 3)
        assert.ok(await queue.getJob(job.id), `${channel} ${scenario} result should be retained`)
      }
    }
  } finally {
    await handle.close()
    for (const job of jobs) {
      try { await job.remove() } catch { /* Leave the original test error intact. */ }
    }
    await closeQueues()
  }
})
