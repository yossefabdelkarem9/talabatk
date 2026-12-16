# Talabatak Implementation Status

> **Historical snapshot — superseded.** Its counts and missing-feature list are from an earlier phase. Use [the current verified status](./ACTIVE_STATUS.md) and [implementation plan](../.azure/project-plan.md).

*Last Audited: Initial Phase of Production-Ready MVP Transformation*

This document provides a strictly code-based reality check of the Talabatak implementation, serving as the baseline for the upcoming completion phases.

## 1. Implemented

*   **Architecture & Infrastructure:**
    *   **Clean Architecture:** Strict separation of `domain`, `data`, and `presentation` layers is in place.
    *   **State Management:** `Provider` pattern with sealed state classes (`AuthState`, `AddressState`, `CategoryState`, `RestaurantState`, `MenuState`).
    *   **Dependency Injection:** `GetIt` (`ServiceLocator`) is fully wired for services, repositories, use cases, and providers.
    *   **Routing:** `GoRouter` with `AppRouter` and `RouteGuard` successfully handling auth-state redirects without loops.
*   **Firebase Foundation:**
    *   Configured for Android, iOS, and Web.
    *   `FirestoreService` generic CRUD and sub-collection handlers exist.
    *   `AuthService` with Google Sign-in and Phone Auth base implementations.
*   **Module 7: Address Management:**
    *   Full CRUD operations backed by Firestore.
    *   Map Picker screen (`flutter_map` + `geolocator`).
    *   Default address logic via User document reference.
*   **Module 8: Restaurants & Categories:**
    *   Domain entities (`RestaurantEntity`, `CategoryEntity`, `MenuItemEntity`) with computed fields.
    *   Firestore models and repositories with local caching (`SharedPreferences`).
    *   `HomeScreen` with feed, horizontal scrolling categories, and popular items.
    *   `RestaurantDetailsScreen` with sliver app bar and categorized menu items.
    *   Client-side debounce search.
*   **Email/Password Authentication:**
    *   Full Domain & Data layer logic implemented (Register, Sign-in, Verification, Password Reset).
    *   UI Screens implemented: `EmailLoginScreen`, `EmailRegisterScreen`, `ForgotPasswordScreen`, `VerifyEmailScreen`.
    *   `RouteGuard` enforces Email Verification.
*   **Testing & CI:**
    *   133/133 unit tests passing (entities, providers, router).
    *   Zero lint issues (`flutter analyze` clean).
    *   Web and APK builds succeeding.

## 2. Partially Implemented

*   **Phone Authentication:**
    *   UI screens (`PhoneInputScreen`, `OtpScreen`) and providers exist.
    *   *Blocker:* Firebase regional SMS restrictions block actual OTP delivery in current configuration.

## 3. Missing

## Phase 3: Profile Management (✅ Implemented)
**Goal:** Allow users to update their profile information and avatar, and delete their account.

### Completed Tasks
- [x] Create `StorageRepository` and `StorageRepositoryImpl`.
- [x] Create Use Cases: `UploadProfilePictureUseCase`, `DeleteProfilePictureUseCase`, `PickImageUseCase`, `DeleteAccountUseCase`.
- [x] Inject Storage dependencies into `service_locator.dart`.
- [x] Create `ProfileProvider` to manage UI state cleanly without polluting `AuthProvider`.
- [x] Handle `photoUrl` deletion in `AuthRepositoryImpl` using `FieldValue.delete()`.
- [x] Build `ProfileScreen` with robust form validation and `CachedNetworkImage` with fallback logic.
- [x] Wire `ProfileScreen` into `HomeScreen` bottom navigation bar.
- [x] Secure `deleteAccount()` with a confirmation dialog and rigorous session clearing.

*   **Reverse Geocoding:**
    *   `geocoding` package is in `pubspec.yaml`, but the Map Picker currently saves and displays raw coordinates instead of human-readable addresses (City, Area, Street).
*   **Module 9: Shopping Cart:**
    *   Currently stubbed as a `SnackBar` in `RestaurantDetailsScreen`.
    *   Missing `CartEntity`, `CartProvider`, business logic (1 restaurant per cart rule).
*   **Checkout & Orders System:**
    *   No Checkout Screen (Address + Cart validation).
    *   No Orders collection, tracking, or timeline UI.

## 4. Needs Refactor / Attention

*   **Map Picker UX:** Stop showing coordinates to users; must switch to `formattedAddress`.
*   **Profile Integration:** Merge `ProfileCompletionScreen` logic into a cohesive Profile Management module.
*   **Error Handling UI:** Need standardized empty/error states and retry buttons across all dynamic screens (MVP Polish).
