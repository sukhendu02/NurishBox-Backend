import { addJob, QUEUE_NAMES } from '../bullmq/index.js'
import { validateEmailMessage } from './email.sender.js'

export const SEND_EMAIL_JOB = 'send-email'

// Features enqueue email here; the email worker sends it later.
export function queueEmail(payload, options = {}) {
  const email = validateEmailMessage(payload)
  return addJob(QUEUE_NAMES.email, SEND_EMAIL_JOB, email, options)
}
