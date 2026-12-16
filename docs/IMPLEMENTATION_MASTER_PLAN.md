# Implementation Master Plan

> **Historical proposal — superseded.** This document describes an earlier V2 migration plan and is not the active roadmap. Use [the current implementation plan](../.azure/project-plan.md) and [verified status](./ACTIVE_STATUS.md).

This plan outlines the sequential phases to safely migrate the existing Talabatak MVP into the V2 Enterprise Marketplace architecture.

## Execution Rules
- **Rule 1:** Never implement a phase until the preceding phase is 100% stable and tested.
- **Rule 2:** Existing functionality must not break during the backend restructuring.

---

### Phase A & G: Core Backend & Architecture (Foundation)
*Effort: 1 Week*
1. Setup Melos Monorepo structure. Extract existing features into `packages/core_ui` and `packages/core_network`.
2. Deploy the `FIRESTORE_V2_DESIGN` schema to Firebase.
3. Deploy dual-write Cloud Functions to keep MVP collections in sync with V2 collections.
4. Establish Custom Claims via Firebase Auth for role management.
*Dependencies*: None.
*Risks*: Data corruption if dual-writes are incorrectly implemented.

### Phase B: Multi-Merchant Cart & Checkout (Customer App Refactor)
*Effort: 2 Weeks*
1. Redesign `CartProvider` and `CartEntity` to support grouped merchants (`List<MerchantCartGroup>`).
2. Update the checkout UI to display sub-totals per merchant and calculate the final Grand Total.
3. Modify the Order creation logic to write the parent `orders` document.
4. Deploy the Order Splitting Cloud Function to automatically generate `sub_orders`.
*Dependencies*: Phase A/G schemas.
*Risks*: Cart calculation discrepancies affecting payment gateways.

### Phase C: Merchant Panel (`talabatak_merchant`)
*Effort: 2.5 Weeks*
1. Scaffold the new Flutter application targeting Tablets/Mobile.
2. Implement Merchant Authentication (reading `merchant` custom claim).
3. Build the Dashboard, Product Management, and Order Kanban views.
4. Integrate real-time `snapshots()` to stream incoming `sub_orders`.
*Dependencies*: Phase B (Requires sub_orders to exist).

### Phase D & H: Delivery Application & Dispatch Engine (`talabatak_delivery`)
*Effort: 3 Weeks*
1. Scaffold the Driver App.
2. Implement Background Location Services (`flutter_background_geolocation`) pushing to `active_drivers`.
3. Develop the Cloud Functions Gen 2 Dispatch Engine (Geo-querying, scoring, pinging).
4. Build the Driver UI (Accept/Reject pings, map navigation, status updates).
*Dependencies*: Phase C (Merchants must trigger `ReadyForPickup`).
*Risks*: Battery drain on driver devices; race conditions during order acceptance.

### Phase F: Payments Strategy
*Effort: 1.5 Weeks*
1. Implement the Strategy Pattern interface in `packages/core_payment`.
2. Integrate Vodafone Cash and InstaPay endpoints.
3. Configure secure webhook listeners via Cloud Functions to verify HMAC signatures and update order statuses.
*Dependencies*: Phase B.

### Phase E: Admin Panel (`talabatak_admin`)
*Effort: 2 Weeks*
1. Scaffold the Flutter Web application.
2. Build data tables for Users, Merchants, Drivers, and Orders.
3. Implement approval workflows for pending Merchants and Drivers.
4. Implement live analytics charts.
*Dependencies*: Data generation from all previous phases.
