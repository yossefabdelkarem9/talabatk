# Talabatak Ecosystem V2: Enterprise Architecture

## 1. Executive Summary
Talabatak V2 transitions from a monolithic MVP food ordering app to a robust, scalable marketplace ecosystem. The system will support 100,000+ daily users, 10,000+ merchants, and 5,000+ drivers simultaneously. It facilitates multi-tenant commerce across multiple verticals (Food, Pharmacy, Groceries, etc.) via four distinct applications governed by a unified backend.

## 2. Platform Boundaries
The ecosystem is split into four discrete Flutter applications. To maximize code reuse and maintain consistency, the codebase will migrate to a **Monorepo (Melos)** structure.

### Workspace Structure
```text
talabatak_workspace/
├── apps/
│   ├── customer_app/      # Mobile (Android/iOS)
│   ├── merchant_app/      # Mobile/Tablet (Android/iOS)
│   ├── driver_app/        # Mobile (Android/iOS)
│   └── admin_dashboard/   # Flutter Web
├── packages/
│   ├── core_ui/           # Shared themes, typography, buttons, skeletons
│   ├── core_network/      # Shared API clients, interceptors
│   ├── core_models/       # Shared Domain Entities & DTOs
│   ├── core_payment/      # Payment gateway abstractions
│   └── core_location/     # Maps, reverse geocoding, geolocation
└── cloud_functions/       # Firebase Cloud Functions (TypeScript/Node.js)
```

## 3. Technology Stack
*   **Frontend Framework**: Flutter (v3.24+)
*   **State Management**: Provider / Riverpod (Standardized across all apps)
*   **Dependency Injection**: `get_it`
*   **Routing**: `go_router`
*   **Database**: Cloud Firestore (NoSQL)
*   **Storage**: Firebase Cloud Storage
*   **Compute**: Firebase Cloud Functions (Gen 2)
*   **Authentication**: Firebase Auth + Custom Claims for RBAC
*   **Search**: Typesense or Algolia (Scalable full-text search)

## 4. Software Architecture (Clean Architecture)
Every application in the ecosystem will strictly adhere to Clean Architecture principles to decouple business logic from the UI and Data constraints.

1.  **Presentation Layer**: Flutter UI, Blocs/Providers, Route Guards.
2.  **Domain Layer**: Pure Dart entities, abstract repositories, and distinct UseCases (e.g., `AcceptOrderUseCase`).
3.  **Data Layer**: Firebase Data sources, Local Caching (`shared_preferences`/`isar`), DTO mapping.

## 5. Scalability Considerations

### 5.1 Connection Limits & Read/Write Quotas
Firestore has soft limits on concurrent connections and write rates (10,000 writes/sec). To mitigate:
*   **Denormalization**: Read-heavy views (like the Customer home feed) will read from pre-aggregated, flattened documents instead of joining collections.
*   **Caching**: Extensive use of aggressive offline caching. Static data (Categories, Brands) cached for 24 hours.

### 5.2 Real-Time Efficiency
*   Drivers and active orders utilize Firestore `snapshots()`. To prevent excessive read billing, location updates will be batched (e.g., every 5-10 seconds) rather than streaming 60 times a second.
*   Once an order completes, real-time listeners are instantly disposed.

### 5.3 Micro-Services via Cloud Functions
Heavy compute tasks are offloaded from the client:
*   **Order Splitting**: Splitting a multi-merchant cart into distinct orders.
*   **Dispatching**: Assigning drivers based on geo-queries.
*   **Ledger Updates**: Calculating merchant payouts and driver commissions.
