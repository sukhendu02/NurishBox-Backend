# Driver notification data model

The inbox API, outbox relay, and persistent inbox worker are active. Kitchen confirmation produces `NEW_ORDER` events and the worker records temporary eligible-driver alerts. Customer and kitchen cancellations produce `ORDER_CANCELLED` events for assigned drivers. The Firebase sender is configured but disabled locally until `PUSH_ENABLED=true`.

| Table | Purpose | Duplicate guard |
| --- | --- | --- |
| `notification_outbox` | Business event waiting to be published to BullMQ | `dedupe_key` |
| `driver_notifications` | Persistent driver inbox | `(driver_id, event_id)` |
| `driver_order_alerts` | Temporary new-order alert per driver | `(order_id, driver_id)` |
| `notification_push_attempts` | Durable per-driver push and inbox-creation state | `(event_id, driver_id)` |

The relay will move outbox rows `PENDING → PROCESSING → PUBLISHED`. A failed publish becomes `PENDING` with a later `next_attempt_at`, or `FAILED` when retries are exhausted. An expired lease makes `PROCESSING` work reclaimable.

Push and order-alert attempts will move `PENDING → PROCESSING → SENT` when FCM accepts the message. Transient failures move to `RETRYABLE`; permanent failures to `FAILED`. `SUPPRESSED`, `EXPIRED`, and `SKIPPED` are terminal outcomes. `SENT` means FCM accepted the request, not that the device displayed it.

`notification_push_attempts.inbox_created_at` records that an inbox item was created. Clearing `driver_notifications` leaves this row in place so replay cannot recreate a cleared item. The worker sets the marker and creates the inbox item in one database transaction. With push disabled, the attempt status is `SUPPRESSED`.

All timestamps are stored as PostgreSQL timestamps with time zone and should be treated as UTC. Retention must keep dedupe rows longer than any replay window and never delete active or retryable work.
