# Driver API errors: frontend and mobile guide

Source: current `Server` driver routes, services, authentication middleware, and global error handler as inspected on 9 December 2026. This describes **implemented** behavior. Use it with [the driver API/backend guide](DRIVER_MODULE_API_BACKEND_GUIDE.md). Exact server English text can change; use endpoint + HTTP status + error code to choose app behavior.

## 1. Read both error response shapes

All protected driver routes use `driverAuth`. It returns a **flat** body before the controller runs:

```json
{ "success": false, "code": "SESSION_EXPIRED", "message": "You were logged out. Please login again" }
```

Controller/service errors use the shared handler and have a **nested** body:

```json
{
  "success": false,
  "error": { "code": "CONFLICT", "message": "Complete your active orders before going offline" },
  "timestamp": "2026-12-09T10:00:00.000Z"
}
```

Normalize with `body.error?.code ?? body.code` and `body.error?.message ?? body.message`. Also keep the HTTP status. A network failure has **no HTTP response**; label it separately. An unsuccessful `fetch` response does not throw automatically, so check `response.ok`. With Axios, read `error.response?.status` and `error.response?.data`.

The backend currently uses broad codes such as `BAD_REQUEST`, `FORBIDDEN`, and `CONFLICT` for several different conditions. Do not treat a code alone as a unique reason. Do not make decisions by comparing English messages or searching for words in them. Use the request being made, status/code, and a fresh profile/order read where state matters.

## 2. Global handling rules

| HTTP / code | Meaning | Frontend behavior |
| --- | --- | --- |
| No response | Network failure, DNS, timeout, server unreachable | Keep the current screen and form values; show “Can't reach the server. Check your connection.” Offer retry. Do not log the user out. |
| 400 `BAD_REQUEST` | Input invalid or required value missing | Show a field-level or action-level message and keep user input. |
| 401 `NO_TOKEN`, `TOKEN_INVALID`, `SESSION_EXPIRED` | Protected-route credential missing, invalid, expired, or invalidated by another login/logout | Clear the driver token, stop protected queries, return to driver OTP login. For `SESSION_EXPIRED`, explain that the session ended. |
| 401 `UNAUTHORIZED` on `/auth/verify-otp` | Wrong OTP or blocked driver | Keep OTP screen; distinguish wrong OTP from blocked account using a refreshed account state only if available. The current API has no finer code, so a safe generic message is needed. |
| 403 `ACCOUNT_BLOCKED` | Driver status is `SUSPENDED` or `INACTIVE` | Stop protected queries and show the blocked-account screen; re-login will not fix it. |
| 403 `FORBIDDEN` | Pending driver, offline driver, or wrong kitchen mapping, depending on endpoint | Show the endpoint-specific explanation below, then refresh profile/availability if state may have changed. |
| 404 `NOT_FOUND` | Driver, OTP, order, or assigned delivery missing | Show endpoint-specific explanation. Do not expose hidden order details. |
| 409 `CONFLICT` | Action lost a race or current state disallows it | Keep the user on the relevant screen, show an action message, and refresh profile/active/available/detail. |
| 429 `RATE_LIMITED` | OTP send or verification attempt limit | Stop automatic retries; ask user to wait. The response has no `Retry-After` header or precise wait time. |
| 5xx / `DB_CONNECTION_ERROR`, `DB_TIMEOUT`, `INTERNAL_SERVER_ERROR` | Server/database failure | Show a temporary server error and offer retry. For accept/pickup/deliver, read current order state first because the write may already have committed. |

`NOT_ACTIVE` is defined by `requireActive` in `src/middleware/driverAuth.js`, but that guard is **not mounted** on the current driver routes. The active checks for availability/accept/online are in services and currently return `FORBIDDEN`.

## 3. Authentication endpoint errors

Base path: `/api/v1/driver/auth`. These are the direct errors thrown by the current handlers, before unexpected database/server errors. Messages in the “Current server message” column describe the present implementation, including awkward wording; the “Display” column is the recommended user-facing copy.

