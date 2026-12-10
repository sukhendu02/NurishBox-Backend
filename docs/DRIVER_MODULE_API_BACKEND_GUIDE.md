# NurishBox driver module: API and backend developer guide

Verified against the `Server` source on 8 December 2026. This is a reference for web, mobile, and backend maintainers. **Current** means implemented in this repository; **planned/gap** means there is no callable endpoint yet. Example IDs, names, amounts, and timestamps below are illustrative.

## 1. Quick start

The driver API is served by the existing Express server at the same host as the customer and kitchen APIs:

```text
{SERVER_ORIGIN}/api/v1/driver/auth/...
{SERVER_ORIGIN}/api/v1/driver/order/...
```

Use JSON request bodies and `Content-Type: application/json`. After OTP verification, send `Authorization: Bearer <result.token>` on every protected request. Path `:id` in order routes means **order ID**, not delivery ID or order number. The API returns JSON; timestamps are ISO instants. Amounts are INR, represented as JSON numbers in most driver responses. `GET /order/:id/details` returns order amount fields directly from Sequelize, so those may be decimal strings.

The current driver token is valid for 30 days, has no refresh endpoint, and is invalidated when the driver logs in again or logs out. A second device login resets `isOnline` to `false` and invalidates the first device's token. Store a native-app token in platform secure storage. A web client should avoid persistent browser storage of this long-lived token; if it is lost or expires, restart OTP login. Do not use customer or kitchen tokens on these routes.

## 2. Driver flow

```text
Pre-registered driver (PENDING/ACTIVE)
  -> send OTP -> verify OTP -> token + offline profile
  -> ACTIVE driver goes online -> list available orders
  -> accept order -> ASSIGNED delivery
  -> kitchen prepares -> pickup -> PICKED_UP delivery, OUT_FOR_DELIVERY order
  -> deliver -> DELIVERED delivery/order, COD collected if applicable
  -> history / stats / cash summary -> go offline -> logout
```

A driver must already exist in `drivers`; there is no self-registration endpoint. A `PENDING` driver can authenticate and view a profile, but cannot go online or accept an order. An `ACTIVE` driver also needs an active `driver_kitchens` mapping and `isOnline: true` before orders appear. One driver may be mapped to multiple kitchens. The maximum is **three** concurrent `ASSIGNED` or `PICKED_UP` deliveries.

The client should refresh `GET /order/active` after acceptance, pickup, delivery, app resume, and any order cancellation. `cancelledOrders` reports assignments closed because the underlying order was cancelled/refunded/delivered. Do not assume an accepted order remains available just because it is in an old `GET /available` response: acceptance rechecks state in a transaction.

## 3. Endpoint index

All routes below are **current**. Authentication is required unless shown as public.

| Method | Path after `/api/v1/driver` | Auth | Purpose |
| --- | --- | --- | --- |
| POST | `/auth/send-otp` | Public | Request OTP for a registered mobile. |
| POST | `/auth/verify-otp` | Public | Verify OTP and start a driver session. |
| GET | `/auth/profile` | Bearer | Driver, documents, and active kitchen mappings. |
| PATCH | `/auth/me/status` | Bearer | Go online or offline. |
| POST | `/auth/logout` | Bearer | End session and go offline. |
| GET | `/order/available` | Bearer, ACTIVE | Available orders from mapped kitchens. |
| GET | `/order/active` | Bearer | Assigned or picked-up deliveries. |
| POST | `/order/accept/:id` | Bearer, ACTIVE + online | Accept an order. |
| GET | `/order/:id/details` | Bearer, assigned driver | Full order/delivery detail. |
| POST | `/order/:id/pickup` | Bearer, assigned driver | Mark picked up. |
| POST | `/order/:id/deliver` | Bearer, assigned driver | Complete delivery and record COD. |
| GET | `/order/stats` | Bearer | Today/week/month delivery totals. |
| GET | `/order/history` | Bearer | Paginated completed deliveries. |
| GET | `/order/cash/summary` | Bearer | Read-only COD balance and past deposits. |

### Authentication

#### `POST /auth/send-otp`

Request: `{ "mobile": "9876543210" }`. Mobile must match a ten-digit Indian number beginning with 6, 7, 8, or 9. The driver row must exist. Successful response:

```json
{ "success": true, "message": "OTP sent successfully", "result": { "message": "OTP sent successfully" } }
```

