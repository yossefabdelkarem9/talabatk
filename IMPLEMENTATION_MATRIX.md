# Talabatak Ecosystem - Full Verification Audit Matrix

> **Historical audit snapshot.** Status entries and test counts are not current release evidence. Use [the current status](docs/ACTIVE_STATUS.md) and [implementation plan](.azure/project-plan.md).

## 1. Files Modified & Created

### Modified Files (Recent Implementation)
- `apps/talabatak_admin/lib/main.dart` (Full rewrite to include 5 Admin Tabs)
- `apps/talabatak_merchant/lib/presentation/screens/home/tabs/orders_tab.dart` (Refactored for Batch Updates, Scoring Dispatch, Active/Past History)
- `apps/talabatak_driver/lib/presentation/screens/home/driver_home_screen.dart` (Refactored for Batch Updates, Next-driver routing, History navigation)
- `apps/talabatak_customer/lib/presentation/screens/order/order_details_screen.dart` (Mapped detailed driver statuses to timeline)
- `apps/talabatak_customer/lib/data/services/firebase_service.dart` (Fixed Web Crashlytics instantiation)
- `apps/talabatak_customer/lib/data/services/crashlytics_service.dart` (Hardened web platform checking)
- `firestore.rules` (Upgraded to Production-grade Custom Claims)

### Created Files (Recent Implementation)
- `apps/talabatak_admin/lib/presentation/screens/dashboard/tabs/metrics_tab.dart` (Live aggregate metrics)
- `apps/talabatak_driver/lib/presentation/screens/home/driver_history_screen.dart` (Driver Wallet & History)
- `functions/index.js` (FCM and Claims triggers)
- `functions/package.json`

## 2. Firestore Architecture Implemented

### Collections Used
- `users` (Roles: customer, merchant owner, driver, admin)
- `merchants` (Store profiles, sub-collection: `products`)
- `drivers` (Live locations, availability status)
- `orders` (Parent multi-merchant order, totals, customer data)
- `sub_orders` (Merchant-specific child orders, driver assignment, detailed statuses)
- `categories`

## 3. Cloud Functions Implemented
1. `onSubOrderUpdate`: Triggers Push Notifications to Customer and Driver based on state transitions.
2. `onSubOrderCreate`: Triggers Push Notification to Merchant on new order.
3. `setRole`: Callable function for Admin to grant Custom Claims (`admin`, `merchant`, `driver`).

## 4. Security Rules Added
- Strict Custom Claims validation (`request.auth.token.admin`).
- Role-Based Access Control (RBAC):
  - Merchants can only Write their own `products` and read own `sub_orders`.
  - Drivers can only Write their own `drivers` profile and update assigned `sub_orders`.
  - Customers can only read/write their own `users` profile, `orders`, and `sub_orders`.
  - Admin has full Global Read/Write bypass (`isAdmin()`).

## 5. Screens Implemented per Application

**Customer App:**
- `LoginScreen`, `RegisterScreen`, `HomeScreen`, `OrdersScreen` (Active/Past), `OrderDetailsScreen` (Live Timeline), `CartScreen`, `CheckoutScreen`, `ProfileScreen`.

**Merchant App:**
- `MerchantLoginScreen`, `MerchantHomeScreen`, `DashboardTab`, `OrdersTab` (Active/History Splits), `ProductsScreen` (Add/Edit Menu Items).

**Driver App:**
- `DriverLoginScreen`, `DriverHomeScreen` (Live delivery tracker), `DriverHistoryScreen` (Wallet and Past Deliveries).

**Admin Dashboard:**
- `AdminDashboardScreen` (NavigationRail containing `MerchantsTab`, `DriversTab`, `UsersTab`, `OrdersTab`, `MetricsTab`).

---

## 6. Blueprint Requirement Matrix

### 🟢 CORE ARCHITECTURE & ECOSYSTEM
| Requirement | Status | Notes |
|-------------|--------|-------|
| 4 Independent Apps (Customer, Merchant, Driver, Admin) | ✅ Implemented | Monorepo separated by directories. |
| Firebase Integration (Auth, Firestore, Crashlytics, Analytics) | ✅ Implemented | Core services initialized and wrapped in service classes. |
| Role Management (Custom Claims) | ✅ Implemented | Handled via `setRole` Cloud Function and Enforced in Firestore Rules. |
| Order / Sub-Order Splitting | ✅ Implemented | `FirestoreOrderRepository` successfully splits cart into parent and sub_orders. |
| Batch Updates for Status Synchronization | ✅ Implemented | Driver/Merchant both update `orders` and `sub_orders` simultaneously in a Transaction/Batch. |

