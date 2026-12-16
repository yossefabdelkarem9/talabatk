import 'package:firebase_analytics/firebase_analytics.dart';
import '../../core/logger/app_logger.dart';
import '../../core/env/app_env.dart';

/// Analytics event name constants.
/// All event names follow Firebase snake_case convention.
class AnalyticsEvents {
  AnalyticsEvents._();

  // Auth
  static const String login = 'login';
  static const String signUp = 'sign_up';
  static const String loginGoogle = 'login_google';
  static const String loginPhone = 'login_phone';
  static const String logout = 'logout';
  static const String profileCompleted = 'profile_completed';

  // Onboarding
  static const String onboardingStarted = 'onboarding_started';
  static const String onboardingCompleted = 'onboarding_completed';
  static const String onboardingSkipped = 'onboarding_skipped';

  // Address
  static const String addressAdded = 'address_added';
  static const String addressEdited = 'address_edited';
  static const String addressDeleted = 'address_deleted';
  static const String addressSetDefault = 'address_set_default';
  static const String mapPickerOpened = 'map_picker_opened';
  static const String locationConfirmed = 'location_confirmed';

  // Navigation
  static const String screenView = 'screen_view';

  // Errors
  static const String authError = 'auth_error';
  static const String firestoreError = 'firestore_error';
  static const String locationError = 'location_error';

  // E-commerce
  static const String search = 'search';
  static const String viewRestaurant = 'view_restaurant';
  static const String addToCart = 'add_to_cart';
  static const String beginCheckout = 'begin_checkout';
  static const String orderCreated = 'order_created';
}

/// Wrapper around [FirebaseAnalytics] with environment-aware logging.
///
/// In development, calls are logged but not sent to Firebase Analytics.
/// In production, all events are sent.
class AnalyticsService {
  AnalyticsService({FirebaseAnalytics? analytics})
      : _analytics = analytics ?? FirebaseAnalytics.instance;

  final FirebaseAnalytics _analytics;
  static const String _tag = 'AnalyticsService';

  // ─── User Identity ────────────────────────────────────────────────

  /// Set the current user ID for analytics attribution.
  Future<void> setUserId(String? userId) async {
    if (!AppEnv.enableAnalytics) {
      AppLogger.debug('Analytics [setUserId]: $userId', tag: _tag);
      return;
    }
    try {
      await _analytics.setUserId(id: userId);
    } catch (e) {
      AppLogger.warning('Analytics setUserId failed', tag: _tag);
    }
  }

  /// Set a user property for audience segmentation.
  Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {
    if (!AppEnv.enableAnalytics) {
      AppLogger.debug('Analytics [setUserProperty]: $name=$value', tag: _tag);
      return;
    }
    try {
      await _analytics.setUserProperty(name: name, value: value);
    } catch (e) {
      AppLogger.warning('Analytics setUserProperty failed: $name', tag: _tag);
    }
  }

  // ─── Screen Tracking ─────────────────────────────────────────────