The service stores a bcrypt hash of a six-digit OTP, valid for five minutes. It allows at most five verification attempts per OTP and ten send requests per mobile per rolling ten minutes. A missing driver returns 404. A blocked driver (`SUSPENDED`/`INACTIVE`) receives the generic success response without a new OTP. **There is currently no SMS delivery integration**: the generated OTP is logged to the server console. This must be replaced before real driver login is deployed.

#### `POST /auth/verify-otp`

Request:

```json
{ "mobile": "9876543210", "otp": "123456", "deviceId": "stable-device-id", "fcmToken": "optional-push-token" }
```

`otp` and `deviceId` are required by the service; `fcmToken` is optional. On success, the outer response is `{ "success": true, "message": "Login success", "result": { ... } }`. `result` contains `token`, `deviceId`, `fcmToken`, `message`, `expiresAt`, `attempts`, `success`, and a `driver` model object. Treat `result.token` as the credential. The `driver` object currently comes from the full model, so clients should use `GET /auth/profile` for display fields and never log or persist the entire login response. Verification consumes the OTP, increments `driver.sessionVersion`, sets device/FCM values, and sets the driver offline.

Wrong OTP returns 401 and increments attempts. Missing/expired/used OTP returns 404. Too many attempts returns 429. A suspended or inactive driver cannot complete login.

#### `GET /auth/profile`

Response: `{ "success": true, "profile": { ... } }`. `profile` includes `id`, `name`, `mobile`, `status`, `isOnline`, `vehicleType`, `vehicleNumber`, `rating` (number or `null`), `ratingCount`, `lastSeenAt`, `verifiedAt`, `createdAt`, `updatedAt`, `documents`, and `kitchens`. Each document includes `id`, `docType`, `docNumber`, `fileUrl`, `expiryDate`, `status`, `remarks`, `verifiedAt`, `createdAt`, `updatedAt`. Each kitchen includes `id`, `name`, `contactPhone`, address fields, `latitude`, and `longitude`. Only **active** `driver_kitchens` mappings are included. Handle empty arrays.

#### `PATCH /auth/me/status`

Request: `{ "isOnline": true }` or `{ "isOnline": false }`; a JSON boolean is required. Response: `{ "success": true, "message": "You are online", "isOnline": true }` (or the offline equivalent). Going online requires `ACTIVE` status. Going offline returns 409 while an `ASSIGNED` or `PICKED_UP` delivery exists. Repeating the current state succeeds.

#### `POST /auth/logout`

Request body: none. Response: `{ "success": true, "message": "Logged out successfully" }`. Logout returns 409 with an active delivery. Otherwise it clears device/FCM fields, sets offline, increments `sessionVersion`, and invalidates the token. Remove the token from the client after success. If it was invalidated elsewhere, clear it on 401 and start login again.

### Finding and completing orders

#### `GET /order/available`

Optional query: `lat` (-90 to 90), `lng` (-180 to 180), `sort=nearest`. Send both coordinates together. `sort=nearest` requires coordinates. Default sort is oldest order first. Response:

```json
{
  "success": true,
  "isOnline": true,
  "canAccept": true,
  "activeCount": 1,
  "maxActive": 3,
  "orders": [
    {
      "orderId": "order-uuid",
      "orderNumber": "NB-123",
      "kitchen": { "id": "kitchen-uuid", "name": "Central", "address": "1 Main St, Bhopal", "lat": 23.2, "lng": 77.4 },
      "dropArea": "Bhopal 462001",
      "dropLat": 23.21,
      "dropLng": 77.41,
      "distanceKm": 1.4,
      "driverToKitchenKm": 2.1,
      "paymentMode": "COD",
      "codAmount": 210,
      "kitchenStatus": "PREPARED",
      "itemsCount": 2,
      "createdAt": "2026-12-08T08:00:00.000Z",
      "waitingMinutes": 4
    }
  ]
}
```

Available orders come from active kitchen mappings, have kitchen status `CONFIRMED`, `PREPARING`, or `PREPARED`, and have no delivery row yet. An offline driver gets `orders: []` plus accurate counts. `canAccept` becomes false at three active deliveries, but the service may still return orders; disable Accept in the UI. The list is capped at 50 orders **per kitchen**, has no pagination, and uses a short in-process cache (default three seconds). It includes only a drop area, not the full address or customer phone. Distances are straight-line estimates, not road travel times; `driverToKitchenKm` is `null` without caller coordinates.

#### `GET /order/active`

