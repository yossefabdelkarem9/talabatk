import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../core/logger/app_logger.dart';
import '../../core/constants/app_constants.dart';
import '../../core/env/app_env.dart';

/// Top-level handler for background FCM messages (must be a top-level function).
///
/// This runs in an isolate separate from the main app — keep it minimal.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Firebase must be initialized in background isolate
  AppLogger.info(
    'Background message received: ${message.messageId}',
    tag: 'FCM-Background',
  );
  // Background processing logic can be extended here (e.g., update badges)
}

/// Notification service managing Firebase Cloud Messaging (FCM).
///
/// Responsibilities:
/// - Request notification permissions (iOS/Android 13+)
/// - Register background message handler
/// - Retrieve and persist FCM token to Firestore
/// - Listen to foreground and notification-tap messages
/// - Expose [onMessageReceived] and [onNotificationTapped] streams
class NotificationService {
  NotificationService({
    FirebaseMessaging? messaging,
    FirebaseFirestore? firestore,
  }) : _messaging = messaging ?? FirebaseMessaging.instance,
       _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseMessaging _messaging;
  final FirebaseFirestore _firestore;

  static const String _tag = 'NotificationService';

  // ─── Initialization ───────────────────────────────────────────────

  /// Initialize FCM. Call once after Firebase is initialized.
  /// Must be called from the main isolate.
  Future<void> initialize() async {
    if (AppEnv.useFirebaseEmulators) {
      AppLogger.info(
        'FCM is unavailable in emulator mode; remote messaging is disabled.',
        tag: _tag,
      );
      return;
    }

    AppLogger.info('Initializing NotificationService...', tag: _tag);

    // Register the background handler (must be set before any other FCM call)
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Request permissions
    await _requestPermissions();

    // Configure iOS foreground presentation options
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Listen to foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // App opened via notification tap (from background)
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Check if app was launched via a terminated-state notification
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      AppLogger.info(
        'App launched from notification: ${initialMessage.messageId}',
        tag: _tag,
      );
      _handleNotificationTap(initialMessage);
    }

