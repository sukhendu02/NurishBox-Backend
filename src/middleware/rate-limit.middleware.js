import { ServiceUnavailableError, TooManyRequestsError } from './ErrorHandler.js'
import { getRateLimitPolicies } from '../insfrastrucure/rate-limit/rate-limit.policies.js'
import { getRateLimitKey } from '../insfrastrucure/rate-limit/rate-limit.keys.js'
import { consumeRateLimit } from '../insfrastrucure/rate-limit/rate-limit.service.js'

// A rejected consume has counter fields; Redis and configuration errors do not.
function isLimitExceeded(error) {
  return Number.isFinite(error?.msBeforeNext) && Number.isFinite(error?.remainingPoints)
}

// Log only policy metadata. Request URLs, bodies, IPs, and counter keys may
// contain personal data, so they are deliberately excluded.
function logRateLimitEvent(logger, level, event, req, policy, extra = {}) {
  logger[level](JSON.stringify({
    timestamp: new Date().toISOString(),
    event,
    method: req.method,
    route: policy?.path ?? '/api/v1/*',
    policy: policy?.name ?? 'unknown',
    ...extra,
  }))
}

// The injected consume function lets focused tests verify HTTP behavior
// without starting a Redis server.
export function createRateLimitMiddleware(consume = consumeRateLimit, logger = console, selectPolicies = getRateLimitPolicies) {
  return async (req, res, next) => {
    let activePolicy
    try {
      // Each counter update is atomic in Redis. Route rules run before the
      // default IP rule so a blocked request stops at its first failed rule.
      for (const policy of selectPolicies(req)) {
        activePolicy = policy
        const key = getRateLimitKey(req, policy)
        if (!key) {
          if (policy.skipIfMissing) continue
          throw new Error(`Rate-limit identity is missing for ${policy.name}`)
        }
        await consume(policy, key)
      }
      next()
    } catch (error) {
      if (isLimitExceeded(error)) {
        const retryAfterSeconds = Math.max(1, Math.ceil(error.msBeforeNext / 1000))
        res.set('Retry-After', String(retryAfterSeconds))
        logRateLimitEvent(logger, 'warn', 'rate_limit_exceeded', req, activePolicy, { retryAfterSeconds })
        return next(TooManyRequestsError())
      }
      logRateLimitEvent(logger, 'error', 'rate_limit_unavailable', req, activePolicy, {
        errorType: error?.code ?? error?.name ?? 'UnknownError',
      })
      return next(ServiceUnavailableError())
    }
  }
}

// Register once before all /api/v1 routes. Exclusions and dedicated limits
// are selected centrally in rate-limit.policies.js.
export const rateLimitMiddleware = createRateLimitMiddleware()
