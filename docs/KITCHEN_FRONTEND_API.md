# Kitchen API contract for frontend

Based on the current kitchen routes, controllers, and services. Base path: **`/api/v1/kitchen`**. Send JSON for request bodies. All endpoints except login, refresh, and register require `Authorization: Bearer <accessToken>`. The server takes the kitchen ID from the token's kitchen user; the frontend must not send a kitchen ID to select another kitchen.

## Shared behavior

- Success responses use HTTP `200` and `success: true`, except the unimplemented registration endpoint.
- Error responses usually look like `{ "success": false, "error": { "code": "BAD_REQUEST", "message": "..." }, "timestamp": "2026-12-15T...Z" }`. Some errors include `error.details`. The login device conflict has a different shape, shown below.
- `401`: missing, invalid, or expired access token. `403`: inactive kitchen user or an order/inventory item owned by another kitchen. `400`: bad input or invalid transition. `404`: missing resource. `409`: active login on another device or stale order status. `429`: rate limit; read `Retry-After` seconds. `503`: limiter/Redis unavailable.
- Money stored as PostgreSQL `DECIMAL` normally arrives as a **string** (`"190.00"`). Dates normally arrive as ISO strings or `null`. Treat nullable nested objects as optional.
- Order and product lists return `{ pagination: { total, page, limit, totalPages } }`; default page is `1`, limit is `20`. Notifications use a cursor instead of page numbers.
- General rate limit: **300 requests per 15 minutes per IP**. Login also has **10 requests per 10 minutes per IP**.
- The access token lasts **1 minute**. The refresh token lasts **7 days** and is sent in the login response body. Refresh returns a new access token only; keep the original refresh token until logout or expiry. If refresh fails, clear auth and show login. Logout revokes refresh but the current access token can remain valid until it expires.

## Authentication

| Method | Path | Body | Success |
| --- | --- | --- | --- |
| `POST` | `/auth/login` | `{ kitchenCode, password, deviceId?, deviceLabel?, confirmKick? }` | `{ success, accessToken, refreshToken, kitchen, result }` |
| `POST` | `/auth/refresh` | `{ refreshToken }` | `{ success, accessToken, kitchen, result }` |
| `POST` | `/auth/logout` | none; Bearer token required | `{ success: true, loggedOut: true }` |
| `POST` | `/auth/register` | not available | HTTP `501 NOT_IMPLEMENTED` |

`kitchen` is `{ id, kitchenCode, role }`, where role is `kitchen_default`, `staff`, or `manager`. The `result` property duplicates the token/kitchen data; frontend can use the top-level fields. Login requires `kitchenCode` and `password`; device fields are optional.

Example login request and success response:

```json
{ "kitchenCode": "NB-BPL-01", "password": "<password>", "deviceId": "tablet-1", "deviceLabel": "Kitchen tablet" }
```

```json
{
  "success": true,
  "accessToken": "<jwt>",
  "refreshToken": "<opaque-token>",
  "kitchen": { "id": "<kitchen-uuid>", "kitchenCode": "NB-BPL-01", "role": "kitchen_default" },
  "result": {
    "accessToken": "<jwt>",
    "refreshToken": "<opaque-token>",
    "kitchen": { "id": "<kitchen-uuid>", "kitchenCode": "NB-BPL-01", "role": "kitchen_default" }
  }
}
```

If another session is active, login returns **HTTP 409**:

```json
{
  "conflict": true,
  "activeSession": {
    "deviceLabel": "Kitchen tablet",
    "loggedInSince": "2026-12-15T08:00:00.000Z"
  }
}
```

Ask the user to continue on this device, then retry login with `confirmKick: true`. The previous session is revoked. The existing `/auth/profile` controller is **not routed** and cannot be called by the frontend.

## Orders

All paths below start with `/orders`. Order status values are `PENDING`, `PLACED`, `CONFIRMED`, `PREPARING`, `PREPARED`, `OUT_FOR_DELIVERY`, `DELIVERED`, `CANCELLED`, and `REFUNDED`.

