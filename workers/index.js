import { startSystemWorker } from './system.worker.js'
import { startOtpWorker } from './otp.worker.js'
import { startSmsWorker } from './sms.worker.js'
import { startEmailWorker } from './email.worker.js'
import { startNotificationWorker } from './notification.worker.js'
import { startNotificationOutboxRelay } from '../src/driverModule/notification/outbox/notificationOutbox.relay.js'

// Start workers with real handlers; close earlier workers if a later startup fails.
export async function startWorkers() {
  const handles = []
  try {
    handles.push(await startSystemWorker())
    handles.push(await startOtpWorker())
    handles.push(await startSmsWorker())
    handles.push(await startEmailWorker())
    handles.push(await startNotificationWorker())
    handles.push(startNotificationOutboxRelay())
    return handles
  } catch (error) {
    await Promise.allSettled(handles.slice().reverse().map(handle => handle.close()))
    throw error
  }
}
