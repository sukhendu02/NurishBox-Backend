# NurishBox admin app: developer guide

Status: proposed implementation, based on the repository as of 8 December 2026. The admin app does not exist yet. Read [the product requirements](ADMIN_PANEL_REQUIREMENTS.md) for features and acceptance criteria.

## 1. Architecture decision

Build a **separate admin application** with its own frontend, backend API, deployment, authentication, and release cycle. Connect its backend to the **same PostgreSQL database** used by `Server`. The browser must never connect to PostgreSQL directly. Do not add admin pages to the customer `client` app or mount admin routes in `Server/app.js`.

```text
Admin browser -> Admin frontend -> Admin API -----------+
                                                       |  same PostgreSQL database
Customer browser -> client -> Server API ---------------+
Kitchen UI -----------------> Server kitchen API -------+
Driver UI ------------------> Server driver API --------+
```

The admin API may read and write shared business tables for the admin-owned operations described below. Sharing a database does **not** make two services share business rules automatically. For operations that trigger payment, refund, order cancellation, or delivery state changes, use a dedicated authenticated internal command in `Server` or extract the common domain service into a versioned package used by both backends. Do not implement a second, divergent payment or order state machine in the admin API. The internal command API is a future addition; it is not present today.

The `ai-support` FastAPI service is a separate chat prototype with no admin integration. It is not part of the initial admin build.

## 2. Suggested project layout and ownership

Create a new repository or sibling application, for example:

```text
admin-app/
  frontend/                 # Admin-only React/Vite UI
    src/api/
    src/features/{auth,dashboard,products,coupons,kitchens,drivers,orders,finance}/
  backend/                  # Admin-only API process
    src/{config,middleware,modules,models,services}/
    migrations/             # admin schema changes only
    test/
  docs/api.yaml             # Implemented admin HTTP contract
```

The exact folder names are flexible. A separate frontend and API deployment is fine; serving both behind one admin origin simplifies secure cookie handling. Use the current React/Vite/Tailwind stack if the team wants familiar tooling, but keep admin routes, state, and authentication separate from `client`.

| Component | Owns | Does not own |
| --- | --- | --- |
| Admin frontend | Admin screens, forms, filters, confirmation dialogs | Database credentials, authorization decisions, payment state |
| Admin API | Admin identity, permissions, audit, product/coupon/outlet/driver management, aggregate reads, COD receipt workflow | Customer/kitchen/driver login; independent payment/refund logic |
| Existing `Server` API | Customer checkout, kitchen and driver workflows, Razorpay reconciliation/refunds, authoritative order/delivery transitions | Admin sessions or admin UI |
| Shared PostgreSQL | `public` business tables and `admin` identity/audit tables | A substitute for service boundaries or validation |

## 3. Current schema and migration ownership

`Server/src/migrations/202612040000-baseline-schema.sql` contains `admin.roles` and `admin.admin_users`, plus shared `public` tables. There is no admin Sequelize model, admin login API, permission mapping, or audit log in the current code. The baseline validator checks application tables but does not prove the `admin` tables exist in an already populated installation. Inspect the actual target database before the first admin migration.

Use one migration owner per schema:

- **`Server` owns `public` schema changes.** Product, coupon, kitchen, driver, order, delivery, and COD table changes go through a new `Server/src/migrations/` file and its existing `npm run db:migrate` deployment path. Never edit the baseline SQL to add future fields.
- **The admin backend owns `admin` schema changes.** Add admin roles/permissions, sessions, and audit tables there. Use a separate migration history table, for example `admin.admin_migrations`, so its migration runner cannot accidentally consume `Server`'s `SequelizeMeta` history. Configure and test the schema explicitly; do not rely on the connection's default search path.
- Make shared-table changes backward compatible while both services are deployed at different versions: add nullable/defaulted fields first, deploy readers/writers, backfill, then tighten constraints in a later migration.
- Neither process runs `sequelize.sync({ alter: true })` against this database. Test migrations against a copy of the existing schema and a clean database initialized by the `Server` baseline. Coordinate deploy order: `Server` schema/API, then admin API, then admin UI.

Use a dedicated `ADMIN_DATABASE_URL` on the admin backend. The two URLs may point to the same database, but should use **different database users**. Grant the admin runtime only the table/schema privileges it needs. Keep migration privileges in the deployment job, separate from the runtime connection if possible. Never place a database URL in Vite environment variables, JavaScript bundles, or logs.

## 4. Admin identity and authorization