### 🟢 CUSTOMER APP
| Requirement | Status | Notes |
|-------------|--------|-------|
| Realtime Order Timeline | ✅ Implemented | Custom switch map aligns complex statuses into 5 clean frontend steps. |
| Cart & Checkout Engine | ✅ Implemented | Calculates Subtotal, Delivery Fee, Taxes cleanly. |
| Readable Address & Geocoding | ✅ Implemented | Uses `flutter_map` and stores `addressText` and `lat/lng`. |
| Shimmer Loading & Glassmorphism | ⚠️ Partially Implemented | Shimmer exists (`OrderSkeleton`), Glassmorphism is missing. |

### 🟡 MERCHANT APP
| Requirement | Status | Notes |
|-------------|--------|-------|
| Store & Product Management | ⚠️ Partially Implemented | Products can be added, but image uploading and variation management is basic. |
| Receive & Accept/Reject Orders | ✅ Implemented | `orders_tab` successfully changes states. |
| Order History | ✅ Implemented | Filtered directly in `OrdersTab`. |

### 🟡 DRIVER APP
| Requirement | Status | Notes |
|-------------|--------|-------|
| Live Location Tracking | ✅ Implemented | Driver GPS is written to `drivers/{uid}` and the unified Customer order details screen renders the live driver location. |
| Order Flow (Assigned -> Picked Up -> Delivered) | ✅ Implemented | Full state machine buttons implemented in `DriverHomeScreen`. |
| Wallet & Earnings | ⚠️ Partially Implemented | `DriverHistoryScreen` shows raw count * 15 EGP, lacks actual payout/balance tracking. |
| Smart Delivery Card (WhatsApp, Call, Navigate) | ✅ Implemented | Unified Driver order card exposes Call, WhatsApp, and navigation actions; device-level verification remains. |

### 🟡 ADMIN DASHBOARD
| Requirement | Status | Notes |
|-------------|--------|-------|
| Suspend/Approve Merchants & Drivers | ✅ Implemented | Built into `MerchantsTab` and `DriversTab` toggles. |
| Ban Users | ✅ Implemented | Built into `UsersTab`. |
| Override Orders & Reassign Drivers | ✅ Implemented | Built into `OrdersTab` PopupMenuButton. |
| Metrics (Revenue, Active Counts) | ✅ Implemented | Built into `MetricsTab` using `aggregate()` and `.count()`. |

### 🟡 DISPATCH ENGINE & NOTIFICATIONS
| Requirement | Status | Notes |
|-------------|--------|-------|
| Distance-based Dispatch Scoring | ⚠️ Partially Implemented | Backend Haversine scoring is now implemented in `functions/index.js`; pending Blaze deployment and live verification. |
| Prevent Duplicate Assignment | ✅ Implemented | Uses `runTransaction` in `_acceptOrder`. |
| Fallback / Timeout Routing | ⚠️ Partially Implemented | 45-second offer timeout and rejected-driver fallback are implemented in Functions; pending production deployment and load tests. |
| Firebase Cloud Messaging (FCM) | ⚠️ Partially Implemented | Client token persistence and backend sender are implemented; pending Blaze deployment and device-level delivery tests. |

### ❌ MISSING PRODUCTION REQUIREMENTS
| Requirement | Status | Notes |
|-------------|--------|-------|
| Firestore Cost Optimization (Pagination, Limits) | ❌ Not Implemented | Most Streams pull full collections instead of paginated lists. |
| Offline Mode for Drivers | ❌ Not Implemented | Driver flow crashes if internet drops between "Picked Up" and "Delivered". |
| Audit Logs | ⚠️ Partially Implemented | Backend lifecycle, timeout, and stuck-order audit events are implemented; broader admin/merchant mutation coverage remains. |
| Disaster Recovery / Escalation | ⚠️ Partially Implemented | Scheduled stuck-order detection is implemented for 60-minute escalation; restore drills and operational runbooks remain. |
| Payment Gateway Integrations | ❌ Not Implemented | Wallet/InstaPay/Vodafone Cash scaffolds do not exist yet. |

---

## 7. Remaining Tasks for True Production Deployment

1. **Complete production verification:** Deploy Functions after Blaze upgrade and verify FCM, dispatch, timeout, and audit behavior against real devices.
2. **Harden live map and dispatch edge cases:** Validate missing coordinates, offline drivers, stale offers, and repeated retries.
3. **Implement Pagination:** Refactor Admin and Merchant streams to use `.limit(20)` and "Load More" controllers to optimize Firestore reads.
4. **Expand Audit Logging:** Cover admin bans, approvals, manual reassignments, and merchant mutations.
5. **Deploy Functions & Rules:** Upgrade to Blaze, deploy Functions/indexes/rules, then run end-to-end acceptance tests.

> **Execution update — 27 October 2026:** Backend hardening started. Dispatch now uses Haversine distance, short-lived
> driver offers, transactional protection, FCM token delivery, invalid-token cleanup, and scheduled timeout recovery.
> These changes are code-complete and linted locally, but are not considered live until Firebase deployment and device tests pass.
