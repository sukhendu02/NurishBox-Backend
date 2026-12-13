import { addJob, QUEUE_NAMES } from '../bullmq/index.js'

export const SEND_SMS_JOB = 'send-sms'

// Feature modules use this function to schedule a general SMS without
// knowing the queue name or job name. Calling it does not send the SMS.
export function queueSms({ to, message }, options = {}) {
  if (typeof to !== 'string' || !to.trim() ||
      typeof message !== 'string' || !message.trim()) {
    throw new TypeError('SMS recipient and message are required')
  }
  return addJob(QUEUE_NAMES.sms, SEND_SMS_JOB, { to, message }, options)
}