Build an admin-only login and session flow against `admin.admin_users`. Treat `admin.roles` as a starting table, not a finished RBAC system: it has a role key/name but no permissions. Add role-permission storage or a versioned permission policy and enforce permissions on every API route. Suggested actions are `products.read/write`, `coupons.read/write`, `kitchens.read/write`, `drivers.read/verify/assign`, `orders.read/manage`, `payments.read/reconcile`, `settlements.read/create`, and `admins.manage`.

Use named accounts and a controlled one-time bootstrap/invitation flow for the first super admin. There must be no public admin registration endpoint. Store password hashes, throttle login, support logout/revocation, and check the account's current status on protected requests. Prefer a short-lived, server-managed session with Secure, HttpOnly cookies and CSRF protection for mutations. If frontend and API use different origins, configure exact CORS origins and credential handling for **the admin API only**. Customer, kitchen, and driver tokens must be rejected as admin credentials.

Add append-only `admin.audit_logs`: actor, permission/action, entity type and ID, request ID, time, success/failure, reason, and safe changed fields. Never log passwords, access tokens, full driver documents, customer addresses, or payment secrets. Require a reason and confirmation for suspension, cancellation, reconciliation, and cash settlement. Read masking and document access are permissions too.

## 5. Data access and business boundaries

| Operation | Admin API implementation | Coordination with `Server` |
| --- | --- | --- |
| Master products | Direct transactional writes to `public.products`; soft-discontinue rather than delete. | Customer menu, cart availability, checkout, and kitchen catalog must all enforce the same global/local availability rules. |
| Coupons | Direct writes to `public.coupons`; read `coupon_redemptions` for usage. | Share or contract-test the eligibility/discount rules used in `Server/src/modules/coupon/service/couponService.js`. |
| Outlet onboarding | Transactionally create `kitchens` and a `kitchen_users` login; hash password and set recovery contact. | Kitchen login/settings stay in `Server`; registration route there currently returns 501. |
| Driver onboarding | Write `drivers`, `driver_documents`, and `driver_kitchens`; activate only after verification. | Driver OTP lookup requires a pre-existing driver. Status changes must invalidate sessions and account for active deliveries. |
| Dashboard/order views | Read shared tables with bounded, indexed, paginated queries. | Interpret the same status vocabulary and money snapshots as `Server`. |
| Order/payment/refund mutation | Call an authenticated internal `Server` command or a shared domain package. | `Server` remains authoritative for state transitions, Razorpay verification, refunds, coupon voiding, and delivery cleanup. |
| Central COD receipt | Admin API transaction records a handover and exact delivery allocations. | `Server` migration changes `public` schema; driver cash summary and reports must read the new settlement representation. |

Avoid importing `Server/src/models` directly by relative path from another repository: it couples deployment to source layout and can create a second, incompatible Sequelize setup. Define admin-side mappings for the required tables or publish a versioned shared schema package. Keep field names, enums, and migrations contract-tested against `Server`.

### Important existing behavior to align

- `Product` is global; `KitchenInventory` holds outlet quantity and local availability. The current customer menu query does not explicitly filter `Product.isAvailable`, positive inventory quantity, or local `isAvailable` in its main result. Fix/verify menu, cart, and checkout enforcement before an admin toggle promises to block orders.
- Coupon scopes include `GLOBAL`, `USER`, `KITCHEN`, `PROMOTER`, but kitchen matching is commented out and promoter validation acts like global. The available-coupons query excludes kitchen/promoter. The first admin release should expose only verified `GLOBAL` and `USER` rules, and only discount types tested end to end.
- The kitchen cancellation service currently updates the order row without the customer cancellation service's refund intent, coupon voiding, and delivery cleanup path. Do not add an admin cancel button until a single authoritative cancellation command handles these side effects.
- Customer cancellation is limited to 120 seconds from `placedAt`, permits preparation/driver acceptance, and stops after pickup. Admin exception rules require a separate explicit policy and tests, not an arbitrary status patch.
- Payment attempts, refunds, and deliveries have independent statuses. Display them separately. A reconciliation action asks `Server` to consult the provider; it never directly sets `PAID` or `REFUNDED` in SQL.

## 6. Admin HTTP API contract (proposed)

These are **new endpoints in the admin backend**, not routes to add to `Server/app.js`. Choose one base path such as `/api/v1`. Publish request/response schemas in `admin-app/docs/api.yaml` as endpoints are implemented. All lists need bounded pagination, filters, stable sort, and permission checks; all mutations need validation and audit records.

