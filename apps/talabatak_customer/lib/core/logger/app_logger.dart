import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import '../env/app_env.dart';

/// Log levels for structured logging
enum LogLevel { debug, info, warning, error }

/// Production-grade structured logger using dart:developer.
/// - Debug/info only print in development
/// - Warnings always print
/// - Errors always print with stack traces
class AppLogger {
  AppLogger._();

  static const String _name = 'Talabatak';

  static void debug(String message, {String? tag, Object? extra}) {
    if (!AppEnv.enableVerboseLogging) return;
    _log(LogLevel.debug, message, tag: tag, extra: extra);
  }

  static void info(String message, {String? tag, Object? extra}) {
    if (!AppEnv.enableVerboseLogging) return;
    _log(LogLevel.info, message, tag: tag, extra: extra);
  }

  static void warning(String message, {String? tag, Object? extra}) {
    _log(LogLevel.warning, message, tag: tag, extra: extra);
  }

  static void error(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      LogLevel.error,
      message,
      tag: tag,
      extra: error,
      stackTrace: stackTrace,
    );
  }

  static void _log(
    LogLevel level,
    String message, {
    String? tag,
    Object? extra,
    StackTrace? stackTrace,
  }) {
    if (!kDebugMode && level == LogLevel.debug) return;

    final prefix = switch (level) {
      LogLevel.debug => '🔍 DEBUG',
      LogLevel.info => '✅ INFO',
      LogLevel.warning => '⚠️  WARN',
      LogLevel.error => '❌ ERROR',
    };

    final tagLabel = tag != null ? '[$tag]' : '';
    final fullMessage = '$prefix $tagLabel $message';

    dev.log(
      fullMessage,
      name: _name,
      error: extra,
      stackTrace: stackTrace,
      level: level == LogLevel.error ? 1000 : level == LogLevel.warning ? 900 : 800,
    );
  }
}
