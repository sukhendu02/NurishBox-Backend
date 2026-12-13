// Public entry point: app.js only needs the middleware export.
export { rateLimitMiddleware } from '../../middleware/rate-limit.middleware.js'
export { closeRateLimitService } from './rate-limit.service.js'
