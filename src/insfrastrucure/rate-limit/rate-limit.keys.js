import { createHmac } from 'node:crypto'

// HMAC keeps low-entropy values such as phone numbers from being recoverable
// by guessing Redis keys. Prefer a dedicated secret when one is configured.
function hashIdentifier(kind, value) {
  const secret = process.env.RATE_LIMIT_KEY_SECRET || process.env.JWT_ACCESS_SECRET
  if (!secret) throw new Error('RATE_LIMIT_KEY_SECRET or JWT_ACCESS_SECRET is required for rate limiting')
  return createHmac('sha256', secret).update(`${kind}:${value}`).digest('hex')
}

function identifier(value) {
  if (typeof value !== 'string' && typeof value !== 'number') return null
  const normalized = String(value).trim()
  return normalized || null
}

// User and driver IDs come only from verified authentication middleware.
// Order IDs require route-level use after Express has populated req.params.
export const rateLimitKeyGenerators = Object.freeze({
  ip: req => identifier(req.ip || req.socket?.remoteAddress),
  user: req => identifier(req.user?.id),
  phone: req => {
    const value = identifier(req.body?.phone ?? req.body?.mobile)
    return value?.replace(/[\s()+-]/g, '') || null
  },
  email: req => identifier(req.user?.email ?? req.body?.email)?.toLowerCase() ?? null,
  driver: req => identifier(req.driver?.id),
  order: req => identifier(req.params?.orderId),
})

// Missing optional input returns null; the policy decides whether to skip it.
export function getRateLimitKey(req, policy) {
  const generate = rateLimitKeyGenerators[policy.key]
  if (!generate) throw new Error(`Unsupported rate-limit key strategy: ${policy.key}`)
  const value = generate(req)
  if (!value) return null
  return hashIdentifier(policy.key, value)
}
