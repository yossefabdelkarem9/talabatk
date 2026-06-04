import 'package:flutter/foundation.dart';

/// Application environment configuration.
/// Distinguishes between development and production builds.
enum AppEnvironment { development, production }

class AppEnv {
  AppEnv._();

  static AppEnvironment _environment = AppEnvironment.development;

  static AppEnvironment get environment => _environment;

  static bool get isDevelopment => _environment == AppEnvironment.development;
  static bool get isProduction => _environment == AppEnvironment.production;

  /// Initialize the environment. Call this before [Firebase.initializeApp].
  static void initialize({AppEnvironment env = AppEnvironment.development}) {
    _environment = env;
    if (kDebugMode) {
      // In debug mode, always treat as development regardless
      _environment = AppEnvironment.development;
    } else {
      _environment = AppEnvironment.production;
    }
  }

  /// Firebase project configuration identifiers
  static String get projectId =>
      isProduction ? 'talabatk-prod' : 'talabatk-dev';

  /// Base URL for any REST API calls (future phases)
  static String get apiBaseUrl => isProduction
      ? 'https://api.talabatak.com/v1'
      : 'https://api-dev.talabatak.com/v1';

  /// Enable verbose logging only in development
  static bool get enableVerboseLogging => isDevelopment;

  /// Enable Firebase Crashlytics reporting only in production
  static bool get enableCrashlytics => isProduction || !kDebugMode;

  /// Enable Firebase Analytics only in production
  static bool get enableAnalytics => isProduction;
}