| Endpoint | HTTP / code | Cause | Current server message | Display / action |
| --- | --- | --- | --- | --- |
| `POST /send-otp` | 400 `BAD_REQUEST` | `mobile` missing | `Mobile no. is required` | “Enter your mobile number.” Focus mobile field. |
| `POST /send-otp` | 400 `BAD_REQUEST` | Not a ten-digit Indian mobile starting 6–9 | `Invalid mobile no.` | “Enter a valid 10-digit mobile number.” |
| `POST /send-otp` | 404 `NOT_FOUND` | No registered driver for mobile | `Driver not found not found` | “This number is not registered as a driver. Contact your administrator.” |
| `POST /send-otp` | 429 `RATE_LIMITED` | Ten OTP requests in ten minutes | `Too many requests, please slow down` | “Too many OTP requests. Please wait before trying again.” Disable immediate resend. |
| `POST /verify-otp` | 400 `BAD_REQUEST` | OTP or `deviceId` missing | `OTP and deviceId are required` | “Enter the OTP and try again.” Treat missing device ID as an app integration error. |
| `POST /verify-otp` | 404 `NOT_FOUND` | OTP missing, expired, or already used | `Invalid or expired OTP not found` | “This OTP has expired. Request a new one.” |
| `POST /verify-otp` | 429 `RATE_LIMITED` | Five failed attempts on this OTP | `Too many requests, please slow down` | “Too many attempts. Request a new OTP later.” |
| `POST /verify-otp` | 401 `UNAUTHORIZED` | Wrong OTP | `Invalid OTP` | “Incorrect OTP. Try again.” Keep entered mobile. |
| `POST /verify-otp` | 401 `UNAUTHORIZED` | Driver suspended/inactive after OTP lookup | `Account is not allowed to login` | “Your driver account is not active. Contact support.” The same code also means wrong OTP; if the message is unavailable, show “Unable to verify. Check the OTP or contact support.” |
| `GET /profile` | 404 `NOT_FOUND` | Driver removed between middleware and profile lookup | `Driver not found` | Clear stale profile; retry login or contact support. This is a rare race. |
| `PATCH /me/status` | 400 `BAD_REQUEST` | `isOnline` is not a JSON boolean | `status must be boolean` | “Unable to change status. Update the app or try again.” Send `{ "isOnline": true/false }`, not a string. |
| `PATCH /me/status` | 403 `FORBIDDEN` | Going online while not `ACTIVE` | `Your account is not active yet. Please wait for verification` | “Your account is awaiting verification.” Refresh profile; do not retry automatically. |
| `PATCH /me/status` | 409 `CONFLICT` | Going offline with `ASSIGNED` or `PICKED_UP` delivery | `Complete your active orders before going offline` | “Complete your active orders before going offline.” Restore switch to online; open active orders. |
| `POST /logout` | 409 `CONFLICT` | Active delivery exists | `Complete your active orders before logging out. Order` | “Complete your active orders before logging out.” Keep session and open active orders. |
| `PATCH /me/status`, `POST /logout` | 404 `NOT_FOUND` | Driver removed after token authentication | `Driver not found` or `Driver  not found` | Clear stale session; contact support if it repeats. Rare race. |

Important: `POST /send-otp` currently returns **200 success for `SUSPENDED`/`INACTIVE` drivers without creating a new OTP**. The app cannot infer driver status from this response. OTP delivery is also not yet integrated with SMS; the server currently logs generated OTPs. These are backend gaps, not frontend retry errors.

## 4. Order endpoint errors

Base path: `/api/v1/driver/order`. All routes below also inherit the protected-route authentication errors from section 2.

