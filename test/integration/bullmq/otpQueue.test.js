import 'dotenv/config'
import test from 'node:test'
import assert from 'node:assert/strict'
import { randomUUID } from 'node:crypto'
import bcrypt from 'bcrypt'
import { OTP } from '../../../src/modules/auth/Models/otp.js'
import { queueOtpDelivery } from '../../../src/modules/auth/jobs/otpDelivery.job.js'
import { QUEUE_NAMES, getQueue, closeQueues } from '../../../src/insfrastrucure/bullmq/index.js'
import { startOtpWorker } from '../../../workers/otp.worker.js'

test('OTP producer and worker deliver through Redis and remove the completed job', async t => {
  const priorEnv = process.env.NODE_ENV
  process.env.NODE_ENV = 'development'
  const record = {
    id: randomUUID(), phone: '9876543210', otp: await bcrypt.hash('123456', 4),
    expires_at: new Date(Date.now() + 60_000), isUsed: false, isBlocked: false,
  }
  t.mock.method(OTP, 'findByPk', async id => id === record.id ? record : null)
  const handle = await startOtpWorker()
  let timer
  try {
    const result = new Promise((resolve, reject) => {
      handle.worker.on('completed', (job, value) => {
        if (job.id === record.id) resolve(value)
      })
      handle.worker.on('failed', (job, error) => {
        if (job?.id === record.id) reject(error)
      })
    })
    const job = await queueOtpDelivery(record, '123456')
    assert.equal(job.id, record.id)
    assert.deepEqual(await Promise.race([
      result,
      new Promise((_, reject) => { timer = setTimeout(() => reject(new Error('OTP job timed out')), 10_000) }),
    ]), { simulated: true })
    const queue = await getQueue(QUEUE_NAMES.otp)
    assert.equal(await queue.getJob(job.id), undefined)
  } finally {
    clearTimeout(timer)
    await handle.close()
    await closeQueues()
    if (priorEnv === undefined) delete process.env.NODE_ENV
    else process.env.NODE_ENV = priorEnv
  }
})