| Method | Path | Purpose | Query/body |
| --- | --- | --- | --- |
| `GET` | `/orders` | Live kitchen order queue, oldest first | `status` comma-separated; `page`, `limit` |
| `GET` | `/orders/all` | Historical/all orders, newest first by default | `status`, `paymentMethod`, `search`, `sortBy`, `sortDir`, `startDate`, `endDate`, `page`, `limit` |
| `GET` | `/orders/:id` | One kitchen order | none |
| `GET` | `/orders/:id/token` | Print an 80 mm kitchen order token PDF | none |
| `PATCH` | `/orders/:id/status` | Advance one status | `{ "status": "CONFIRMED" }` |
| `PATCH` | `/orders/:id/cancel` | Cancel before dispatch | `{ "cancelReason": "OUT_OF_STOCK" }` |

### `GET /orders` live queue

Returns `{ success: true, orders: LiveOrder[], pagination }`. Orders in `PENDING` are always excluded, even if requested in `status`. A status filter such as `status=PLACED,CONFIRMED` is supported. Each `LiveOrder` has:

- `id`, `orderNumber`, `status`, `totalAmt`, `specialInstr`, `placedAt`, `createdAt`.
- `items[]`: `id`, `productName`, `productImage`, `quantity`.
- `user`: `name`, `phone`, `email`; `address`: `receiversName`, `receiversPhone`, `line1`, `line2`, `landmark`, `city`, `state`, `pincode`, `latitude`, `longitude`.
- `payments[]` and selected `payment`: `method`, `status`, `paidAt`. The selected payment can be `null`.
- `driver`: `id`, `name`, `mobile`, `vehicleType`, `vehicleNumber`, or `null` before driver assignment.

### `GET /orders/all` history

Returns `{ success: true, orders: AllOrder[], pagination }`. By default it excludes `PENDING`. Unlike the live queue, an explicit `status=PENDING` can include it. Supported filters:

| Query | Meaning |
| --- | --- |
| `status` | One or more statuses separated by commas |
| `paymentMethod` | `COD` or `RAZORPAY` |
| `search` | Order number, customer name, or total amount |
| `startDate`, `endDate` | Inclusive filter on **order creation time**; pass parseable dates |
| `sortBy` | `orderNumber` or `customerName`; otherwise `createdAt` descending |
| `sortDir` | `asc` or `desc` when `sortBy` is supplied; defaults to `asc` |
| `page`, `limit` | Pagination; defaults `1`, `20` |

Each `AllOrder` has `id`, `orderNumber`, `status`, `specialInstr`, `totalAmt`, `subtotal`, `deliveryFee`, `discountAmt`, `couponCode`, `couponDiscountAmount`, `items[]`, `itemsSummary`, `user`, `payment`, `address`, `driver`, timeline fields, cancellation fields, and `createdAt`. `items[]` contains `id`, `orderId`, `productName`, `productImage`, `quantity`, `unitPrice`, `totalPrice`. `user` contains `id`, `name`. `payment` contains `id`, `orderId`, `method`, `status`, `paidAt`, `createdAt`, or `null`. `driver` has the same five fields as the live queue, or `null`.

Timeline fields: `placedAt`, `confirmedAt`, `preparingAt`, `preparedAt`, `outForDeliveryAt`, `deliveredAt`. Cancellation fields: `cancelledAt`, `cancellationReason`, `cancelledBy`.

Example `/orders/all` response with an assigned driver:

