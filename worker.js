import 'dotenv/config'
import { connectDB, sequelize } from './src/Config/database.js'
import { closeQueues } from './src/insfrastrucure/bullmq/index.js'
import { startWorkers } from './workers/index.js'

let handles = []
let shutdownRequested = false
let startupFinished = false
let shutdownPromise

async function shutdown() {
  if (shutdownPromise) return shutdownPromise
  shutdownPromise = (async () => {
    for (const close of [...handles.slice().reverse().map(handle => () => handle.close()), closeQueues, () => sequelize.close()]) {
      try {
        await close()
      } catch (error) {
        console.error('Worker shutdown failed:', error.code ?? error.name)
        process.exitCode = 1
      }
    }
  })()
  return shutdownPromise
}

function requestShutdown() {
  shutdownRequested = true
  if (startupFinished) void shutdown()
}

process.once('SIGINT', requestShutdown)
process.once('SIGTERM', requestShutdown)

try {
  await connectDB()
  if (!shutdownRequested) {
    handles = await startWorkers()
  }
} catch (error) {
  console.error('Worker startup failed:', error.code ?? error.name)
  process.exitCode = 1
  shutdownRequested = true
} finally {
  startupFinished = true
  if (shutdownRequested) await shutdown()
}
