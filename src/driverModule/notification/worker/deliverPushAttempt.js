import { randomUUID } from 'node:crypto'
import { sequelize } from '../../../Config/database.js'
import Driver from '../../../models/driver.js'
import { sendPush } from '../../../insfrastrucure/firebase/firebase.messaging.js'

const LEASE_MS = 60_000
const MAX_ATTEMPTS = 5
const INVALID_TOKEN_CODES = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
])
const RETRYABLE_CODES = new Set([
  'messaging/server-unavailable', 'messaging/internal-error',
  'messaging/unknown-error', 'messaging/quota-exceeded',
  'app/network-error', 'ECONNRESET', 'ETIMEDOUT',
])

function safeCode(error) {
  return String(error?.code ?? error?.name ?? 'PUSH_ERROR').slice(0, 100)
}

async function clearInvalidToken(identity) {
  if (!identity) return
  await Driver.update({ fcmToken: null, fcmSessionVersion: null, fcmTokenUpdatedAt: null }, {
    where: { id: identity.driverId, fcmToken: identity.token,
      fcmSessionVersion: identity.sessionVersion, sessionVersion: identity.sessionVersion },
  })
}

// Claim under a row lock; never hold a database transaction open during FCM I/O.
export async function deliverPushAttempt(Model, id, build, { send = sendPush } = {}) {
  const claim = await sequelize.transaction(async transaction => {
    const row = await Model.findByPk(id, { transaction, lock: transaction.LOCK.UPDATE })
    if (!row) return { outcome: 'MISSING' }
    if (['SENT', 'FAILED', 'SUPPRESSED', 'SKIPPED', 'EXPIRED'].includes(row.status)) return { outcome: row.status }
    const now = new Date()
    if (row.status === 'PROCESSING' && row.leaseUntil > now) throw Object.assign(new Error('Push attempt busy'), { code: 'PUSH_BUSY' })
    if (row.status === 'RETRYABLE' && row.nextAttemptAt > now) throw Object.assign(new Error('Push retry not due'), { code: 'PUSH_NOT_DUE' })
    if (row.attempts >= MAX_ATTEMPTS) {
      await row.update({ status: 'FAILED', leaseUntil: null, leaseOwner: null, lastError: 'MAX_ATTEMPTS' }, { transaction })
      return { outcome: 'FAILED' }
    }
    const prepared = await build(row, transaction)
    if (prepared.outcome) {
      await row.update({ status: prepared.outcome, leaseUntil: null, leaseOwner: null }, { transaction })
      return { outcome: prepared.outcome }
    }
    const owner = randomUUID()
    await row.update({ status: 'PROCESSING', attempts: row.attempts + 1,
      leaseOwner: owner, leaseUntil: new Date(now.getTime() + LEASE_MS) }, { transaction })
    return { owner, attempts: row.attempts, message: prepared.message, identity: prepared.identity }
  })
  if (claim.outcome) return claim

  try {
    await send(claim.message)
    await Model.update({ status: 'SENT', sentAt: new Date(), leaseUntil: null,
      leaseOwner: null, lastError: null }, { where: { id, leaseOwner: claim.owner, status: 'PROCESSING' } })
    return { outcome: 'SENT' }
  } catch (error) {
    const code = safeCode(error)
    const invalidToken = INVALID_TOKEN_CODES.has(code)
    const retry = RETRYABLE_CODES.has(code) && claim.attempts < MAX_ATTEMPTS
    const backoffMs = Math.min(30_000, 1000 * 2 ** (claim.attempts - 1))
    await Model.update({ status: retry ? 'RETRYABLE' : 'FAILED',
      nextAttemptAt: new Date(Date.now() + backoffMs),
      leaseUntil: null, leaseOwner: null, lastError: code },
    { where: { id, leaseOwner: claim.owner, status: 'PROCESSING' } })
    if (invalidToken) await clearInvalidToken(claim.identity)
    if (retry) throw Object.assign(new Error('Transient push failure'), { code })
    return { outcome: 'FAILED', code }
  }
}
