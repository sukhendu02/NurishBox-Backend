import assert from 'node:assert/strict'
import { test } from 'node:test'
import { buildPushMessage } from '../../../src/insfrastrucure/firebase/firebase.messaging.js'

test('Firebase push message uses a native token, string data, Android channel and TTL', () => {
  const message = buildPushMessage({ token: 'native-token', title: 'New order available', body: 'An order is available.',
    data: { type: 'NEW_ORDER', orderId: 'order-1', count: 1 },
    channelId: 'new_orders', priority: 'high', ttlMs: 30_000 })
  assert.deepEqual(message.notification, { title: 'New order available', body: 'An order is available.' })
  assert.deepEqual(message.data, { type: 'NEW_ORDER', orderId: 'order-1', count: '1' })
  assert.deepEqual(message.android, { priority: 'high', ttl: 30_000, notification: { channelId: 'new_orders' } })
  assert.equal(message.token, 'native-token')
})

test('Firebase push message rejects invalid TTL and missing token', () => {
  const base = { token: 'native-token', title: 'Update', body: 'Order update',
    data: {}, channelId: 'updates', ttlMs: 1000 }
  assert.throws(() => buildPushMessage({ ...base, ttlMs: 0 }), TypeError)
  assert.throws(() => buildPushMessage({ ...base, token: '' }), TypeError)
})
