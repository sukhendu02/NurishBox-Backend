import { isAbsolute } from 'node:path'
import { cert, getApps, initializeApp } from 'firebase-admin/app'
import { getMessaging } from 'firebase-admin/messaging'

const APP_NAME = 'nurishbox-push'

// Initialize only in the worker process when push is enabled.
export function getPushMessaging() {
  const path = process.env.FIREBASE_SERVICE_ACCOUNT_PATH
  if (!path || !isAbsolute(path)) throw new Error('FIREBASE_SERVICE_ACCOUNT_PATH must be an absolute path')
  const app = getApps().find(candidate => candidate.name === APP_NAME)
    ?? initializeApp({ credential: cert(path) }, APP_NAME)
  return getMessaging(app)
}

export function buildPushMessage({ token, title, body, data, channelId, priority = 'normal', ttlMs }) {
  if (!token || !title || !body || !channelId || !Number.isInteger(ttlMs) || ttlMs < 1) {
    throw new TypeError('Invalid push message')
  }
  const stringData = Object.fromEntries(Object.entries(data ?? {}).map(([key, value]) => [key, String(value)]))
  return {
    token,
    notification: { title, body },
    data: stringData,
    android: { priority, ttl: ttlMs, notification: { channelId } },
  }
}

export async function sendPush(message) {
  return getPushMessaging().send(buildPushMessage(message))
}