| Endpoint | HTTP / code | Cause | Current server message | Display / action |
| --- | --- | --- | --- | --- |
| `GET /available` | 403 `FORBIDDEN` | Driver not `ACTIVE` | `Your account is not active yet` | “Your account is awaiting verification.” Refresh profile. |
| `GET /available` | 400 `BAD_REQUEST` | Latitude/longitude outside accepted range | `lat is invalid` / `lng is invalid` | “Location is invalid. Try refreshing your location.” Valid latitude is -90..90 and longitude -180..180. |
| `GET /available` | 400 `BAD_REQUEST` | Only one coordinate supplied | `Both lat and long are required` | Send both `lat` and `lng`, or neither. |
| `GET /available` | 400 `BAD_REQUEST` | `sort=nearest` without coordinates | `Lat and long are requied` | “Allow location to sort by nearest.” Retry without nearest sort if location is unavailable. |
| `POST /accept/:id` | 403 `FORBIDDEN` | Driver no longer `ACTIVE` | `Your account is not active` | Refresh profile and stop accepting. |
| `POST /accept/:id` | 403 `FORBIDDEN` | Driver is offline | `Go online to accept orders` | “Go online to accept orders.” Refresh profile/switch. |
| `POST /accept/:id` | 403 `FORBIDDEN` | Driver not mapped to this kitchen | `This order is not in your kitchens` | “This order is outside your assigned outlets.” Refresh available list. |
| `POST /accept/:id` | 404 `NOT_FOUND` | Order ID does not exist | `Order not found` | Remove stale card and refresh available orders. |
| `POST /accept/:id` | 409 `CONFLICT` | Order status no longer open or no kitchen | `This order is no longer available` | “This order is no longer available.” Refresh. |
| `POST /accept/:id` | 409 `CONFLICT` | Already carrying three active deliveries | `You can carry at most 3 orders at a time` | “Finish an active delivery before accepting another.” Open active orders. |
| `POST /accept/:id` | 409 `CONFLICT` | Another delivery row already exists | `Order already taken by another driver` | “Another driver accepted this order.” Refresh. |
| `GET /:id/details` | 404 `NOT_FOUND` | No delivery assigned to this driver for the order | `Order not found` | “This order is no longer assigned to you.” Return to active/history. |
| `POST /:id/pickup` | 400 `BAD_REQUEST` | Provided `lat`/`lng` invalid | `lat is invalid` / `lng is invalid` | Refresh location or retry without audit coordinates. |
| `POST /:id/pickup` | 404 `NOT_FOUND` | Order or assigned delivery absent | `Order not found` / `Delivery not found` | Refresh active list; do not show another driver's details. |
| `POST /:id/pickup` | 409 `CONFLICT` | Delivery/order cancelled | `This order was cancelled` | “Order cancelled. Do not pick it up.” Refresh active list. |
| `POST /:id/pickup` | 409 `CONFLICT` | Kitchen status not ready | `The food is not ready yet. Please wait for the kitchen to mark it ready` | “The kitchen has not marked this order ready yet.” Keep assigned card; refresh status. |
| `POST /:id/deliver` | 400 `BAD_REQUEST` | Provided `lat`/`lng` invalid | `lat is invalid` / `lng is invalid` | Refresh location or retry without audit coordinates. |
| `POST /:id/deliver` | 404 `NOT_FOUND` | No delivery assigned to this driver | `Delivery not found` | Refresh active list. |
| `POST /:id/deliver` | 409 `CONFLICT` | Delivery cancelled | `This order was cancelled` | “Order cancelled. Contact support.” Refresh detail. |
| `POST /:id/deliver` | 409 `CONFLICT` | Pickup not completed | `Pick up the order before delivering it` | “Mark the order picked up first.” Open order detail. |
| `POST /:id/deliver` | 409 `CONFLICT` | Underlying order cancelled/refunded | `This order was cancelled. Please contact support` | “This order cannot be delivered. Contact support.” |
| `POST /:id/deliver` | 400 `BAD_REQUEST` | Positive COD amount omitted | `Collect ₹<amount> from the customer and confirm the amount` | “Collect ₹<amount> and confirm it before completing delivery.” Use the amount from the delivery snapshot. |
| `POST /:id/deliver` | 400 `BAD_REQUEST` | COD amount differs from snapshot | `Amount must be exactly ₹<amount>` | “Enter the exact COD amount: ₹<amount>.” Keep amount input. |
| `POST /:id/deliver` | 400 `BAD_REQUEST` | Positive amount sent for online/zero-COD order | `Nothing to collect for this order` | “This order is prepaid. No cash is due.” Clear amount input. |
| `GET /history` | 400 `BAD_REQUEST` | Status other than `DELIVERED`/`CANCELLED` | `status must be DELIVERED or CANCELLED` | Reset to an allowed filter. |
| `GET /history` | 400 `BAD_REQUEST` | Date format or calendar date invalid | `from/to must be a date like 2026-10-14` or `from/to is not a valid date` | “Choose a valid date.” Use `YYYY-MM-DD`. |
| `GET /history` | 400 `BAD_REQUEST` | From date after/equal to end | `from must be before to` | “Start date must be before end date.” |
| `GET /history` | 400 `BAD_REQUEST` | More than 90 days | `Date range cannot be more than 90 days` | “Select up to 90 days.” |