```json
{
  "success": true,
  "orders": [{
    "id": "<order-uuid>",
    "orderNumber": "NB-20261215-0001",
    "status": "OUT_FOR_DELIVERY",
    "totalAmt": "430.00",
    "subtotal": "420.00",
    "deliveryFee": "30.00",
    "discountAmt": "20.00",
    "couponCode": null,
    "couponDiscountAmount": "0.00",
    "items": [{ "id": "<item-uuid>", "orderId": "<order-uuid>", "productName": "Meal Bowl", "productImage": null, "quantity": 2, "unitPrice": "210.00", "totalPrice": "420.00" }],
    "itemsSummary": "2x Meal Bowl",
    "user": { "id": "<user-uuid>", "name": "Asha" },
    "payment": { "id": "<payment-uuid>", "orderId": "<order-uuid>", "method": "COD", "status": "PENDING", "paidAt": null, "createdAt": "2026-12-15T09:00:00.000Z" },
    "address": { "receiversName": "Asha", "receiversPhone": "9000000000", "line1": "10 Market Road", "city": "Bhopal", "state": "Madhya Pradesh", "pincode": "462023" },
    "driver": { "id": "<driver-uuid>", "name": "Ravi", "mobile": "9111111111", "vehicleType": "BIKE", "vehicleNumber": "MP04AB1234" },
    "placedAt": "2026-12-15T09:00:00.000Z",
    "createdAt": "2026-12-15T09:00:00.000Z"
  }],
  "pagination": { "total": 1, "page": 1, "limit": 20, "totalPages": 1 }
}
```

The example shows the main fields; additional timeline/cancellation fields described above are present with `null` when unset.

### `GET /orders/:id` detail

Returns `{ success: true, order }`. The order includes `id`, `orderNumber`, `status`, `subtotal`, `deliveryFee`, `discountAmt`, `taxAmt`, `totalAmt`, `specialInstr`, `placedAt`, `confirmedAt`, `preparingAt`, `outForDeliveryAt`, `deliveredAt`, `kitchenId`, `createdAt`, `items[]`, `payments[]`, selected `payment`, `user`, `address`, and `driver` (or `null`). Detail items add `productCategory`, `unitPrice`, and `totalPrice`. The detail query currently does **not** include `preparedAt` or cancellation fields; use `/orders/all` if those are needed.

### `GET /orders/:id/token` kitchen print token

Returns an inline PDF (`Content-Type: application/pdf`) for the authenticated kitchen. Use the order UUID for `:id`; the printed token number is the existing `orderNumber`. The 80 mm receipt includes the order number, placed time, status, item names and quantities, and special instructions. It has no tax or invoice fields. Open the response as a PDF or print it from the browser; do not parse it as JSON. It is available for placed through delivered orders. A pending, cancelled, or refunded order returns `409`; an order belonging to another kitchen returns `404`.

The layout preview is in `docs/kitchen-token-preview.pdf`; run `node scripts/generate-kitchen-token-preview.js` to regenerate it from synthetic sample data.

### Order actions

The only allowed status steps are:

```text
PLACED → CONFIRMED → PREPARING → PREPARED → OUT_FOR_DELIVERY → DELIVERED
```

`PATCH /orders/:id/status` returns `{ success: true, order: { id, orderNumber, status } }`. Skips, reverse moves, terminal orders, and stale updates fail. A stale update returns `409 ORDER_STATUS_CHANGED`; refresh the order.

`PATCH /orders/:id/cancel` accepts `OUT_OF_STOCK`, `KITCHEN_OVERLOADED`, `ITEM_UNAVAILABLE`, or `OTHER`. It is allowed only while the order is `PLACED`, `CONFIRMED`, or `PREPARING`, and only before pickup. Success returns `{ success: true, order: { id, orderNumber, status: "CANCELLED", cancellationReason } }`. Pickup conflict returns `409 ORDER_ALREADY_PICKED_UP`.

## Notifications

All paths below start with `/notifications` and require the kitchen Bearer token. The server uses the authenticated kitchen ID; do not send a kitchen ID in the request.

| Method | Path | Query/body | Success |
| --- | --- | --- | --- |
| `GET` | `/notifications` | `limit?` (1–100, default 20), `before?` (cursor) | `{ success, items, nextCursor, unreadCount }` |
| `GET` | `/notifications/unread-count` | none | `{ success, unreadCount }` |
| `PATCH` | `/notifications/:id/read` | no body | `{ success, notification }` |

`GET /notifications` returns newest items first. Each item has `id`, `eventType`, `title`, `body`, `data`, `readAt`, and `createdAt`. `readAt` is `null` until read. `unreadCount` counts all unread notifications for this kitchen, across every page. To load more, pass the returned `nextCursor` as `before`; `null` means there are no more items. Treat the cursor as an opaque string. This list has no `page`, `total`, or `pagination` field.

