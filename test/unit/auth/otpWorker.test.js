import test from 'node:test'
import assert from 'node:assert/strict'
import bcrypt from 'bcrypt'
import { processOtpDelivery } from '../../../workers/otp.worker.js'

const job = { otpId: 'otp-1', phone: '9876543210', code: '123456' }

test('OTP worker sends only the current valid code', async () => {
  const record = {
    phone: job.phone,
    otp: await bcrypt.hash(job.code, 4),
    expires_at: new Date(Date.now() + 60_000),
    isUsed: false,
    isBlocked: false,
  }
  const sent = []
  const send = async sms => sent.push(sms)
  const result = await processOtpDelivery(job, { findOtp: async () => record, send })
  assert.equal(result, 1)
  assert.deepEqual(sent, [{ to: job.phone, message: `Your NurishBox OTP is ${job.code}.` }])

  for (const stale of [null, { ...record, expires_at: new Date(0) },
    { ...record, isUsed: true }, { ...record, otp: await bcrypt.hash('654321', 4) }]) {
    assert.deepEqual(await processOtpDelivery(job, { findOtp: async () => stale, send }), { skipped: true })
  }
  assert.equal(sent.length, 1)
})

test('OTP worker lets SMS errors reach BullMQ for retry', async () => {
  const record = {
    phone: job.phone,
    otp: await bcrypt.hash(job.code, 4),
    expires_at: new Date(Date.now() + 60_000),
  }
  await assert.rejects(processOtpDelivery(job, {
    findOtp: async () => record,
    send: async () => { throw new Error('SMS unavailable') },
  }), /SMS unavailable/)
})