`GET /active`, `GET /stats`, and `GET /cash/summary` have no intentional endpoint-specific 4xx errors beyond authentication. A `200` with an empty `orders` array, `canAccept: false`, or an offline status is **not an error**. Show the appropriate empty/prerequisite state. `POST /:id/pickup` and `POST /:id/deliver` return **200** on a successful repeat (`alreadyPickedUp` / `alreadyDelivered`); do not show an error for those flags.

## 5. Message selection in a frontend

Use this order of decisions:

1. **No response:** show connectivity message and preserve the action form. For uncertain accept/pickup/deliver results, refetch `/order/active` and `/:id/details` before another POST.
2. **Session codes:** handle `NO_TOKEN`, `TOKEN_INVALID`, and `SESSION_EXPIRED` globally. Clear token and route to driver login. Handle `ACCOUNT_BLOCKED` with an account-status screen.
3. **Known endpoint + status/code:** show the action-specific copy in sections 3–4. Keep optimistic UI reversible: a failed online/offline toggle must revert to the server value.
4. **Other 4xx:** show the server message if it is present and suitable, then refresh the affected state. Keep a generic fallback for missing text.
5. **5xx:** show a temporary server error. Do not expose technical/database details.

The backend does **not** yet return granular codes such as `ACTIVE_DELIVERIES` or `ORDER_NOT_READY`. Multiple rows above share `CONFLICT`, `BAD_REQUEST`, or `FORBIDDEN`. If the frontend must distinguish those cases without reading English text, add distinct backend codes first and update this contract. For example, `PATCH /auth/me/status` currently has only one intentional 409 reason, so its 409 can safely map to the active-deliveries message. `POST /order/accept/:id` has three different 409 reasons, so its code alone is insufficient; show a general “Order could not be accepted; refresh and try another” message unless a new specific code is added.

### Small TypeScript normalizer

```ts
type DriverErrorBody = {
  code?: string;
  message?: string;
  error?: { code?: string; message?: string };
};

export type DriverApiError = {
  status: number;
  code: string | null;
  serverMessage: string | null;
};

export function normalizeDriverError(status: number, body: DriverErrorBody | null): DriverApiError {
  return {
    status,
    code: body?.error?.code ?? body?.code ?? null,
    serverMessage: body?.error?.message ?? body?.message ?? null,
  };
}

export function messageForDriverError(operation: string, error: DriverApiError): string {
  if (error.code === 'SESSION_EXPIRED') return 'You were logged out. Please log in again.';
  if (error.code === 'ACCOUNT_BLOCKED') return 'Your driver account is not active. Contact support.';
  if (error.status === 401 && operation === 'verifyOtp') return 'Unable to verify this OTP.';
  if (error.status === 409 && operation === 'goOffline') return 'Complete your active orders before going offline.';
  if (error.status === 409 && operation === 'logout') return 'Complete your active orders before logging out.';
  if (error.status >= 500) return 'The server is unavailable. Please try again.';
  return error.serverMessage || 'Could not complete this action. Please try again.';
}
```

In the real app, use the app's centralized string resources instead of embedding English text in components. The normalizer should be called by the API layer, so screens do not have to know both response shapes. Network failures should be represented separately from `DriverApiError` because they have no status or body.

## 6. Backend gaps that affect error UX

- `TooManyRequestsError` ignores the message passed by the driver service, so both OTP send and too-many-attempts return the same generic 429 text. There is no `Retry-After` header.
- `NotFoundError` appends `not found` to its argument. Two driver call sites already pass full phrases, producing `Driver not found not found` and `Invalid or expired OTP not found`. Frontends should use their own copy until backend wording is cleaned up.
- Some controllers destructure `req.body` without guarding against a missing body. An empty/malformed call may become a 500 rather than the expected 400. Always send valid JSON from clients; backend should add request validation.
- The driver middleware and global handler use different error body shapes. A future backend change should standardize them while keeping older app versions compatible.
- The `ConflictError` helper now preserves the supplied message in this working tree. A deployed version built before this correction may still append `already exists`; frontend logic must not depend on exact text.

## 7. Source of truth

Routes: `src/driverModule/auth/route/driverauth.route.js`, `src/driverModule/order/route/driverOrder.route.js`. Error creation: corresponding `service/` and `controller/` files, `src/middleware/driverAuth.js`, `src/middleware/ErrorHandler.js`, and `src/utils/driver/isoDates.js`. Regression coverage includes `test/unit/driver/`. Update this guide whenever a driver error status, code, or action changes.