Response: `{ "success": true, "orders": [...], "cancelledOrders": [...] }`. Each active card includes `deliveryId`, `orderId`, `orderNumber`, `deliveryStatus`, `kitchenStatus`, `canPickup`, `kitchen` (`id`, `name`, `address`, `lat`, `lng`, `phone`), `drop` (`address`, `lat`, `lng`, `customerName`, `customerMobile`), `paymentMode`, `codAmount`, `itemsCount`, `specialInstr`, `assignedAt`, and `pickedUpAt`. `cancelledOrders` entries contain `orderId` and `orderNumber`. Full customer details appear only after assignment. The endpoint may close a stale active delivery whose order is already terminal, so it is not a purely read-only query.

#### `POST /order/accept/:id`

Request body: none. Success response: `{ "success": true, "message": "Order accepted", "delivery": { ... } }`. `delivery` is the created Sequelize delivery record; use `delivery.id` for local display and `orderId` for the next API calls. Acceptance requires `ACTIVE`, online, active mapping to the order's kitchen, an open kitchen status, fewer than three active deliveries, and no delivery already created for this order. The transaction locks driver and order, snapshots drop/customer/payment data, creates `ASSIGNED`, and writes a delivery status log. If another driver wins, expect 409 and refresh lists. **Accept is not an idempotent retry endpoint**; after an uncertain network failure, check `/order/active` before trying again.

#### `GET /order/:id/details`

Response: `{ "success": true, "order": { ... } }`; only the assigned driver can load it. The `order` object contains `deliveryId`, `orderId`, `orderNumber`, `deliveryStatus`, `kitchenStatus`, `canPickup`, `kitchen`, `drop`, `payment: { mode, codAmount, codCollectedAmount }`, `items`, `specialInstr`, `amounts: { subtotal, deliveryFee, discount, tax, total }`, `timeline: { assignedAt, pickedUpAt, deliveredAt }`, and `cancelReason`. `items` are raw `order_items` rows. The endpoint can close an active delivery when the underlying order has reached a terminal status.

#### `POST /order/:id/pickup`

Optional request: `{ "lat": 23.2, "lng": 77.4 }`. Coordinates are audit data; there is no geofence rejection. Valid ranges apply when supplied. By default pickup requires the order to be `PREPARED` (or already `OUT_FOR_DELIVERY`). The `DRIVER_REQUIRE_PREPARED=false` setting additionally permits `PREPARING`. Success response:

```json
{ "success": true, "message": "Order picked up", "alreadyPickedUp": false,
  "delivery": { "id": "delivery-uuid", "orderId": "order-uuid", "status": "PICKED_UP", "pickedUpAt": "2026-12-08T08:12:00.000Z" } }
```

This transaction marks the delivery `PICKED_UP`, moves the order to `OUT_FOR_DELIVERY` if needed, and appends a status log. A repeat call after pickup or delivery succeeds with `alreadyPickedUp: true`. A cancelled order or unready food returns 409; refresh `/order/active` and details.

#### `POST /order/:id/deliver`

For COD, send the **exact** collected amount from the delivery snapshot, plus optional audit coordinates:

```json
{ "collectedAmount": 210, "lat": 23.21, "lng": 77.41 }
```

For an online order, omit `collectedAmount` or send zero. A positive amount is rejected. Success response:

```json
{ "success": true, "message": "Order delivered", "alreadyDelivered": false,
  "delivery": { "id": "delivery-uuid", "orderId": "order-uuid", "orderNumber": "NB-123",
    "status": "DELIVERED", "paymentMode": "COD", "codAmount": 210,
    "codCollectedAmount": 210, "deliveredAt": "2026-12-08T08:35:00.000Z" } }
```

Delivery requires `PICKED_UP` and a live order. COD comparison is done in integer paise. The transaction records collection, marks the order and delivery `DELIVERED`, marks the COD payment `PAID` when its row exists, and appends a status log. A repeat after success returns 200 with `alreadyDelivered: true`; it does not collect twice. Missing or mismatched COD amount returns 400. Trying to deliver before pickup or after cancellation returns 409.

### Reporting and cash

#### `GET /order/stats`

Response shape: `{ "success": true, "timezone": "Asia/Kolkata", "asOf": "...", "today": { "since": "...", "orders": 2, "codCollected": 420, "avgDeliveryMinutes": 25.5 }, "week": { ... }, "month": { ... } }`. Only delivered rows count. Day, week (Monday start), and month use Indian calendar boundaries. `avgDeliveryMinutes` is assignment-to-delivery time, or `null` when no orders. `codCollected` is cash collected, **not driver earnings**.

#### `GET /order/history`

