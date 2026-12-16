import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import '../../core/logger/app_logger.dart';
import '../../core/env/app_env.dart';

import 'package:flutter/foundation.dart';

/// Crashlytics service wrapping [FirebaseCrashlytics].
///
/// In development, errors are only logged to the console.
/// In production, errors are reported to the Firebase Crashlytics dashboard.
class CrashlyticsService {
  CrashlyticsService({FirebaseCrashlytics? crashlytics})
      : _crashlytics = kIsWeb ? null : (crashlytics ?? FirebaseCrashlytics.instance);

  final FirebaseCrashlytics? _crashlytics;
  static const String _tag = 'CrashlyticsService';

  // ─── Configuration ────────────────────────────────────────────────

  /// Enable or disable Crashlytics data collection.
  Future<void> setEnabled(bool enabled) async {
    if (kIsWeb || _crashlytics == null) return;
    await _crashlytics.setCrashlyticsCollectionEnabled(enabled);
    AppLogger.info('Crashlytics enabled: $enabled', tag: _tag);
  }

  // ─── User Context ─────────────────────────────────────────────────

  /// Attach a user identifier to all subsequent crash reports.
  Future<void> setUserIdentifier(String userId) async {
    if (!AppEnv.enableCrashlytics || kIsWeb || _crashlytics == null) {
      AppLogger.debug('Crashlytics [setUserIdentifier]: $userId', tag: _tag);
      return;
    }
    try {
      await _crashlytics.setUserIdentifier(userId);
    } catch (e) {
      AppLogger.warning('Failed to set Crashlytics user identifier', tag: _tag);
    }
  }

  /// Clear the user identifier (call on sign-out).
  Future<void> clearUserIdentifier() async {
    if (!AppEnv.enableCrashlytics || kIsWeb || _crashlytics == null) return;
    try {
      await _crashlytics.setUserIdentifier('');
    } catch (e) {
      AppLogger.warning('Failed to clear Crashlytics user identifier', tag: _tag);
    }
  }

  /// Set a custom key-value pair for additional crash context.
  Future<void> setCustomKey(String key, Object value) async {
    if (!AppEnv.enableCrashlytics || kIsWeb || _crashlytics == null) {
      AppLogger.debug('Crashlytics [customKey]: $key=$value', tag: _tag);
      return;
    }
    try {
      await _crashlytics.setCustomKey(key, value);
    } catch (e) {
      AppLogger.warning('Failed to set Crashlytics custom key: $key', tag: _tag);
    }
  }

  // ─── Error Recording ──────────────────────────────────────────────

  /// Record a non-fatal error with optional context.
  Future<void> recordError(
    Object exception,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
    Map<String, dynamic>? context,
  }) async {
    AppLogger.error(
      'Crash recorded: $exception ${reason ?? ''}',
      tag: _tag,
      error: exception,
      stackTrace: stackTrace,
    );

    if (!AppEnv.enableCrashlytics || kIsWeb || _crashlytics == null) return;

    try {
      // Set any additional context keys before recording
      if (context != null) {
        for (final entry in context.entries) {
          await _crashlytics.setCustomKey(
              entry.key, entry.value?.toString() ?? 'null');
        }
      }

      await _crashlytics.recordError(
        exception,
        stackTrace,
        reason: reason,
        fatal: fatal,
        information: reason != null ? [DiagnosticsNode.message(reason)] : [],
      );
    } catch (e) {
      AppLogger.warning('Failed to record Crashlytics error', tag: _tag);
    }
  }

  /// Record a fatal error that crashes the app.
  Future<void> recordFatalError(
    Object exception,
    StackTrace stackTrace, {
    String? reason,
  }) async {
    await recordError(exception, stackTrace, reason: reason, fatal: true);
  }

  // ─── Breadcrumb Logging ───────────────────────────────────────────

  /// Log a breadcrumb message for crash context (appears in Crashlytics logs).
  Future<void> log(String message) async {
    AppLogger.debug('Crashlytics log: $message', tag: _tag);
    if (!AppEnv.enableCrashlytics || kIsWeb || _crashlytics == null) return;
    try {
      await _crashlytics.log(message);
    } catch (e) {
      // Silently fail — breadcrumbs are best-effort
    }
  }

  // ─── Test Helpers ─────────────────────────────────────────────────

  /// Force a test crash (development only, for verifying Crashlytics setup).
  void testCrash() {
    assert(!AppEnv.isProduction,
        'testCrash() must not be called in production!');
    AppLogger.warning('Triggering test crash for Crashlytics verification.',
        tag: _tag);
    if (!kIsWeb && _crashlytics != null) _crashlytics.crash();
  }

  /// Send any unsent crash reports immediately.
  Future<bool> checkAndSendUnsentReports() async {
    if (!AppEnv.enableCrashlytics || kIsWeb || _crashlytics == null) return false;
    try {
      final hasUnsent = await _crashlytics.checkForUnsentReports();
      if (hasUnsent) {
        await _crashlytics.sendUnsentReports();
        AppLogger.info('Unsent crash reports sent.', tag: _tag);
      }
      return hasUnsent;
    } catch (e) {
      AppLogger.warning('Failed to send unsent reports', tag: _tag);
      return false;
    }
  }
}

/// Stub for DiagnosticsNode — Crashlytics uses this for informational messages.
class DiagnosticsNode {
  static Object message(String text) => text;
}
