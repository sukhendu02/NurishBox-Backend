# NurishBox central admin panel: product requirements

Status: proposed scope, based on the repository as of 8 December 2026. This document defines the admin product; it does not claim the admin APIs or screens already exist. See [the developer guide](ADMIN_PANEL_DEVELOPER_GUIDE.md) for implementation details.

## 1. Purpose and boundaries

The admin panel is for NurishBox's central operations team. It manages the shared product catalog, coupons, company-owned outlets, driver onboarding, and cross-outlet operational exceptions. Customers continue to use the `client` app. Outlet staff continue to use kitchen-scoped APIs. Drivers continue to use driver APIs. The admin panel needs its own identity and permissions; a customer or kitchen token must never grant admin access.

The current platform has one Express/PostgreSQL backend and a React/Vite customer client. An `ai-support` FastAPI chat prototype is present but has no connection to orders or admin workflows. It is outside this panel's initial scope.

## 2. Current end-to-end flow

1. A customer signs in with OTP, saves an address, and browses a master product catalog filtered by the selected/closest operational kitchen and its `KitchenInventory` rows.
2. The customer adds items, applies a coupon, and places a COD or Razorpay order. The order stores kitchen, item, address, price, coupon, and payment snapshots. Online payment can be verified, retried, expired, or refunded.
3. The kitchen views its own orders and moves them through `PLACED -> CONFIRMED -> PREPARING -> PREPARED -> OUT_FOR_DELIVERY -> DELIVERED`; its local cancel action is limited to early states.
4. A driver already registered in `drivers` signs in with OTP, sees orders available at mapped kitchens, accepts, picks up, and delivers. COD delivery records the amount collected.
5. A customer can cancel within 120 seconds of `placedAt` while the order is in an allowed state, even after kitchen preparation or driver acceptance, provided pickup has not happened. Paid orders create refund intents.
6. Customers see tracking, order detail, reviews, and refund status. Kitchen reports are outlet-scoped. Driver cash summary is driver-scoped and grouped by source kitchen.

## 3. Required admin modules

| ID | Module | Required central behavior | Existing foundation / gap |
| --- | --- | --- | --- |
| ADM-01 | Admin access | Named admin accounts, sign-in, session termination, role-based permissions, and an audit record for every mutation. | Baseline SQL contains `admin.admin_users` and `admin.roles`; no admin auth, permissions, middleware, audit API, or panel exists. |
| ADM-02 | Dashboard | Cross-outlet counts for placed/in-progress/delivered/cancelled orders, payments/refunds needing attention, active outlets, pending drivers, and COD cash outstanding. Filters by date and kitchen. | Kitchen stats are scoped to one kitchen; no central aggregation API. |
| ADM-03 | Master products | Create/edit product name, slug, description, category, veg type, image URL, nutrition, ingredients/allergens, prices, preparation time, availability, featured/popular flags; discontinue and restore without erasing history. | `Product` model and customer listing exist; no product write API. `KitchenInventory` is separate. |
| ADM-04 | Outlet catalog control | View which outlets imported each product; optionally import/remove or pause a product for an outlet, with a clear distinction between global availability and outlet quantity/availability. | Kitchen import, quantity, and availability APIs exist for the authenticated outlet only. No central cross-outlet API. |
| ADM-05 | Coupons | Create/edit, schedule, activate/deactivate, hide/show, set discount and eligibility/usage limits, inspect redemptions, and prevent invalid configurations. | Coupon model, customer apply/remove/list, and redemption model exist; no admin write/list API. Kitchen scope and promoter semantics are incomplete and must remain disabled until implemented. |
| ADM-06 | Outlets and kitchen access | Register/edit company outlets, code, address/location, service radius, hours/timezone, active and accepting-orders switches; create/deactivate/reset kitchen login accounts. | Kitchen model/settings exist, but kitchen registration returns 501 and there is no central onboarding API. |
| ADM-07 | Driver registration and verification | Register driver identity, mobile and vehicle; attach/replace required document references; review each document; approve, reject, suspend, reactivate; assign one driver to one or more outlets. | Driver, document, and driver-kitchen models exist. Driver OTP requires a pre-existing driver. No registration, document review, status change, or mapping admin APIs. |
| ADM-08 | Orders and delivery oversight | Search across outlets by order number, customer, kitchen, status, payment method, and date. Show item/price snapshots, status timeline, assigned driver, payment attempts, refunds, and cancellation actor/reason. Allow only defined exception actions, with a reason and audit trail. | Customer/kitchen/driver views exist; no cross-outlet admin query. Do not expose arbitrary status edits. |
| ADM-09 | Payment and refund exceptions | Read payment attempts and refund intents, filter pending/failed cases, inspect provider IDs and timestamps, and trigger a controlled reconciliation/retry action only after backend rules are defined. | Razorpay recovery and refund services exist; no central queue/API. Never edit payment status directly from UI. |
| ADM-10 | COD settlement | Show each driver's collected but unsettled COD deliveries across all outlets. Record a single verified handover at a central collection point, allocate it to exact deliveries, show outstanding balance and deposit history. | `GET /driver/order/cash/summary` is read-only and groups by kitchen. `CashDeposit` requires one `kitchenId`; no handover API. A schema/API change is required for a cross-outlet handover. |
| ADM-11 | Customers and reviews | Read-only lookup of customer order history and submitted product/driver ratings for support and quality review. Hide unnecessary personal data by default. | Customer and review models/API exist; no central lookup. Moderation/editing is not defined in the current product. |

