import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:talabatak_customer/core/logger/app_logger.dart';
import 'package:talabatak_customer/core/env/app_env.dart';
import 'package:talabatak_customer/firebase_options.dart';

/// Central Firebase initialization service.
///
/// Responsibilities:
/// - Initialize [Firebase] core before any other Firebase service is used.
/// - Wire up [FlutterError.onError] → Crashlytics.
/// - Register [PlatformDispatcher.onError] for uncaught async errors.
///
/// Call [FirebaseService.initialize] exactly once, before [runApp].
class FirebaseService {
  FirebaseService._();

  static bool _initialized = false;
  static late FirebaseApp _app;

  static FirebaseApp get app {
    assert(_initialized, 'FirebaseService.initialize() must be called first.');
    return _app;
  }

  static bool get isInitialized => _initialized;

  /// Initialize Firebase and all platform-level error handlers.
  /// Must be called after [WidgetsFlutterBinding.ensureInitialized].
  static Future<void> initialize() async {
    if (_initialized) {
      AppLogger.warning(
        'FirebaseService.initialize() called multiple times.',
        tag: 'FirebaseService',
      );
      return;
    }

    try {
      AppLogger.info('Initializing Firebase...', tag: 'FirebaseService');
      if (AppEnv.firebaseMode != 'emulator' && AppEnv.firebaseMode != 'live') {
        throw StateError(
          'Unsupported FIREBASE_MODE "${AppEnv.firebaseMode}". '
          'Use "emulator" or explicitly opt in to "live".',
        );
      }

      final options = DefaultFirebaseOptions.currentPlatform;
      _app = await Firebase.initializeApp(
        options: AppEnv.useFirebaseEmulators
            ? FirebaseOptions(
                apiKey: options.apiKey,
                appId: options.appId,
                messagingSenderId: options.messagingSenderId,
                projectId: AppEnv.emulatorProjectId,
                authDomain: options.authDomain,
                storageBucket: '${AppEnv.emulatorProjectId}.appspot.com',
                measurementId: options.measurementId,
              )
            : options,
      );

      if (AppEnv.useFirebaseEmulators) {
        final host = AppEnv.firebaseEmulatorHost;
        await FirebaseAuth.instance.useAuthEmulator(host, 9099);
        FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
        FirebaseStorage.instance.useStorageEmulator(host, 9199);
        AppLogger.info(
          'Connected Auth, Firestore, and Storage to Firebase Emulator at $host.',
          tag: 'FirebaseService',
        );
      } else {
        AppLogger.warning(
          'Using live Firebase because FIREBASE_MODE=live was explicitly set.',
          tag: 'FirebaseService',
        );
      }

      // Configure Crashlytics
      if (AppEnv.enableCrashlytics && !kIsWeb) {
        await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
          true,
        );

        // Catch Flutter framework errors
        FlutterError.onError =
            FirebaseCrashlytics.instance.recordFlutterFatalError;

        // Catch errors outside Flutter's error handling (async/isolates)
        PlatformDispatcher.instance.onError = (error, stack) {
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
          return true;
        };

        AppLogger.info(
          'Crashlytics initialized and error handlers wired.',
          tag: 'FirebaseService',
        );
      } else {
        // In development, still log Flutter errors to console
        FlutterError.onError = (details) {
          FlutterError.presentError(details);
          AppLogger.error(
            'Flutter error caught',
            tag: 'FlutterError',
            error: details.exception,
            stackTrace: details.stack,
          );
        };
      }

      _initialized = true;
      AppLogger.info(
        'Firebase initialized successfully. Project: ${_app.options.projectId}',
        tag: 'FirebaseService',
      );
    } on FirebaseException catch (e, stack) {
      AppLogger.error(
        'Firebase initialization failed: ${e.message}',
        tag: 'FirebaseService',
        error: e,
        stackTrace: stack,
      );
      rethrow;
    } catch (e, stack) {
      AppLogger.error(
        'Unexpected error during Firebase initialization',
        tag: 'FirebaseService',
        error: e,
        stackTrace: stack,
      );
      rethrow;
    }
  }
}
