import { randomUUID } from 'node:crypto'
import { Op } from 'sequelize'
import { sequelize } from '../../../Config/database.js'
import NotificationOutbox from '../../../models/notificationOutbox.js'
import { addJob, QUEUE_NAMES } from '../../../insfrastrucure/bullmq/index.js'

export const NOTIFICATION_EVENT_JOB = 'deliver-notification-event'
const LEASE_MS = 30_000
const MAX_ATTEMPTS = 10
const POLL_MS = 2_000

// Claim a small batch with row locks. Other relay processes skip these rows.
async function claimDueEvents(limit, owner, now, onlyEventId) {
  return sequelize.transaction(async transaction => {
    const rows = await NotificationOutbox.findAll({
      where: {
        ...(onlyEventId ? { id: onlyEventId } : {}),
        [Op.or]: [
          { status: 'PENDING', nextAttemptAt: { [Op.lte]: now } },
          { status: 'PROCESSING', leaseUntil: { [Op.lte]: now } },
        ],
      },
      order: [['createdAt', 'ASC'], ['id', 'ASC']],
      limit,
      lock: transaction.LOCK.UPDATE,
      skipLocked: true,
      transaction,
    })
    const leaseUntil = new Date(now.getTime() + LEASE_MS)
    const claimed = []
    for (const row of rows) {
      if (row.attempts >= MAX_ATTEMPTS) {
        await row.update({ status: 'FAILED', leaseOwner: null, leaseUntil: null, lastError: 'MAX_ATTEMPTS' }, { transaction })
        continue
      }
      await row.update({ status: 'PROCESSING', attempts: row.attempts + 1, leaseOwner: owner, leaseUntil }, { transaction })
      claimed.push({ id: row.id, eventType: row.eventType, attempts: row.attempts })
    }
    return claimed
  })
}

async function finishClaim(row, owner, published, error) {
  const exhausted = row.attempts >= MAX_ATTEMPTS
  const backoffMs = Math.min(60_000, 1000 * 2 ** Math.min(row.attempts - 1, 6))
  await NotificationOutbox.update(published ? {
    status: 'PUBLISHED', publishedAt: new Date(), leaseOwner: null, leaseUntil: null, lastError: null,
  } : {
    status: exhausted ? 'FAILED' : 'PENDING',
    nextAttemptAt: new Date(Date.now() + backoffMs),
    leaseOwner: null,
    leaseUntil: null,
    // Error messages can contain payload details; keep only the class or code.
    lastError: String(error?.code || error?.name || 'QUEUE_ERROR').slice(0, 100),
  }, { where: { id: row.id, status: 'PROCESSING', leaseOwner: owner } })
}

export async function relayNotificationOutboxBatch({ limit = 25, enqueue = addJob, now = new Date(), onlyEventId } = {}) {
  if (!Number.isInteger(limit) || limit < 1 || limit > 100) throw new TypeError('Invalid relay batch size')
  const owner = randomUUID()
  const rows = await claimDueEvents(limit, owner, now, onlyEventId)
  let published = 0
  let failed = 0
  for (const row of rows) {
    try {
      await enqueue(QUEUE_NAMES.notification, NOTIFICATION_EVENT_JOB, { eventId: row.id }, {
        jobId: row.id,
        priority: row.eventType === 'NEW_ORDER' ? 1 : 5,
        attempts: row.eventType === 'NEW_ORDER' ? 60 : 5,
        backoff: row.eventType === 'NEW_ORDER'
          ? { type: 'fixed', delay: 30_000 }
          : { type: 'exponential', delay: 1000 },
      })
      await finishClaim(row, owner, true)
      published++
    } catch (error) {
      await finishClaim(row, owner, false, error)
      failed++
    }
  }
  if (published || failed) console.info(JSON.stringify({ event: 'notification_outbox_relay', published, failed }))
  return { claimed: rows.length, published, failed }
}

// The worker process owns this poller and closes it before database shutdown.
export function startNotificationOutboxRelay({ intervalMs = POLL_MS, run = relayNotificationOutboxBatch } = {}) {
  if (!Number.isInteger(intervalMs) || intervalMs < 100) throw new TypeError('Invalid relay interval')
  let active = null
  let stopped = false
  const tick = () => {
    if (stopped || active) return
    active = Promise.resolve().then(run).catch(error => {
      console.error('Notification relay failed:', error.code ?? error.name)
    }).finally(() => { active = null })
  }
  const timer = setInterval(tick, intervalMs)
  tick()
  return {
    async close() {
      stopped = true
      clearInterval(timer)
      if (active) await active
    },
  }
}
