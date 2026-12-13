import bcrypt from 'bcrypt'
import { OTP } from '../src/modules/auth/Models/otp.js'
import { sendSms } from '../src/insfrastrucure/sms/sms.sender.js'
import { OTP_DELIVERY_JOB } from '../src/modules/auth/jobs/otpDelivery.job.js'
import { QUEUE_NAMES, createWorker } from '../src/insfrastrucure/bullmq/index.js'

// A delayed or retried job must not deliver an old, used, or expired code.
export async function processOtpDelivery({ otpId, phone, code }, {
  findOtp = id => OTP.findByPk(id),
  send = sendSms,
} = {}) {
  const record = await findOtp(otpId)
  if (!record || record.phone !== phone || record.isUsed || record.isBlocked ||
      new Date(record.expires_at).getTime() <= Date.now() ||
      !(await bcrypt.compare(code, record.otp))) {
    return { skipped: true }
  }
  return send({ to: phone, message: `Your NurishBox OTP is ${code}.` })
}

export function startOtpWorker() {
  return createWorker(QUEUE_NAMES.otp, { [OTP_DELIVERY_JOB]: processOtpDelivery })
}
