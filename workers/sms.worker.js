import { QUEUE_NAMES, createWorker } from '../src/insfrastrucure/bullmq/index.js'
import { sendSms } from '../src/insfrastrucure/sms/sms.sender.js'
import { SEND_SMS_JOB } from '../src/insfrastrucure/sms/sms.job.js'

// General SMS worker; OTP keeps its separate queue for faster delivery.
export function processSms(data, send = sendSms) {
  return send(data)
}

export function startSmsWorker() {
  return createWorker(QUEUE_NAMES.sms, { [SEND_SMS_JOB]: processSms })
}