Optional query: `from=YYYY-MM-DD`, `to=YYYY-MM-DD`, `status=DELIVERED|CANCELLED`, `page=1`, `limit=20`. Dates are interpreted as Indian calendar days; `to` includes the full requested day. Without dates, the range is the previous 30 days. Maximum range is 90 days; maximum page size is 50. Response has `{ success, range: { from, to }, page, limit, total, totalPages, items }`. Each item has `deliveryId`, `orderId`, `orderNumber`, `status`, `paymentMode`, `codAmount`, `codCollectedAmount`, `dropAddress`, `completedAt`, `minutesTaken`, `cancelReason`. Cancelled rows are dated by their update time. Handle `totalPages: 0` for an empty history.

#### `GET /order/cash/summary`

Response has `{ success, cashInHand, pendingOrdersCount, oldestPendingAt, byKitchen, pendingOrders, pendingListTruncated, recentDeposits }`. A pending COD delivery is `DELIVERED`, has `codCollectedAmount`, and has no `cashDepositId`. `byKitchen` entries contain kitchen ID/name, amount, order count, and oldest collection time. `pendingOrders` includes delivery/order IDs, order number, kitchen, amount, and collection time; it is limited to 100 rows, so use `pendingListTruncated`. `recentDeposits` includes the latest 20 deposit rows with amount, kitchen, order count, date, and note.

This endpoint is **read-only**. There is no driver cash handover or deposit creation API. The current `cash_deposits` schema requires one `kitchenId` per record, although drivers can carry cash from several company outlets. The central admin app design calls for one verified cross-outlet handover and a schema/API update; do not present this response as proof that cash was handed over.

## 4. Errors and client handling

For the complete per-endpoint error catalog and recommended frontend copy, see [driver error handling](DRIVER_MODULE_ERROR_HANDLING.md).

Driver authentication middleware sends a flat error: `{ "success": false, "code": "NO_TOKEN", "message": "Login required" }`. Its codes include `NO_TOKEN` (401), `TOKEN_INVALID` (401), `SESSION_EXPIRED` (401), `ACCOUNT_BLOCKED` (403), and `NOT_ACTIVE` (403; active guard exists but is not mounted on the current routes). Service/controller errors pass through the global handler and use `{ "success": false, "error": { "code": "...", "message": "..." }, "timestamp": "..." }`. Common codes are `BAD_REQUEST` (400), `UNAUTHORIZED` (401), `FORBIDDEN` (403), `NOT_FOUND` (404), `CONFLICT` (409), and `RATE_LIMITED` (429). Some database/unknown errors may return 5xx. Use HTTP status plus `body.error?.code ?? body.code`; display `body.error?.message ?? body.message`. Do not parse error text as a state machine; use status/code and refresh the current state.

| Situation | Client action |
| --- | --- |
| 401 missing/invalid/expired/session changed | Clear token and start OTP login. |
| 403 account blocked or pending | Show account status from profile if available; do not retry in a loop. |
| 409 accept race or stale order | Refresh available/active lists. |
| 409 pickup/deliver state conflict | Refresh detail and active list; show current status. |
| 400 invalid COD or coordinates | Keep screen open and correct the input. |
| 429 OTP rate limit | Wait; avoid immediate automatic resends. |
| Network failure after accept/pickup/deliver | Query `/order/active` or `/:id/details` before repeating. Pickup and deliver are retry-safe after success; accept is not. |

## 5. Minimal client integration example

```js
const baseUrl = `${SERVER_ORIGIN}/api/v1/driver`;

async function driverRequest(path, { token, method = 'GET', body } = {}) {
  const response = await fetch(`${baseUrl}${path}`, {
    method,
    headers: {
      ...(body === undefined ? {} : { 'Content-Type': 'application/json' }),
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    ...(body === undefined ? {} : { body: JSON.stringify(body) }),
  });
  const data = await response.json();
  if (!response.ok) {
    const error = new Error(data.error?.message ?? data.message ?? 'Request failed');
    error.status = response.status;
    error.code = data.error?.code ?? data.code;
    throw error;
  }
  return data;
}

await driverRequest('/auth/send-otp', { method: 'POST', body: { mobile } });
const login = await driverRequest('/auth/verify-otp', {
  method: 'POST', body: { mobile, otp, deviceId },
});
const token = login.result.token;
await driverRequest('/auth/me/status', { token, method: 'PATCH', body: { isOnline: true } });
const { orders } = await driverRequest('/order/available', { token });
```

For a browser driver app on a different origin, the current server CORS allowlist in `app.js` must include that origin. Native app requests are not governed by browser CORS. Never put `DRIVER_JWT_SECRET` in a client.

## 6. Backend ownership and maintenance

