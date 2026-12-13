# Notification outbox usage

Call `recordNotificationEvent` inside the same Sequelize transaction as the business change. The relay in `npm run worker` publishes the event to BullMQ; the notification worker creates the persistent driver inbox item.

```js
await recordNotificationEvent({
  eventType: 'ORDER_CANCELLED',
  payload: { driverId: assignedDriverId, orderId: order.id, deliveryId: delivery.id },
  dedupeKey: `order-cancelled:${order.id}:${assignedDriverId}`,
}, { transaction })
```

For more than one recipient, use `payload.recipients: [driverId1, driverId2]` in place of `driverId`. IDs must be UUIDs. The worker builds generic title/body text and only copies `orderId`, `deliveryId`, `documentId`, and `cashDepositId` into inbox data. `NEW_ORDER` uses a separate transient alert path and is not handled by this inbox worker.

With `PUSH_ENABLED=false`, inbox items are still created and push attempts are recorded as `SUPPRESSED`. With `PUSH_ENABLED=true`, the worker sends through Firebase Admin and records `SENT`, `RETRYABLE`, `FAILED`, `SKIPPED`, or `EXPIRED`. The relay retries Redis publish failures with a lease and backoff; failed BullMQ jobs remain visible in Bull Board. Replaying a job cannot restore an inbox item a driver cleared.

Kitchen confirmation now writes one `NEW_ORDER` event in the same transaction as `PLACED -> CONFIRMED`. Its worker checks the live order, 30-minute confirmation window, no delivery row, driver kitchen mapping, active/online status, current-session FCM token, and fewer than three active deliveries. It records a temporary `driver_order_alerts` row per eligible driver with an expiry of at most 120 seconds. Push disabled means these rows are `SUPPRESSED`; they do not enter the persistent inbox.

Customer and kitchen cancellations now write `ORDER_CANCELLED` only when they close an `ASSIGNED` delivery. The order change, delivery closure, status log, and outbox event commit together. The existing notification worker creates a persistent inbox item for that driver. Repeated cancellation, unassigned delivery, and rejected cancellation produce no new event.
