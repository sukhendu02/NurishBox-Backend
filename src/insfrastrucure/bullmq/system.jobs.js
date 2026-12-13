import { QUEUE_JOB_OPTIONS } from './job.options.js'
import { QUEUE_NAMES } from './queue.registry.js'

export const TOKEN_CLEANUP_JOB = 'cleanup-expired-tokens'
export const TOKEN_CLEANUP_SCHEDULER = 'daily-expired-refresh-token-cleanup'
const DAY_MS = 24 * 60 * 60 * 1000

// Upserting the same ID on every worker start keeps one daily schedule in Redis.
export async function scheduleTokenCleanup(queue, { schedulerId = TOKEN_CLEANUP_SCHEDULER, every = DAY_MS } = {}) {
  return queue.upsertJobScheduler(
    schedulerId,
    { every },
    { name: TOKEN_CLEANUP_JOB, data: {}, opts: QUEUE_JOB_OPTIONS[QUEUE_NAMES.system] },
  )
}
