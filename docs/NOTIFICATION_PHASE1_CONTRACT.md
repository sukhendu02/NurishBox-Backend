# Driver notifications: Phase 1 contract and trigger map

Status: **proposed contract, not implemented**. Inspected 10 December 2026. This file records the decisions needed before the notification infrastructure and producers are built. It changes no runtime behavior.

Source requirements: `D:\Downloads\BACKEND_NOTIFICATION_IMPLEMENTATION.md`.

## 1. Current backend findings

| Area | Current behavior | Notification work |
| --- | --- | --- |
| Driver routes | Mounted at `/api/v1/driver/auth` and `/api/v1/driver/order` in `Server/app.js`. All protected routes use `driverAuth`. | Keep these prefixes. Mount the proposed inbox router at `/api/v1/driver/notifications` when implementation starts. |
| Sessions and tokens | `driverAuth` checks JWT `sub` and `sv` against `drivers.session_version`; `SUSPENDED` and `INACTIVE` get 403. `drivers.fcm_token` exists. OTP login can set a token and increments session version; logout clears it. | Bind token ownership to the current session. Remove token echo and token logging from the login response before enabling push. Add an authenticated token refresh endpoint. Pending drivers can use the inbox and token route. |
| Kitchen confirmation | `updateKitchenOrderStatusService` conditionally updates `PLACED → CONFIRMED` and `confirmedAt`; later transitions are `PREPARING` and `PREPARED`. | Write one `NEW_ORDER` outbox event in the same database transaction as the successful confirmation transition. A repeat or failed transition emits nothing. |
| Driver availability | `CONFIRMED`, `PREPARING`, and `PREPARED` orders without any delivery row are open. Driver must be `ACTIVE`, online and mapped to the kitchen; capacity is 3 active deliveries. | Push targeting uses the same eligibility rules. The current list window defaults to 12,000 hours; alert eligibility is a separate 30-minute window from `confirmedAt`. Do not silently change the list window. |
| Accept | `acceptOrderService` locks driver and order, checks mapping/capacity and existing delivery, then creates delivery and status log in one transaction. Kitchen cache is invalidated afterward. | Acceptance remains authoritative. An alert never creates a delivery; a stale alert cannot override a failed accept. |
| Customer cancellation | `cancelOrderService` locks the order, can close an assigned delivery, and writes a status log in one transaction. | If an assigned driver is affected, add `ORDER_CANCELLED` outbox in that transaction. Do not create an inbox event for an unassigned order. |
| Kitchen cancellation | `cancelKitchenOrderService` conditionally updates an order to `CANCELLED` but does not currently close an assigned delivery or use an explicit transaction. | Resolve delivery closure/log consistency and write the cancellation outbox event atomically. |
| Other cancellation | Payment confirmation and payment recovery can cancel orders. Driver active-list reads can close stale deliveries. | Inspect each path during producer implementation. Avoid duplicate cancellation events through an event-specific dedupe key and a single authoritative closure path. |
| Admin events | Driver/document/cash-deposit models exist, but no implemented admin approval, suspension, document rejection, cash deposit recording, assignment or reassignment endpoint was found in this backend. | Keep these event types in the contract; add producer hooks only when their originating transactions exist. |
| Queue/push | No Redis, BullMQ or Firebase Admin dependency or shared queue was found. | Add separate API-safe producer and worker infrastructure in later phases. |

## 2. Event catalog

| Type | Trigger | Recipient | Inbox | Android channel | Status here |
| --- | --- | --- | --- | --- | --- |
| `NEW_ORDER` | Successful kitchen `PLACED → CONFIRMED` | Each eligible driver mapped to that kitchen | No | `new_orders` | Implement first |
| `ORDER_CANCELLED` | Committed cancellation closes a live `ASSIGNED`/`PICKED_UP` delivery | Assigned driver | Yes | `updates` | Customer path exists; kitchen/other paths need integration |
| `ORDER_ASSIGNED` | Explicit admin assignment commits | New driver | Yes | `updates` | Future admin action |
| `ORDER_REASSIGNED` | Explicit admin reassignment commits | Old and new drivers, with recipient-specific copy | Yes | `updates` | Future admin action |
| `ACCOUNT_APPROVED` | Driver becomes `ACTIVE` | Affected driver | Yes | `updates` | Future admin action |
| `ACCOUNT_SUSPENDED` | Driver becomes `SUSPENDED` | Affected driver | Yes | `updates` | Future admin action; push only if session/device ownership remains safe |
| `DOCUMENT_REJECTED` | Driver document becomes `REJECTED` | Affected driver | Yes | `updates` | Future admin action |
| `CASH_DEPOSIT_RECORDED` | Cash deposit transaction commits | Affected driver | Yes | `updates` | Future admin action |

No event is emitted for a rolled-back action. `NEW_ORDER` is a transient alert; it is not stored in the inbox. All other events are persisted in the inbox even if push is disabled or the driver has no token.

## 3. Proposed driver API

These paths are **not live yet**. All require `Authorization: Bearer <driver JWT>` and derive the driver ID from `req.driver`, never from request input. Success bodies use the current driver style: top-level `success: true` with data fields. Errors should use the shared `{ success: false, error: { code, message }, timestamp }` handler; the existing authentication middleware currently returns a flat `{ success: false, code, message }` for token/session failures, so clients must support both.

