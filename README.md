# Talabatak (طلباتك)

A premium, production-ready food delivery marketplace platform built with Flutter and Firebase.

## 📱 Overview

Talabatak is a scalable, end-to-end food delivery MVP demonstrating Clean Architecture, advanced state management, real-time logistics, and robust security. It supports multiple authentication methods, reverse geocoding, a complex shopping cart engine, and a complete order management lifecycle.

## ✨ Features

- **Authentication:** Google OAuth & Email/Password with persistent sessions.
- **Location Services:** Interactive map picker with Mapbox/Google Maps integration and reverse geocoding for human-readable addresses.
- **Catalog Navigation:** Dynamic category and restaurant filtering with rapid debounced search.
- **Cart Engine:** Multi-item cart supporting complex business rules (single-restaurant restriction) and local persistence.
- **Real-Time Orders:** Live order status tracking using Firestore data streams.
- **Offline Resilience:** Global connectivity listener displaying offline banners and utilizing cached local preferences.
- **Accessibility & UX:** VoiceOver/TalkBack support, Shimmer skeletons, and unified empty/error state handling.

## 🏗 Architecture

Talabatak adheres to **Clean Architecture**:
- **Presentation Layer:** Flutter UI widgets, `Provider` for state management, and `GoRouter` for deep-linkable navigation.
- **Domain Layer:** Pure Dart entities (`UserEntity`, `CartEntity`, `OrderEntity`) and use cases mapping the business logic independently of any framework.
- **Data Layer:** Repository implementations handling data fetching, caching via `shared_preferences`, and Firebase integrations.
- **DI Container:** `get_it` controls the lifecycle of services and providers.

## 🚀 Setup Instructions

### 1. Prerequisites
- Flutter SDK (v3.24.x)
- Dart SDK
- Firebase CLI (`firebase-tools`)

### 2. Installation
```bash
git clone https://github.com/your-username/talabatk.git
cd talabatk
flutter pub get
```

### 3. Firebase Configuration
Ensure you configure the Firebase project using the `flutterfire_cli`:
```bash
flutterfire configure
```
Deploy the security rules and indexes:
```bash
firebase deploy --only firestore,storage
```

### 4. Run the App
```bash
flutter run
```

## 🧪 Testing

Talabatak is backed by a comprehensive suite of 169+ unit and widget tests achieving >85% coverage.
To run the tests:
```bash
flutter test
```
To run static analysis:
```bash
flutter analyze
```

## 📈 Monitoring & CI/CD
- **Analytics:** Integrated Firebase Analytics tracking the e-commerce lifecycle (`add_to_cart`, `begin_checkout`, `order_created`).
- **Crashlytics:** Active Firebase Crashlytics capturing Dart asynchronous errors and fatal UI exceptions.
- **CI/CD:** GitHub Actions pipeline automatically checks formatting, runs analysis, executes all tests, and builds Web/APK binaries on push.

---
*Built with ❤️ utilizing Flutter and Firebase.*
