// Add route-specific rules here. Every request also consumes the default rule.
// Duration is in seconds, and every name gets its own Redis counter namespace.
export const defaultRateLimitPolicy = Object.freeze({
  name: 'default',
  points: 300,
  duration: 15 * 60,
  key: 'ip',
})

// Applied after authentication on the invoice route, when req.user exists.
export const invoiceDownloadPolicy = Object.freeze({
  name: 'invoice-download',
  points: 5,
  duration: 60,
  key: 'user',
  path: '/api/v1/order/:orderId/invoice',
})

export const rateLimitPolicies = Object.freeze([
  { name: 'customer-otp-send', method: 'POST', path: '/api/v1/auth/send-otp', points: 5, duration: 10 * 60, key: 'ip' },
  { name: 'customer-otp-send-phone', method: 'POST', path: '/api/v1/auth/send-otp', points: 5, duration: 10 * 60, key: 'phone', skipIfMissing: true },
  { name: 'customer-otp-verify', method: 'POST', path: '/api/v1/auth/verify-otp', points: 10, duration: 10 * 60, key: 'ip' },
  { name: 'customer-otp-verify-phone', method: 'POST', path: '/api/v1/auth/verify-otp', points: 10, duration: 10 * 60, key: 'phone', skipIfMissing: true },
  { name: 'driver-otp-send', method: 'POST', path: '/api/v1/driver/auth/send-otp', points: 5, duration: 10 * 60, key: 'ip' },
  { name: 'driver-otp-send-phone', method: 'POST', path: '/api/v1/driver/auth/send-otp', points: 5, duration: 10 * 60, key: 'phone', skipIfMissing: true },
  { name: 'driver-otp-verify', method: 'POST', path: '/api/v1/driver/auth/verify-otp', points: 10, duration: 10 * 60, key: 'ip' },
  { name: 'driver-otp-verify-phone', method: 'POST', path: '/api/v1/driver/auth/verify-otp', points: 10, duration: 10 * 60, key: 'phone', skipIfMissing: true },
  { name: 'kitchen-login', method: 'POST', path: '/api/v1/kitchen/auth/login', points: 10, duration: 10 * 60, key: 'ip' },
  // Keep the webhook's dedicated limit without also charging the general IP limit.
  { name: 'payment-webhook', method: 'POST', path: '/api/v1/webhook', points: 1000, duration: 60, key: 'ip', excludeDefault: true },
].map(Object.freeze))

// SSE connections are long lived; this route has no dedicated limiter yet.
const excludedRoutes = Object.freeze([
  { method: 'GET', path: '/api/v1/order/track/:orderId' },
])

function pathMatches(pattern, path) {
  const expected = pattern.split('/').filter(Boolean)
  const actual = path.split('/').filter(Boolean)
  return expected.length === actual.length && expected.every((part, index) =>
    part.startsWith(':') || part === actual[index]
  )
}

// Express has not selected a route yet, so match against the original URL.
export function getRateLimitPolicies(req) {
  const path = req.originalUrl.split('?')[0]
  if (excludedRoutes.some(route => route.method === req.method && pathMatches(route.path, path))) {
    return []
  }
  const matches = rateLimitPolicies.filter(policy =>
    policy.method === req.method && pathMatches(policy.path, path)
  )
  return matches.some(policy => policy.excludeDefault)
    ? matches
    : [...matches, defaultRateLimitPolicy]
}