  /// Log a screen view event.
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    AppLogger.debug('Screen view: $screenName', tag: _tag);
    if (!AppEnv.enableAnalytics) return;
    try {
      await _analytics.logScreenView(
        screenName: screenName,
        screenClass: screenClass ?? screenName,
      );
    } catch (e) {
      AppLogger.warning('Analytics logScreenView failed: $screenName', tag: _tag);
    }
  }

  // ─── Auth Events ──────────────────────────────────────────────────

  Future<void> logLogin({required String method}) async {
    await _logEvent(AnalyticsEvents.login, parameters: {'method': method});
  }

  Future<void> logSignUp({required String method}) async {
    await _logEvent(AnalyticsEvents.signUp, parameters: {'method': method});
  }

  Future<void> logLogout() async {
    await _logEvent(AnalyticsEvents.logout);
  }

  Future<void> logProfileCompleted() async {
    await _logEvent(AnalyticsEvents.profileCompleted);
  }

  // ─── Onboarding Events ────────────────────────────────────────────

  Future<void> logOnboardingStarted() async {
    await _logEvent(AnalyticsEvents.onboardingStarted);
  }

  Future<void> logOnboardingCompleted() async {
    await _logEvent(AnalyticsEvents.onboardingCompleted);
  }

  Future<void> logOnboardingSkipped({required int atPage}) async {
    await _logEvent(AnalyticsEvents.onboardingSkipped,
        parameters: {'at_page': atPage});
  }

  // ─── Address Events ───────────────────────────────────────────────

  Future<void> logAddressAdded({required String label}) async {
    await _logEvent(AnalyticsEvents.addressAdded, parameters: {'label': label});
  }

  Future<void> logAddressEdited() async {
    await _logEvent(AnalyticsEvents.addressEdited);
  }

  Future<void> logAddressDeleted() async {
    await _logEvent(AnalyticsEvents.addressDeleted);
  }

  Future<void> logAddressSetDefault() async {
    await _logEvent(AnalyticsEvents.addressSetDefault);
  }

  Future<void> logMapPickerOpened() async {
    await _logEvent(AnalyticsEvents.mapPickerOpened);
  }

  // ─── E-commerce Events ───────────────────────────────────────────────

  Future<void> logSearch({required String searchTerm}) async {
    await _logEvent(AnalyticsEvents.search, parameters: {'search_term': searchTerm});
  }

  Future<void> logRestaurantView({required String restaurantId, required String restaurantName}) async {
    await _logEvent(AnalyticsEvents.viewRestaurant, parameters: {
      'restaurant_id': restaurantId,
      'restaurant_name': restaurantName,
    });
  }

  Future<void> logAddToCart({
    required String itemId,
    required String itemName,
    required double price,
    required int quantity,
  }) async {
    if (!AppEnv.enableAnalytics) return;
    try {
      await _analytics.logAddToCart(
        items: [
          AnalyticsEventItem(
            itemId: itemId,
            itemName: itemName,
            price: price,
            quantity: quantity,
          ),
        ],
      );
    } catch (e) {
      AppLogger.warning('Analytics logAddToCart failed', tag: _tag);
    }
  }

  Future<void> logCheckoutStarted({required double value}) async {
    if (!AppEnv.enableAnalytics) return;
    try {
      await _analytics.logBeginCheckout(value: value, currency: 'EGP');
    } catch (e) {
      AppLogger.warning('Analytics logCheckoutStarted failed', tag: _tag);
    }
  }

  Future<void> logOrderCreated({required String orderId, required double value}) async {
    await _logEvent(AnalyticsEvents.orderCreated, parameters: {
      'order_id': orderId,
      'value': value,
      'currency': 'EGP',
    });
  }

  // ─── Error Events ─────────────────────────────────────────────────

  Future<void> logAuthError({required String code}) async {
    await _logEvent(AnalyticsEvents.authError, parameters: {'error_code': code});
  }

  // ─── Generic Event Logger ─────────────────────────────────────────

  /// Log any custom event with optional parameters.
  Future<void> logEvent(
    String name, {
    Map<String, Object>? parameters,
  }) async {
    await _logEvent(name, parameters: parameters);
  }

  Future<void> _logEvent(
    String name, {
    Map<String, Object>? parameters,
  }) async {
    AppLogger.debug('Analytics event: $name ${parameters ?? ''}', tag: _tag);
    if (!AppEnv.enableAnalytics) return;
    try {
      await _analytics.logEvent(name: name, parameters: parameters);
    } catch (e) {
      AppLogger.warning('Analytics logEvent failed: $name', tag: _tag);
    }
  }

  /// The [FirebaseAnalyticsObserver] for GoRouter screen tracking.
  FirebaseAnalyticsObserver get observer =>
      FirebaseAnalyticsObserver(analytics: _analytics);
}
