import { QUEUE_NAMES } from './queue.registry.js'

const DAY = 24 * 60 * 60
const WEEK = 7 * DAY

// BullMQ uses smaller numbers for higher priority. Priorities apply only
// among jobs in the same queue, not between separate queues.
export const DEFAULT_JOB_OPTIONS = Object.freeze({
  attempts: 3,
  backoff: { type: 'exponential', delay: 1000 },
  priority: 5,
  removeOnComplete: { age: DAY, count: 1000 },
  removeOnFail: false,
})

// Queue defaults cover ordinary jobs. A specific job may override them when
// its business rules require a different retry policy or priority.
export const QUEUE_JOB_OPTIONS = Object.freeze({
  [QUEUE_NAMES.email]: { ...DEFAULT_JOB_OPTIONS, attempts: 3 },
  [QUEUE_NAMES.sms]: { ...DEFAULT_JOB_OPTIONS, attempts: 3 },
  [QUEUE_NAMES.otp]: {
    ...DEFAULT_JOB_OPTIONS,
    priority: 1,
    removeOnComplete: true,
    removeOnFail: true,
  },
  [QUEUE_NAMES.invoice]: {
    ...DEFAULT_JOB_OPTIONS,
    attempts: 5,
    removeOnComplete: { age: WEEK, count: 1000 },
  },
  [QUEUE_NAMES.notification]: { ...DEFAULT_JOB_OPTIONS, priority: 5 },
  [QUEUE_NAMES.payment]: {
    ...DEFAULT_JOB_OPTIONS,
    attempts: 5,
    priority: 1,
    removeOnComplete: { age: WEEK, count: 1000 },
  },
  [QUEUE_NAMES.refund]: {
    ...DEFAULT_JOB_OPTIONS,
    attempts: 5,
    priority: 1,
    removeOnComplete: { age: WEEK, count: 1000 },
  },
  [QUEUE_NAMES.system]: { ...DEFAULT_JOB_OPTIONS, priority: 10 },
  [QUEUE_NAMES.test]: DEFAULT_JOB_OPTIONS,
})

// Concurrency is per worker process. Separate processes may increase the
// total number of jobs running at once.
export const QUEUE_WORKER_CONCURRENCY = Object.freeze({
  [QUEUE_NAMES.email]: 2,
  [QUEUE_NAMES.sms]: 2,
  [QUEUE_NAMES.otp]: 2,
  [QUEUE_NAMES.invoice]: 2,
  [QUEUE_NAMES.notification]: 2,
  [QUEUE_NAMES.payment]: 1,
  [QUEUE_NAMES.refund]: 1,
  [QUEUE_NAMES.system]: 2,
  [QUEUE_NAMES.test]: 2,
})