    AppLogger.info('NotificationService initialized.', tag: _tag);
  }

  // ─── Permissions ─────────────────────────────────────────────────

  /// Request notification permissions. Returns true if granted.
  Future<bool> _requestPermissions() async {
    if (kIsWeb) return false;

    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    final granted =
        settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;

    AppLogger.info(
      'Notification permission: ${settings.authorizationStatus.name}',
      tag: _tag,
    );
    return granted;
  }

  /// Request permissions explicitly (call from UI if needed).
  Future<bool> requestPermissions() => _requestPermissions();

  /// Check current notification authorization status.
  Future<NotificationSettings> getPermissionStatus() =>
      _messaging.getNotificationSettings();

  // ─── FCM Token ────────────────────────────────────────────────────

  /// Get the current FCM registration token.
  Future<String?> getFcmToken() async {
    if (AppEnv.useFirebaseEmulators) {
      AppLogger.info('FCM token is unavailable in emulator mode.', tag: _tag);
      return null;
    }

    try {
      // On iOS, APNS token must be available before FCM token
      if (!kIsWeb && Platform.isIOS) {
        final apnsToken = await _messaging.getAPNSToken();
        if (apnsToken == null) {
          AppLogger.warning('APNS token not available yet.', tag: _tag);
          return null;
        }
      }

      final token = await _messaging.getToken();
      AppLogger.info(
        'FCM Token retrieved: ${token?.substring(0, 20)}...',
        tag: _tag,
      );
      return token;
    } catch (e, stack) {
      AppLogger.error(
        'Failed to get FCM token',
        tag: _tag,
        error: e,
        stackTrace: stack,
      );
      return null;
    }
  }

  /// Save the FCM token to Firestore under the user's document.
  ///
  /// This enables the backend to send targeted push notifications to this device.
  Future<void> saveTokenToFirestore(String userId) async {
    try {
      final token = await getFcmToken();
      if (token == null) return;

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
            'fcmToken': token,
            'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
            'platform': _getPlatformName(),
          });

      AppLogger.info('FCM token saved for user: $userId', tag: _tag);

      // Listen for token refresh events
      _messaging.onTokenRefresh.listen((newToken) async {
        AppLogger.info('FCM token refreshed.', tag: _tag);
        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(userId)
            .update({
              'fcmToken': newToken,
              'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
            });
      });
    } catch (e, stack) {
      AppLogger.error(
        'Failed to save FCM token to Firestore',
        tag: _tag,
        error: e,
        stackTrace: stack,
      );
    }
  }

  /// Remove the FCM token from Firestore on sign-out.
  Future<void> removeTokenFromFirestore(String userId) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
            'fcmToken': FieldValue.delete(),
            'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
          });
      AppLogger.info('FCM token removed for user: $userId', tag: _tag);
    } catch (e, stack) {
      AppLogger.error(
        'Failed to remove FCM token',
        tag: _tag,
        error: e,
        stackTrace: stack,
      );
    }
  }

  /// Unsubscribe this device from FCM entirely (e.g., on account deletion).
  Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
      AppLogger.info('FCM token deleted.', tag: _tag);
    } catch (e, stack) {
      AppLogger.error(
        'Failed to delete FCM token',
        tag: _tag,
        error: e,
        stackTrace: stack,
      );
    }
  }

  // ─── Message Handlers ─────────────────────────────────────────────

  void _handleForegroundMessage(RemoteMessage message) {
    AppLogger.info(
      'Foreground message: ${message.notification?.title} — ${message.notification?.body}',
      tag: _tag,
    );
    // Dispatch to stream — UI listens to this
    _onMessageReceived(message);
  }

  void _handleNotificationTap(RemoteMessage message) {
    AppLogger.info('Notification tapped: ${message.data}', tag: _tag);
    _onNotificationTapped(message);
  }

  // ─── Public Streams ───────────────────────────────────────────────

  /// Broadcast stream emitting [RemoteMessage] for foreground messages.
  Stream<RemoteMessage> get onMessageStream =>
      FirebaseMessaging.onMessage.asBroadcastStream();

  /// Broadcast stream emitting [RemoteMessage] when user taps a notification.
  Stream<RemoteMessage> get onNotificationTapStream =>
      FirebaseMessaging.onMessageOpenedApp.asBroadcastStream();

  // ─── Private Notification Dispatch ───────────────────────────────

  // These can be replaced with a proper event bus in future phases
  void _onMessageReceived(RemoteMessage message) {
    // Implement in-app notification banner in Phase 2 using overlay
  }

  void _onNotificationTapped(RemoteMessage message) {
    // Navigate based on message.data['screen'] in Phase 2
    final screen = message.data['screen'];
    final id = message.data['id'];
    AppLogger.info('Notification routing: screen=$screen, id=$id', tag: _tag);
  }

  // ─── Topic Subscriptions ──────────────────────────────────────────

  /// Subscribe to an FCM topic (e.g., 'promotions', 'news').
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      AppLogger.info('Subscribed to topic: $topic', tag: _tag);
    } catch (e, stack) {
      AppLogger.error(
        'Failed to subscribe to topic: $topic',
        tag: _tag,
        error: e,
        stackTrace: stack,
      );
    }
  }

  /// Unsubscribe from an FCM topic.
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      AppLogger.info('Unsubscribed from topic: $topic', tag: _tag);
    } catch (e, stack) {
      AppLogger.error(
        'Failed to unsubscribe from topic: $topic',
        tag: _tag,
        error: e,
        stackTrace: stack,
      );
    }
  }

  // ─── Helpers ──────────────────────────────────────────────────────

  String _getPlatformName() {
    if (kIsWeb) return 'web';
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    return 'unknown';
  }

  /// Parse notification data payload with safe key access.
  static String? getDataField(RemoteMessage message, String key) =>
      message.data[key] as String?;

  /// Build a notification ID from the message for deduplication.
  static String? getNotificationId(RemoteMessage message) =>
      message.messageId ?? message.data['id'] as String?;
}