Example response:

```json
{
  "success": true,
  "items": [{
    "id": "<notification-uuid>",
    "eventType": "KITCHEN_ORDER_PLACED",
    "title": "New order",
    "body": "A new order is ready to review.",
    "data": {
      "orderId": "<order-uuid>",
      "target": { "resource": "ORDER", "id": "<order-uuid>" }
    },
    "readAt": null,
    "createdAt": "2026-12-16T10:00:00.000Z"
  }],
  "nextCursor": null,
  "unreadCount": 1
}
```

For `KITCHEN_ORDER_PLACED`, open `/orders/:id` using `data.orderId`. The notification is recorded when a COD order is placed or a Razorpay payment is captured; a pending online payment does not create one. Inbox delivery runs through the background worker, so it may appear shortly after the order becomes visible. The API currently provides no live stream; refresh or poll the list/count while the kitchen page is open.

`PATCH /notifications/:id/read` returns the updated item in `notification` and is safe to repeat. A missing, cleared, or other kitchen's notification returns `404`. Invalid IDs, limits, or cursors return `400`. Marking an item read does not remove it from the list.

## Products and inventory

All paths below start with `/product`.

| Method | Path | Query/body | Success |
| --- | --- | --- | --- |
| `GET` | `/product` | `category?`, `search?`, `page?`, `limit?` | `{ success, products, pagination }` |
| `POST` | `/product/import` | `{ "productIds": ["product-uuid"] }` | import counts |
| `GET` | `/product/imported` | `category?`, `status?`, `search?`, `sort?`, `page?`, `limit?` | `{ success, items, pagination }` |
| `PATCH` | `/product/:id/availability` | `{ "isAvailable": true }` | `{ success, item }` |
| `PATCH` | `/product/:id/quantity` | `{ "quantity": 10 }` | `{ success, item }` |

`GET /product` lists **catalog products not yet imported by this kitchen**. It excludes discontinued products, searches by name, and sorts by name ascending. It returns full Product records. Common fields are `id`, `name`, `slug`, `description`, `type`, `category`, `imageUrl`, nutrition fields, `weight`, `goal`, `ingredients`, `allergens`, `basePrice`, `discountPrice`, `isAvailable`, `prepTimeMin`, `servingSize`, `isFeatured`, `isPopular`, `totalOrders`, and `spiceLevel`. Product categories currently are `BOWLS`, `SALADS`, `BURGERS`, `WRAPS`, `SNACKS`, `MEAL KITS`, `BEAVRAGES`, `DESSERTS`, and `SIDES` (the `BEAVRAGES` spelling is the current backend enum). Product type is `VEG` or `NON-VEG`.

`POST /product/import` requires a nonempty array of product IDs. Already imported or invalid IDs do not fail the whole batch. Example success:

```json
{
  "success": true,
  "imported": 2,
  "skippedAlreadyImported": 1,
  "skippedInvalid": 1,
  "invalidIds": ["invalid-product-id"]
}
```

Newly imported items start with `quantity: 0` and `isAvailable: false`.

`GET /product/imported` returns each item as `{ inventoryId, productId, name, category, imageUrl, quantity, isAvailable, status }`. `status` is display text: `In Stock` only when quantity is greater than zero **and** availability is true; otherwise `Out of Stock`. Use `inventoryId`, not `productId`, for update paths.

| Imported filter | Current backend behavior |
| --- | --- |
| `status=in_stock` | quantity > 0 and available |
| `status=out_of_stock` | quantity <= 0 or unavailable |
| `status=low_stock` | quantity 1–4 and available |
| `status=no_stock` | currently filters **unavailable**, regardless of quantity |
| `sort=quantity_asc` / `quantity_desc` | sorts by quantity |
| `sort=name_asc` | sorts by product name ascending |
| `sort=name_desc` | currently also sorts name ascending; no descending branch exists |

Availability requires a JSON boolean. Quantity requires a nonnegative integer. Both update endpoints return `item: { id, productId, quantity, isAvailable, status }`; here `id` is the inventory row ID.

## Dashboard reports

