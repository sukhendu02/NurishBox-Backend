import 'dotenv/config'
import test from 'node:test'
import assert from 'node:assert/strict'
import { randomUUID } from 'node:crypto'
import { once } from 'node:events'

process.env.NODE_ENV = 'development'

const { default: app } = await import('../../../app.js')
const { QUEUE_NAMES, addJob, closeQueues } = await import('../../../src/insfrastrucure/bullmq/index.js')
const { localOnly } = await import('../../../src/insfrastrucure/bullmq/bull-board.js')

test('Bull Board shows queues read-only and hides OTP details', async () => {
  const job = await addJob(QUEUE_NAMES.otp, 'deliver-otp', {
    otpId: randomUUID(), phone: '9876543210', code: '123456',
  }, { jobId: randomUUID(), delay: 60_000, removeOnComplete: false })
  const server = app.listen(0, '127.0.0.1')
  try {
    await once(server, 'listening')
    const base = `http://127.0.0.1:${server.address().port}/admin/queues`
    const page = await fetch(base)
    assert.equal(page.status, 200)
    assert.match(await page.text(), /Bull Dashboard/i)

    const response = await fetch(`${base}/api/queues?activeQueue=otp&status=delayed`)
    assert.equal(response.status, 200)
    const { queues } = await response.json()
    assert.equal(queues.some(queue => queue.name === QUEUE_NAMES.test), false)
    const otpQueue = queues.find(queue => queue.name === QUEUE_NAMES.otp)
    assert.equal(otpQueue.readOnlyMode, true)
    const shown = otpQueue.jobs.find(item => item.id === job.id)
    assert.equal(shown.data.code, '[redacted]')
    assert.equal(shown.data.phone, '****3210')

  } finally {
    await job.remove()
    server.close()
    await closeQueues()
  }
})

test('Bull Board rejects non-local socket addresses', () => {
  let status
  let nextCalled = false
  localOnly({ socket: { remoteAddress: '192.168.1.50' } }, {
    status(code) { status = code; return this },
    end() {},
  }, () => { nextCalled = true })
  assert.equal(status, 403)
  assert.equal(nextCalled, false)
})
