import { createBullBoard } from '@bull-board/api'
import { BullMQAdapter } from '@bull-board/api/bullMQAdapter'
import { ExpressAdapter } from '@bull-board/express'
import { ServiceUnavailableError } from '../../middleware/ErrorHandler.js'
import { QUEUE_NAMES } from './queue.registry.js'
import { getQueue } from './queue.service.js'

export const BULL_BOARD_PATH = '/admin/queues'
let routerPromise

async function createRouter() {
  const names = Object.values(QUEUE_NAMES).filter(name => name !== QUEUE_NAMES.test)
  const queues = await Promise.all(names.map(name => getQueue(name)))
  const adapter = new ExpressAdapter()
  adapter.setBasePath(BULL_BOARD_PATH)

  const queueAdapters = queues.map(queue => {
    const queueAdapter = new BullMQAdapter(queue, { readOnlyMode: true })
    if (queue.name === QUEUE_NAMES.otp) {
      // OTP jobs briefly contain the code; never expose it or the full phone in the UI.
      queueAdapter.setFormatter('data', data => ({
        ...data,
        code: data.code ? '[redacted]' : undefined,
        phone: typeof data.phone === 'string' ? `****${data.phone.slice(-4)}` : undefined,
      }))
    }
    return queueAdapter
  })

  createBullBoard({ queues: queueAdapters, serverAdapter: adapter })
  return adapter.getRouter()
}

// Use the socket address, not proxy headers, for the local development gate.
export function localOnly(req, res, next) {
  const address = req.socket.remoteAddress
  if (address === '127.0.0.1' || address === '::1' || address === '::ffff:127.0.0.1') return next()
  return res.status(403).end()
}

export async function bullBoardMiddleware(req, res, next) {
  try {
    if (!routerPromise) routerPromise = createRouter().catch(error => {
      routerPromise = undefined
      throw error
    })
    const router = await routerPromise
    router(req, res, next)
  } catch {
    next(ServiceUnavailableError())
  }
}