| Method | Path | Query | Response field |
| --- | --- | --- | --- |
| `GET` | `/reports/stats` | `date?` | `stats` |
| `GET` | `/reports/hourly-trend` | `date?` | `hourlyData` |
| `GET` | `/reports/product-stats` | `lowStockThreshold?` | `stats` |

`date` must parse as a valid date; default is today according to the server. The orders report filters by the order's `createdAt` calendar day in the server's timezone.

`/reports/stats` returns:

```json
{
  "success": true,
  "stats": {
    "todaysOrders": 20,
    "revenue": 4200.5,
    "preparing": 3,
    "ready": 2,
    "delivered": 12,
    "cancelled": 1,
    "acceptanceRate": 95
  }
}
```

`ready` counts orders in `PREPARED`. `revenue` sums `DELIVERED` orders only. `acceptanceRate` is `(all orders - cancelled) / all orders × 100`, rounded to an integer; it is `100` when there are no orders.

`/reports/hourly-trend` returns `{ success: true, hourlyData: [{ hour: "12 AM", value: 0 }, ..., { hour: "11 PM", value: 2 }] }`. It always has 24 entries; `value` is order count for that hour.

`/reports/product-stats` returns `{ success: true, stats: { totalProducts, totalImported, lowStock, noStock, lowStockThreshold } }`. Default threshold is `5`; `lowStock` means quantity > 0 and <= threshold, while `noStock` means quantity = 0. This report's `lowStock` count does not check manual availability.

## Settings and security

All paths below start with `/settings`.

| Method | Path | Query/body | Success |
| --- | --- | --- | --- |
| `GET` | `/settings` | none | `{ success, settings }` |
| `PATCH` | `/settings` | one or more of `contactPhone`, `radiusKm`, `openTime`, `closeTime` | `{ success, id, contactPhone, radiusKm, openTime, closeTime }` |
| `PATCH` | `/settings/accepting-orders` | `{ "acceptingOrders": true }` | `{ success, id, acceptingOrders }` |
| `GET` | `/settings/security` | `historyLimit?` (default `10`, range `1`–`100`) | `{ success, currentSession, loginHistory }` |

`GET /settings` fields: `id`, `name`, `kitchenCode`, `contactPhone`, `line1`, `line2`, `city`, `state`, `pincode`, `latitude`, `longitude`, `radiusKm`, `openTime`, `closeTime`, `timezone`, `isActive`, `acceptingOrders`.

For `PATCH /settings`, `radiusKm` must be greater than `0` and **less than `25`**; `contactPhone` must be a string; time fields must be `HH:MM` or `HH:MM:SS` in 24 hour time. Other fields sent in the body are ignored. Use a real boolean for `acceptingOrders`.

`currentSession` can be `null`; otherwise it contains `id`, `deviceId`, `deviceLabel`, `ipAddress`, `location`, `issuedAt`, `lastActiveAt`. Each `loginHistory` entry has `id`, `success`, `failureReason`, `deviceId`, `ipAddress`, `location`, `sessionEndReason`, `createdAt`, newest first.

## Frontend integration checklist

1. Configure the server origin separately from the `/api/v1/kitchen` base path. In production, the frontend origin must match server `KITCHEN_FRONTEND_URL` for browser CORS.
2. Save `accessToken`, `refreshToken`, and `kitchen` after login. Attach the access token to all protected calls.
3. On `401`, call `/auth/refresh` once with the refresh token and retry the original request once. If refresh fails, clear auth and return to login. Prevent multiple simultaneous refresh calls.
4. Handle login's `409 conflict: true` by offering to replace the existing session; retry with `confirmKick: true` only after user confirmation.
5. For order lists, use `driver?.name`, `driver?.mobile`, and `driver?.vehicleNumber`; `driver` is `null` until assigned. Refresh list/detail after a status update or cancellation.
6. Use `inventoryId` for stock update URLs. Convert `DECIMAL` money strings to numbers only for display or calculations with suitable currency handling.
7. Show `unreadCount` on the notification icon. Use `nextCursor` for more items; open `data.orderId` in order details and call `PATCH /notifications/:id/read` when the user reads the item.
