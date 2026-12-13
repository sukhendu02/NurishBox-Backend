import { QUEUE_NAMES, addJob } from '../../../insfrastrucure/bullmq/index.js'

export const OTP_DELIVERY_JOB = 'deliver-otp'

// This feature job producer submits OTP delivery work to BullMQ.
export function queueOtpDelivery(record, code) {
  return addJob(QUEUE_NAMES.otp, OTP_DELIVERY_JOB, {
    otpId: record.id,
    phone: record.phone,
    code,
  }, {
    jobId: record.id,
  })
}
