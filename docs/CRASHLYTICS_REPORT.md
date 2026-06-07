# Firebase Crashlytics Report

## Overview
Talabatak is equipped with robust stability monitoring through `firebase_crashlytics`. This ensures any runtime errors in production are immediately logged with stack traces for rapid triage.

## Implementation Details
File: `lib/main.dart`

Crashlytics is strictly enabled in production/release mode (`AppEnv.enableCrashlytics`) to prevent local debugging errors from skewing production metrics.

### Captured Scenarios:
1. **Flutter Framework Errors**:
   `FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;`
   Captures UI rendering issues and framework-level exceptions.

2. **Asynchronous/Dart Errors**:
   `PlatformDispatcher.instance.onError` is routed to Crashlytics. This captures unhandled exceptions in Dart Futures, Streams, and Provider state management layers.

## Benefits
- **Zero-Day Discovery**: Detects edge-case runtime failures that slip through QA.
- **Velocity**: Detailed stack traces map directly to the Dart codebase for fast fixes.
- **User Confidence**: Reduces the MTTR (Mean Time to Resolution) for critical crashes, ensuring high retention.