| Area | Suggested admin API endpoints | Main rule |
| --- | --- | --- |
| Auth | `POST /auth/login`, `POST /auth/logout`, `GET /auth/me`, `POST /auth/refresh` if using tokens | Admin-only session lifecycle. |
| Dashboard | `GET /dashboard?from&to&kitchenId` | Aggregated queries across outlets. |
| Products | `GET/POST /products`, `GET/PATCH /products/:id`, `PATCH /products/:id/discontinue` | Master product and historical order safety. |
| Outlet catalog | `GET/POST /kitchens/:id/inventory`, `PATCH /kitchens/:id/inventory/:productId` | Explicit kitchen and product checks. |
| Coupons | `GET/POST /coupons`, `GET/PATCH /coupons/:id`, `PATCH /coupons/:id/active`, `GET /coupons/:id/redemptions` | Supported scope/type validation. |
| Kitchens | `GET/POST /kitchens`, `GET/PATCH /kitchens/:id`, `PATCH /kitchens/:id/accepting-orders`, `POST /kitchens/:id/users` | Kitchen plus first login transaction. |
| Drivers | `GET/POST /drivers`, `GET/PATCH /drivers/:id`, `POST /drivers/:id/documents`, `PATCH /drivers/:id/documents/:docId/review`, `PATCH /drivers/:id/status`, `PUT /drivers/:id/kitchens` | Document review, status, multi-outlet mapping. |
| Orders | `GET /orders`, `GET /orders/:id`, `POST /orders/:id/actions/:action` | Read from DB; action forwards to authoritative domain command. |
| Payments | `GET /payments`, `GET /refunds`, `POST /payments/:id/reconcile`, `POST /refunds/:id/retry` | Read from DB; mutation delegates to `Server`. |
| COD | `GET /settlements/outstanding`, `GET /settlements`, `POST /settlements` | One central receipt for selected COD deliveries. |

For inter-service commands, use service credentials distinct from user/admin sessions, authenticate the calling admin identity, pass a request/idempotency key and reason, and return the authoritative result. Both sides should log the same request ID. The internal command must independently enforce allowed transitions; it must not trust an `isAdmin` claim supplied by the browser.

## 7. Cross-outlet COD handover design

The current driver cash summary groups by source kitchen. `cash_deposits` requires one `kitchen_id`, and there is no deposit-writing API. This cannot describe one physical handover for a driver carrying cash from several company outlets.

Add a central receipt/handover record (driver, amount, receiving admin, time, reference, unique idempotency key) and a delivery allocation table. Keep each delivery's original kitchen for reporting; do not create fake physical handovers per outlet. Decide how any existing `cash_deposits` rows migrate or remain readable. In one transaction, lock selected deliveries, verify they belong to the driver, are delivered COD and unsettled, sum collected amounts in integer paise, create one receipt plus allocations, and mark them settled. Duplicate submission must return the original receipt. Use reversing entries, not deletion, for corrections. Update `Server` driver cash summary to read the new settlement state, while still showing amounts by source kitchen.

## 8. Admin frontend behavior

Use pages for Dashboard, Products, Outlets, Coupons, Drivers, Orders, Payments/Refunds, COD Settlements, and Admin Users. One API client handles session errors and request IDs. Search/filter state belongs in URLs; tables use server pagination. Show loading, empty, permission-denied, conflict, and retry states. Sensitive actions show target, effect, and required reason before submission. Driver documents need authorized short-lived preview URLs and masked list fields. Show money as INR and event times with an explicit timezone; outlet hours use each kitchen's timezone.

The admin UI may display permitted actions, but the admin API remains the permission authority. Do not reuse customer local-storage tokens or the customer Axios refresh flow.

## 9. Build order and verification

1. Confirm the live `admin` schema and document table ownership, DB users, migration histories, and deployment order. Create the separate admin app skeleton and isolated test database.
2. Add admin identity, permissions, sessions, audit migrations and API. Test missing/expired/revoked credentials and rejection of customer, kitchen, and driver tokens.
3. Implement products, coupons, outlets, and driver registration/verification. Contract-test changes through customer menu/checkout, kitchen catalog/login, and driver OTP/dispatch.
4. Add cross-outlet dashboard and read-only orders/payment/refund views. Use pagination and check data masking and query performance.
5. Add authenticated internal `Server` commands for any order/payment/refund admin actions; test races, provider failures, idempotency, and complete side effects. Enable corresponding UI actions only after these pass.
6. Migrate the COD model through `Server`, implement central receipts in the admin API, update driver cash summary, and test multi-outlet handovers, concurrent/duplicate requests, incorrect amounts, and reversals.
7. Run admin end-to-end flows against a shared-schema test environment with customer, kitchen, and driver processes. Apply migrations to both a fresh database and a copy of the existing schema before production rollout.

This guide specifies design and required work. It does not create the admin app, its routes, or database changes.
