# MVP to V2 Migration Plan

Upgrading Talabatak from an MVP food ordering application to an enterprise marketplace ecosystem requires a zero-downtime, phased migration strategy to prevent data loss for existing users.

## Phase 1: Database Restructuring (Cloud Functions)
Before altering the client apps, the backend data structures must be upgraded to support V2 schemas.
1. **Schema Deployment**: Deploy the new Firestore Security Rules enforcing custom claims.
2. **Backfill Script**: A Node.js admin script scans the current `restaurants` collection and migrates them into the new `merchants` and `branches` sub-collections.
3. **Data Parity**: During the transition, Cloud Functions will dual-write MVP documents (e.g., MVP `Order`) to V2 documents (e.g., `orders` and `sub_orders`) so the old app continues to function.

## 2. Phase 2: Monorepo Refactoring
1. **Melos Implementation**: The current Flutter repository is transformed into a monorepo using `melos`.
2. **Package Extraction**:
   - Extract `lib/core/theme` -> `packages/core_ui`
   - Extract `lib/core/network` -> `packages/core_network`
   - Extract `lib/domain/entities` -> `packages/core_models`
3. **App Initialization**: Create the scaffolds for `merchant_app`, `driver_app`, and `admin_dashboard`.

## 3. Phase 3: Customer App Update
The Customer App receives an OTA update (via App/Play Store).
- The cart engine is updated to allow multi-merchant items.
- The UI checkout flow is updated to reflect the master `Order`.
- History view is updated to read from `sub_orders`.

## 4. Phase 4: App Rollouts
1. **Admin Dashboard**: Deployed via Firebase Hosting (Web). Used internally to monitor the ecosystem and approve pending merchants/drivers.
2. **Merchant App**: Rolled out to existing MVP restaurant owners. They use their existing Auth credentials, which are granted the `merchant_owner` custom claim by the Admin.
3. **Driver App**: Launched to onboard the first fleet. Real-time geohashing mechanics are activated.

## 5. Phase 5: Sunset Legacy Systems
- Once 95%+ of customers have updated to the V2 app, the dual-write Cloud Functions are deprecated and disabled to save Firestore costs.
- The old `restaurants` MVP collection is archived and deleted.