| Method and path | Request | Success | Main errors |
| --- | --- | --- | --- |
| `PATCH /api/v1/driver/auth/me/fcm-token` | `{ "token": "native-fcm-token" }` to register, or `{ "token": null }` to clear | `200 { "success": true }`; never echo token | 400 invalid token, 401 stale session, 403 blocked account, 409 concurrent token transfer only if retry cannot resolve |
| `GET /api/v1/driver/notifications` | `?limit=20&before=<opaque cursor>`; max 100 | `200 { "success": true, "items": [...], "nextCursor": null, "unreadCount": 0 }` | 400 invalid cursor/limit |
| `GET /api/v1/driver/notifications/unread-count` | None | `200 { "success": true, "unreadCount": 0 }` | Auth errors |
| `POST /api/v1/driver/notifications/read` | Exactly one of `{ "ids": ["uuid"] }` (bounded, deduplicated) or `{ "all": true }` | `200 { "success": true, "unreadCount": 0 }` | 400 malformed selection |
| `DELETE /api/v1/driver/notifications` | None | `204` empty body | Auth errors |

Inbox item:

```json
{
  "id": "notification-uuid",
  "type": "ORDER_CANCELLED",
  "title": "Order update",
  "body": "An assigned order was cancelled.",
  "data": { "type": "ORDER_CANCELLED", "orderId": "order-uuid", "deliveryId": "delivery-uuid" },
  "readAt": null,
  "createdAt": "2026-12-10T08:00:00.000Z"
}
```

List order is `createdAt DESC, id DESC`. `before` is an opaque, validated encoding of that pair. Read and clear affect only the authenticated driver's rows. Mark read is idempotent. Clear removes inbox rows but **must not** remove the independent dedupe marker, so replay cannot recreate old entries.

## 4. Push payload and recipient rules

- Android uses **direct native FCM registration tokens**, not Expo push tokens. The frontend must create channels `new_orders` and `updates` with matching IDs.
- Send Firebase `notification` plus string-only `data`. Example `NEW_ORDER` data: `{ "type": "NEW_ORDER", "eventId": "recipient-event-uuid", "orderId": "order-uuid" }`. Persisted events also include `notificationId`; add `deliveryId` where applicable. Route by `type` and IDs after an authenticated API fetch. Never accept a URL from a payload.
- Use generic title/body. Never include customer name, address, phone, payment details, credentials, or token in push payloads or logs.
- A `NEW_ORDER` recipient is `ACTIVE`, online, mapped to the order kitchen, below three active deliveries, and bound to a valid current-session token. The order must be `CONFIRMED`/`PREPARING`/`PREPARED`, have no delivery row, and be within 30 minutes of `confirmedAt`. Check again immediately before send. No eligible recipient is not a permanent failure; retry bounded discovery until expiry.
- `NEW_ORDER` TTL is at most 120 seconds and no later than remaining order-alert eligibility. Use high priority only for this time-sensitive alert. Updates use normal priority. Suppress expired alerts.
- Outbox and inbox effects are durable and idempotent. FCM acceptance is not proof that the device displayed an alert. Ambiguous network outcomes can cause duplicate device alerts, so the app should dedupe by `eventId` where possible.
- `PUSH_ENABLED=false` suppresses external sends while preserving business changes and persistent inbox events. Re-enabling must not replay stale alerts.

## 5. Token and session rules

Token registration validates a bounded, nonempty opaque string or `null`, takes the authenticated current session version, and atomically transfers a token from any former owner. Logout, replacement login and revocation clear only the matching session's token. A stale request racing logout must fail. Invalid-token cleanup must compare both the stored token and session to the failed attempt; an old failure must not erase a newly registered token. Suspension push is suppressed unless the intended device can still be proven to own that token safely.

## 6. Implementation handoff and gates

1. Add env validation, Redis/BullMQ/Firebase setup, worker entrypoint and test-push tooling with push disabled by default.
2. Add reversible notification migrations/models, including token uniqueness/session binding and durable inbox/push dedupe.
3. Implement the driver endpoints above and session/token race tests.
4. Implement outbox relay, durable worker attempts, retry/lease recovery and metrics.
5. Integrate the `NEW_ORDER` producer into the kitchen confirmation transaction; then integrate cancellation paths. Add admin producers only with their real transaction implementations.
6. Test rollback, concurrency, expiry, no-token/offline drivers, Redis/FCM failure, inbox ownership and replay. Verify one push on a real Android development device before enabling production push.

**Files outside `Server/src/driverModule` required in later phases:** `Server/app.js` (new router mount), `Server/package.json`/lockfile (dependencies and worker script), database config/migrations/models, kitchen confirmation and cancellation services, customer/payment cancellation services, and possibly the shared auth/error middleware. The user requested permission before changing any of those files. This Phase 1 deliverable changes none of them.

**Frontend coordination:** Confirm these proposed paths, envelope, payload IDs, channel IDs, and inbox item shape with the driver app developer before implementing its client. No frontend file is changed in Phase 1.
