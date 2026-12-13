# Driver notifications: implemented backend contract

Updated 12 December 2026. This document describes the routes and behavior currently implemented in `Server`. It is the handoff for the driver app.

## 1. Before testing on a phone

- The API server and background worker are separate processes: run `npm start` and `npm run worker` in separate terminals. PostgreSQL and Redis must be available.
- The API currently listens on port `3000` from `Server/.env`. A physical phone must use the computer's Wi-Fi IP, for example `http://192.168.29.88:3000/api/v1/driver` on the current local network. `localhost` on the phone is the phone, not this computer. The IP may change.
- Server push needs `FIREBASE_SERVICE_ACCOUNT_PATH` pointing to the server-side service account JSON and `PUSH_ENABLED=true` in the **worker** environment. Restart the worker after changing the flag. Keep the private key out of the app and Git.
- **Expo Go cannot receive remote push in current Expo SDKs.** Install an Android development build with `expo-notifications` and the app's Firebase `google-services.json`. The Firebase Android app package must match the build. See [Expo's development build FAQ](https://docs.expo.dev/develop/development-builds/faq/) and [FCM setup](https://docs.expo.dev/push-notifications/fcm-credentials/).
- The frontend must send a **native FCM token** from `Notifications.getDevicePushTokenAsync()`. An `ExpoPushToken` from `getExpoPushTokenAsync()` will not work with this backend's direct Firebase sender. See [Expo's FCM guide](https://docs.expo.dev/push-notifications/sending-notifications-custom/).

## 2. Authentication and FCM token

API prefix: `/api/v1/driver`. All notification routes require `Authorization: Bearer <driver JWT>`. The server gets the driver ID from the JWT and current session; do not send a driver ID in requests. `PENDING` drivers may use the inbox and token route. `SUSPENDED` and `INACTIVE` drivers receive 403 from the auth middleware.

| Route | Request | Response | Use |
| --- | --- | --- | --- |
| `POST /auth/verify-otp` | `{ "mobile": "...", "otp": "...", "deviceId": "...", "fcmToken": "native-token" }` | `200 { "success": true, "message": "Login success", "result": { "token": "driver-jwt", "driver": { ... } } }` | `fcmToken` is optional. Login starts a new single-device session and binds the supplied token to it. The response never returns the FCM token. |
| `PATCH /auth/me/fcm-token` | `{ "token": "native-token" }` or `{ "token": null }` | `200 { "success": true }` | Register a token after login, refresh it when FCM rotates it, or clear it. This is the preferred route if the token is not ready at OTP login. |
| `POST /auth/logout` | Bearer JWT | `200 { "success": true, "message": "Logged out successfully" }` | Clears the bound FCM token and ends the session if logout succeeds. Logout can return 409 while active deliveries remain. |

The token must be a nonempty string with no leading or trailing whitespace and at most 2048 UTF-8 bytes. Do not send a token obtained for a different Firebase Android app. A new login invalidates that driver's previous JWT session and replaces its token binding. The worker checks that the token still belongs to the current `sessionVersion` before sending. If FCM reports a token as unregistered, the worker clears it only if the same driver and session still own that exact token.

**Frontend order:** request notification permission, create Android channels `new_orders` and `updates`, obtain the native token, log in, then register/update the token. Repeat token registration when the app starts with a valid session or when the token changes. Never log the token.

## 3. Inbox API

The paths below are relative to `/api/v1/driver` and require the Bearer JWT. They return only the authenticated driver's data. `NEW_ORDER` is a temporary push alert and **does not appear in the inbox**.

| Method and path | Request | Success |
| --- | --- | --- |
| `GET /notifications?limit=20&before=<cursor>` | `limit` optional, integer 1–100, default 20. `before` optional; use the exact `nextCursor` from the previous page. | `200 { "success": true, "items": [...], "nextCursor": null, "unreadCount": 0 }` |
| `GET /notifications/unread-count` | No body. | `200 { "success": true, "unreadCount": 0 }` |
| `POST /notifications/read` | Exactly one of `{ "ids": ["notification-uuid"] }` (1–100 IDs) or `{ "all": true }`. | `200 { "success": true, "unreadCount": 0 }` |
| `DELETE /notifications` | No body. | `204` with no body. |

Example inbox item:

```json
{
  "id": "c87dfa52-3901-4e15-9711-71e7bc43e79a",
  "type": "ORDER_CANCELLED",
  "title": "Order update",
  "body": "An assigned order was cancelled.",
  "data": {
    "type": "ORDER_CANCELLED",
    "eventId": "eb4794ea-7b82-4095-8cbb-84d348195334",
    "notificationId": "c87dfa52-3901-4e15-9711-71e7bc43e79a",
    "orderId": "748df1d6-3a91-44fb-9b95-d43a70772586",
    "deliveryId": "f5c96c88-c6e7-4890-a8e8-bf1048ea364f"
  },
  "readAt": null,
  "createdAt": "2026-12-12T10:00:00.000Z"
}
```

Items are ordered by `createdAt DESC, id DESC`. `readAt` is an ISO timestamp or `null`. `unreadCount` counts all unread items, not just the current page. `nextCursor: null` means there are no more pages. Mark-read is idempotent and ignores IDs owned by other drivers. Clearing deletes inbox rows only; a replay cannot recreate cleared items.

## 4. Push event behavior

| Event | Implemented producer | Recipient and destination | Android channel |
| --- | --- | --- | --- |
| `NEW_ORDER` | Kitchen changes an order from `PLACED` to `CONFIRMED`. The outbox event commits with that status change. | Eligible active, online drivers mapped to the kitchen, with a token bound to the current session, fewer than three active deliveries, and an untaken order within 30 minutes of confirmation. Temporary push alert only; no inbox row. | `new_orders` |
| `ORDER_CANCELLED` | Customer or kitchen cancellation closes an `ASSIGNED` delivery. The outbox event commits with the order change, delivery closure, and status log. | That assigned driver. Persistent inbox item is created even with no token or push disabled; push is attempted only when enabled and a current token exists. | `updates` |

Failed or repeated cancellation, an unassigned order, and an already picked-up delivery do not produce a new cancellation event. The worker rechecks the order and driver before sending `NEW_ORDER`; accepting or cancelling the order can make an alert stale. An alert never assigns an order. The driver must still call the normal accept API, which enforces availability.

The worker understands generic inbox templates for `ORDER_ASSIGNED`, `ORDER_REASSIGNED`, `ACCOUNT_APPROVED`, `ACCOUNT_SUSPENDED`, `DOCUMENT_REJECTED`, and `CASH_DEPOSIT_RECORDED`, but **no business action currently produces those events**. The frontend should support their `type` values without expecting them yet.

## 5. FCM payload and app behavior

Firebase sends both a visible `notification` (`title`, `body`) and string-only `data`. The payload contains IDs and event type; it contains no customer name, phone, address, payment details, or URL.

```json
{ "type": "NEW_ORDER", "eventId": "recipient-event-uuid", "orderId": "order-uuid" }
```

```json
{ "type": "ORDER_CANCELLED", "eventId": "outbox-event-uuid", "notificationId": "inbox-item-uuid", "orderId": "order-uuid", "deliveryId": "delivery-uuid" }
```

`NEW_ORDER` uses Android high priority and a TTL of at most 120 seconds, further shortened by the order's eligibility window. Updates use normal priority and a one-hour TTL. The Android notification channel IDs must be exactly `new_orders` and `updates`.

On receipt or tap, treat `type` and IDs as hints. For `NEW_ORDER`, fetch the current available orders and open the matching order if it still exists; accept through the existing order API. For persistent updates, refresh the inbox and current order state, then mark the item read when the user opens it. Do not navigate to a URL supplied by a notification. Configure foreground presentation and notification-tap listeners in the app.

## 6. Errors and delivery meaning

- Protected routes return `401` for a missing, invalid, or stale driver JWT and `403` for blocked accounts. The auth middleware uses `{ "success": false, "code": "...", "message": "..." }`.
- Validation and service errors use `{ "success": false, "error": { "code": "...", "message": "..." }, "timestamp": "..." }`. Normalize with `body.error?.code ?? body.code`.
- Invalid inbox limit, cursor, read selection, or FCM token returns 400. Rate limits return 429 with `Retry-After`; Redis outage can return 503. A network failure has no HTTP response and is separate from these statuses.
- `SENT` means Firebase accepted the message; it does not prove the phone displayed it. A transient FCM failure is retried; an invalid token is cleared conditionally. When `PUSH_ENABLED=false`, attempts become `SUPPRESSED` and **will not be replayed later**. Persistent inbox items remain available.

## 7. Current local diagnosis and remaining work

At the 12 December 2026 check: API `/health` returned 200 on port 3000; driver auth routes responded over the computer's Wi-Fi IP; one `NEW_ORDER` outbox event was `PENDING`; the notification queue reported **zero workers**; the inbox and alert tables had zero rows; and `PUSH_ENABLED` was false. That pending event cannot produce a visible push in this state. `NEW_ORDER` also never appears in the inbox by design.

To test real push: install an Android development build with the app's `google-services.json`, register its native FCM token, make the driver `ACTIVE` and online with a kitchen mapping and fewer than three active deliveries, set `PUSH_ENABLED=true`, start `npm run worker`, then confirm a **fresh** order. Check Bull Board and the outbox/alert status if delivery fails. A real device send has not yet been verified.

If the phone says it cannot reach the API, first open `http://<computer-wifi-ip>:3000/health` in the phone browser. If it fails, check same Wi-Fi and Windows firewall; if it succeeds, check the app's exact API base URL and port. Expo's tunnel serves the development app but does not automatically tunnel this backend API. See [Expo network troubleshooting](https://docs.expo.dev/troubleshooting/development-server-connection/).