## 4. Workflow rules and acceptance criteria

### Product and outlet catalog

- A master product is created once. Importing it into an outlet creates a `KitchenInventory` relationship, not a duplicate product.
- Global discontinue/availability changes affect every outlet. Outlet quantity and availability affect only that outlet. The UI must label these separately.
- The product cannot be hard-deleted when referenced by carts or orders. Existing order item snapshots remain unchanged after catalog edits.
- Product form values use the current model's categories and type enum; changing those enums requires a migration and client coordination.

### Coupons

- A code is unique after uppercase/trim normalization. Validate `startAt < endAt`, positive values, percentage `<= 100`, nonnegative minimum order, and usage limits before save.
- Coupon preview should show the same eligibility/discount result as checkout. Redemptions voided after cancellation must no longer count against usage limits.
- Initial release supports `GLOBAL` and `USER` scopes. Do not offer `KITCHEN` or `PROMOTER` until eligibility, mapping, and reporting rules are implemented and tested. Likewise, expose only discount types verified by the checkout calculation.
- Deactivation stops new uses; historical orders retain their applied discount snapshot.

### Driver onboarding

- Admin creates a driver in `PENDING`; the mobile is unique. A pending driver may authenticate and see profile, but may not go online or accept deliveries.
- Required documents and vehicle details must be defined in the verification policy. Each document has `PENDING`, `VERIFIED`, or `REJECTED`, reviewer, timestamp, and reason. Access to document files is restricted to authorized reviewers.
- Activation requires the required documents to be verified and at least one active kitchen mapping. Suspension prevents login/dispatch; handle already assigned deliveries with an explicit reassignment workflow before suspension where possible.
- Driver assignment must support multiple active outlet mappings. Removing a mapping must not silently strand an active delivery.

### Orders, payments, and refunds

- Admin order search is paginated and server-filtered. Details distinguish order, delivery, payment-attempt, and refund statuses.
- Customer 120-second cancellation and kitchen transition rules remain enforced by backend services. An admin exception action needs its own transition policy, required reason, actor ID, timestamp, and conflict handling.
- Reconciliation reads the provider state; it must not mark a payment paid or a refund processed by manual field update. Duplicate requests must be safe.

### COD settlement

- All delivered COD amounts assigned to a driver are visible across kitchens. One central handover may settle deliveries from several outlets.
- A handover records amount, receiving admin, time, note/reference, and exact delivery allocation. It cannot allocate an online, undelivered, already settled, or other driver's delivery. Total allocation must equal the received amount unless a documented partial-settlement policy is implemented.
- Repeating the same handover request must not create a second deposit. Corrections require a reversing entry and audit trail, not deletion.

## 5. Roles and access

Start with named roles such as `SUPER_ADMIN`, `CATALOG_MANAGER`, `OPERATIONS`, `DRIVER_VERIFIER`, and `FINANCE`. Permissions are actions, not a single broad `isAdmin` flag. Suggested permissions: `products.read/write`, `coupons.read/write`, `kitchens.read/write`, `drivers.read/verify/assign`, `orders.read/manage`, `payments.read/reconcile`, `settlements.read/create`, and `admins.manage`. One account may need several permissions; exact assignments can be configured in the implementation.

Every admin action must be scoped and logged server-side. Mask customer phone/address and driver document numbers in lists. Require explicit confirmation and reason for suspension, cancellation, refund action, and cash settlement.

## 6. Delivery priority

1. **Foundation:** admin identity/RBAC/audit, migrations, secure API and UI shell.
2. **Core setup:** master products, outlet onboarding/catalog, coupons (`GLOBAL`/`USER`), driver registration/verification/mapping.
3. **Operations:** cross-outlet dashboard, order/delivery search, payment/refund exception queue.
4. **Finance:** cross-outlet COD settlement and reconciliation, after the data model is agreed and migrated.

Each module is complete when its permission checks, validation, paging, audit records, empty/error states, and tests are present. Changes that affect customer checkout, kitchen work, or driver dispatch also need a full flow test.

## 7. Explicit exclusions from this scope

The repository has no working subscription/plan purchase, gift-card redemption, support-ticket, promoter management, payout, or AI-support administration flow. Those screens and APIs should not be included just because a placeholder page, enum, or table name exists. No marketplace vendor settlement is needed: the outlets are company-owned.
