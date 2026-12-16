# Talabatak (طلباتك)

Talabatak is a Flutter/Firebase multi-role delivery marketplace under active development. It is **not currently certified as production-ready**. See [the verified status](docs/ACTIVE_STATUS.md) and [the Arabic implementation plan](.azure/project-plan.md) before relying on feature or deployment claims.

## Repository layout

- `apps/talabatak_customer/` — the single active Flutter application for customers, merchants, drivers, and administrators. Its historical package name is retained for import compatibility.
- `apps/talabatak_merchant/`, `apps/talabatak_driver/`, `apps/talabatak_admin/` — preserved legacy implementations; excluded from the workspace, CI, and release builds.
- `functions/` — Firebase Cloud Functions.
- `packages/` — shared Flutter packages.
- `firestore.rules`, `storage.rules`, `firestore.indexes.json` — Firebase policy and index sources.

The single release target is the unified Flutter app. Role-specific screens are gated by the authenticated account role; Firebase rules and Functions remain the authorization boundary.

## Current capability and gaps

The codebase includes customer catalog/cart/order flows, merchant and driver role screens, admin operations, Firebase rules and Functions code, and unit/integration tests. Some prior development reports record successful builds and deployments; those results have not been independently re-run as part of this checkout.

The following are **not complete production capabilities**:

- Driver and merchant wallets are not backed by a reconciled, auditable financial ledger.
- Product CSV import is not implemented.
- Grocery, produce, restaurant, and pharmacy workflows need type-specific validation and acceptance tests.
- Firebase Functions and the temporary role-rule bridges require deployment and security verification before production.
- Current documentation has historical claims that must not be interpreted as a present-day release sign-off.

## Local setup

Prerequisites: Flutter/Dart versions compatible with the unified app's `pubspec.yaml`, Node.js 24 for `functions/`, and Firebase CLI for Emulator Suite commands.

Run the local Auth, Firestore, and Storage emulators together with the unified app using one command:

```bash
bash scripts/run_local.sh
```

The script locates the repository root automatically, uses `npx` for Firebase CLI, picks Flutter from `PATH` or `$HOME/flutter/bin/flutter`, and serves the app at `http://127.0.0.1:5173`. From inside `apps/talabatak_customer/`, use:

```bash
bash ../../scripts/run_local.sh
```

The unified app defaults to the local Auth, Firestore, and Storage emulators in every build mode. FCM, Analytics, and Crashlytics are disabled in emulator mode. The live backend is opt-in only with `--dart-define=FIREBASE_MODE=live`; do not use that during free development.
To run on a physical device, start emulators separately and pass the development machine LAN address using `--dart-define=FIREBASE_EMULATOR_HOST=<LAN-IP>`. Android emulators use `10.0.2.2`; Web and desktop default to `127.0.0.1`.

To test Cloud Functions locally, install Node.js 24 and the `functions/` dependencies, then start the Functions Emulator too. Local Functions explicitly suppress FCM sends. The live Firebase project is available only through the explicit `production` alias / project ID; do not deploy until billing, security rules, and release approval have been reviewed.

## Tests and release evidence

Run analysis, tests, and client builds from `apps/talabatak_customer/`. The number of tests and build/deployment status must be taken from fresh command output, not copied from older README or sprint reports. Before a release, run Emulator Rules tests, an end-to-end order-to-settlement scenario, and production builds for the unified app's supported platforms.

Latest verification for the unified-role changes: `flutter test` passed **206 tests**, `flutter analyze` reported no issues, and `flutter build web --release` succeeded. Android builds, full emulator regression, and live deployment were not part of this verification.

## Operations and decisions

The first payment release is documented as cash on delivery. Electronic payment, commission rates, merchant/driver settlement policy, pharmacy restrictions, launch geography, and cloud budget require explicit product-owner decisions; see the implementation plan.

Keep credentials out of source control and documentation. Use local ignored secret files only for development, and managed CI secrets for deployment.
