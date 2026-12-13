import { QUEUE_NAMES, createWorker } from '../src/insfrastrucure/bullmq/index.js'
import { sendEmail } from '../src/insfrastrucure/email/email.sender.js'
import { SEND_EMAIL_JOB } from '../src/insfrastrucure/email/email.job.js'

// Keep email delivery independent of the API request and other queues.
export function processEmail(data, send = sendEmail) {
  return send(data)
}

export function startEmailWorker() {
  return createWorker(QUEUE_NAMES.email, { [SEND_EMAIL_JOB]: processEmail })
}
