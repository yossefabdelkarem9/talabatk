# Application Boundaries

To maintain sanity, reduce APK sizes, and enforce security, Talabatak V2 is physically divided into four separate application targets rather than hiding features behind UI toggles.

## 1. Customer Application (Mobile)
**Target**: App Store / Google Play
**Focus**: Discovery and Conversion.
- **Features**: Highly visual feeds, Algolia/Typesense search integration, Cart Engine, Checkout, Live driver tracking (Mapbox), Address management, Profile settings.
- **Data Access**: Reads `branches`, `products`. Writes `orders`.
- **State**: Complex local caching for offline browsing.

## 2. Merchant Application (Tablet/Mobile)
**Target**: Private Distribution / App Store (B2B)
**Focus**: Order fulfillment and Inventory.
- **Features**: Loud auditory alerts for incoming `sub_orders`, Kanban-style order progression (Pending -> Preparing -> Ready), Product availability toggles, Analytics dashboard.
- **Data Access**: Reads `sub_orders` where `merchantId` matches token. Writes to `products` and `branches`.
- **State**: Heavy use of real-time `snapshots()` for active orders.

## 3. Driver Application (Mobile)
**Target**: App Store / Google Play
**Focus**: Logistics and Navigation.
- **Features**: Background location broadcasting (via `flutter_background_geolocation`), Ping/Dispatch acceptance UI, Earnings dashboard, Wallet settlement integration (InstaPay/Fawry).
- **Data Access**: Writes continuous GPS points to `active_drivers`. Reads assigned `sub_orders`.
- **Hardware**: Heavy battery optimization required. Wakes screen on new dispatch pings.

## 4. Admin Dashboard (Web)
**Target**: Internal URLs (Firebase Hosting)
**Focus**: Ecosystem Governance.
- **Features**: Data grids (DataTables) viewing all users, merchants, and orders. Approval workflows. Coupon generation. Support ticket chat UI.
- **Data Access**: Read/Write access to the entire database via Admin SDK or Custom Claims.
- **State**: Primarily paginated, shallow fetches. No heavy real-time subscriptions except for live metrics.