| Concern | Source |
| --- | --- |
| Route mounts | `app.js` |
| Driver auth route/controller/service | `src/driverModule/auth/{route,controller,service}/` |
| Driver order route/controller/service | `src/driverModule/order/{route,controller,service}/` |
| Bearer verification and session version | `src/middleware/driverAuth.js` |
| Models | `src/models/{driver,driverOtp,driverDocument,driverKitchen,delivery,deliveryStatusLog,cashDeposit,order,payment}.js` |
| Shared status constants | `src/constant/orderStatus.js` |
| IST date parsing | `src/utils/driver/isoDates.js` |
| Database migrations | `src/migrations/` via `npm run db:migrate` |
| Driver tests | `test/unit/driver/` and `test/integration/driver/driverSchema.test.js` |

Important invariants:

- Do not create a second delivery for an order. `deliveries.order_id` is unique; accept locks driver/order and checks existing delivery. Recheck in the transaction even when the available-list cache says an order is open.
- Keep `ASSIGNED` and `PICKED_UP` in `ACTIVE_DELIVERY_STATES`; they gate max-active, offline, logout, and active screens. Update every dependent path when statuses change.
- Order cancellation, pickup, and delivery touch overlapping rows. Pickup locks **order then delivery**, but delivery currently locks **delivery then order**. Review and standardize lock order before changing concurrent transitions; add a database concurrency test for cancellation versus delivery.
- Pickup and delivery write `delivery_status_logs` in the same transaction as status changes. Cancellation may close an assignment in `/active` or `/details`; retain these logs and avoid silently deleting deliveries.
- `resolvePaymentMode` converts the selected payment/order into `ONLINE` or `COD` and a COD amount at accept time. The delivery snapshot is what the driver must collect; later address/order edits must not rewrite it.
- The available-list cache is in memory per server process, default three seconds. Acceptance invalidates its kitchen's cache after commit, but other instances may briefly show the stale card. The accept transaction is the authority.
- Stats/history use IST boundaries. `AVAILABLE_WINDOW_HOURS` defaults to 12000 and list size to 50 per kitchen; review these settings before tuning availability or pagination.

Environment variables used here: `DATABASE_URL` and `DRIVER_JWT_SECRET` are required for the backend; `DRIVER_REQUIRE_PREPARED` defaults to true, `AVAILABLE_WINDOW_HOURS` defaults to 12000, and `AVAILABLE_CACHE_TTL_MS` defaults to 3000. Set them on the server, never in a driver app.

## 7. Missing APIs and known limitations

1. **Registration/verification:** No public or admin driver registration, document upload/review, driver activation/suspension, or driver-to-kitchen mapping endpoint exists. The models support those records, but they must be provisioned outside the current driver API. See [admin app developer guide](ADMIN_PANEL_DEVELOPER_GUIDE.md).
2. **OTP transport:** OTP is printed to server logs rather than sent by SMS. Login responses also expose a full `Driver` model and debug logs include sensitive auth data. Replace these before production use.
3. **Notifications and location:** `fcmToken` is stored at login, but no update-token endpoint or push delivery is implemented. Pickup/delivery coordinates are optional audit values; there is no continuous driver location update/tracking endpoint.
4. **Cash handover:** Cash summary exists, but there is no deposit creation/confirmation, central settlement, or reconciliation API.
5. **Driver actions:** No reject/unassign/reassign action, delivery proof/OTP, or incident reporting endpoint exists. Do not add buttons for them until backend contracts exist.
6. **Authorization detail:** Current routes mount `driverAuth` but not `requireActive`; service checks explicitly enforce `ACTIVE` for available/accept and online toggle. Review whether pickup/deliver need an explicit active-status policy for a driver whose account status changes mid-delivery.
7. **Validation/response consistency:** Pickup/deliver validate each optional coordinate independently but do not require the pair; error responses have two shapes; order detail returns raw item rows. Tighten these only with coordinated client contract changes.

## 8. Testing and change checklist

Run `npm run test:unit` for the repository's explicit unit-test list, including the driver tests. Run `npm run test:db` only with `DATABASE_URL` pointing to an intended test database: that script includes integration flows beyond the read-only driver schema check. For new state-changing behavior, add integration tests for transaction rollback, concurrent accepts, cancellation versus pickup/delivery, duplicate pickup/delivery, exact COD collection, and multi-kitchen mapping. Do not use a production database for write-flow tests.

Before changing an endpoint, update this guide and any app contract, verify the exact success/error JSON, and test an old client against compatible backend behavior. The current API has no versioned driver-specific schema beyond `/api/v1`; incompatible changes require a coordinated app release.
