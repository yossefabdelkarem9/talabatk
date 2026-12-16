# Firebase Analytics Report

## Overview
Talabatak has integrated `firebase_analytics` to provide deep insights into user behavior, feature adoption, and e-commerce conversion rates.

## Service Implementation
File: `lib/data/services/analytics_service.dart`

The service acts as a centralized wrapper around `FirebaseAnalytics`. It leverages `AppEnv` to ensure that events are only transmitted to Firebase in production, keeping the development environment noise-free.

## Tracked Events

### Core Identity
- `login` & `sign_up` (Tracks method: Google vs Email)
- `logout`
- `profile_completed`

### Location & Logistics
- `map_picker_opened`
- `address_added` / `address_edited` / `address_deleted`
- `address_set_default`

### E-commerce Pipeline
- `search`: Tracks what users are searching for.
- `view_restaurant`: Tracks restaurant interest.
- `add_to_cart`: Tracks item intent (Logs Item ID, Name, Price, Quantity).
- `begin_checkout`: Tracks intent to purchase (Logs Subtotal Value).
- `order_created`: Tracks successful conversion (Logs Order ID and Total Value).

## Impact
By utilizing standard Firebase E-commerce events (`logAddToCart`, `logBeginCheckout`), the data seamlessly integrates into Google Analytics 4 (GA4) dashboards for immediate monetization and drop-off analysis.
