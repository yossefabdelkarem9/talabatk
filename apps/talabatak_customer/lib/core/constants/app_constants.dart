/// Application-wide constants for Talabatak
library;

class AppConstants {
  AppConstants._();

  // App Identity
  static const String appName = 'طلباتك';
  static const String appNameEn = 'Talabatak';
  static const String appTaglineAr = 'اطلب الآن... نوصلك أسرع';
  static const String appTaglineEn = 'Order now... delivered faster';
  static const String appVersion = '1.0.0';
  static const int appBuildNumber = 1;

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String addressesCollection = 'addresses';
  static const String storesCollection = 'stores';
  static const String ordersCollection = 'orders';
  static const String productsCollection = 'products';
  static const String categoriesCollection = 'categories';
  static const String driversCollection = 'drivers';
  static const String notificationsCollection = 'notifications';

  // Firestore Sub-collections
  static const String userAddressesSubCollection = 'addresses';

  // SharedPreferences Keys
  static const String prefKeyOnboardingDone = 'onboarding_done';
  static const String prefKeyLocale = 'app_locale';
  static const String prefKeyThemeMode = 'theme_mode';
  static const String prefKeyFcmToken = 'fcm_token';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxAddressesPerUser = 10;

  // Timeouts
  static const Duration networkTimeout = Duration(seconds: 30);
  static const Duration otpResendCooldown = Duration(seconds: 60);
  static const Duration splashDuration = Duration(seconds: 3);
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationMedium = Duration(milliseconds: 350);
  static const Duration animationSlow = Duration(milliseconds: 500);

  // OTP
  static const int otpLength = 6;
  static const String defaultCountryCode = '+20';
  static const String defaultCountryIsoCode = 'EG';

  // Map
  static const double defaultMapZoom = 15.0;
  static const double defaultLat = 30.0444; // Cairo, Egypt
  static const double defaultLng = 31.2357;
  static const double maxDeliveryRadiusKm = 50.0;

  // Image
  static const double maxImageSizeMB = 5.0;
  static const int imageQuality = 85;
  static const String profilePicturesStoragePath = 'profile_pictures';

  // Validation
  static const int minNameLength = 2;
  static const int maxNameLength = 50;
  static const int minPasswordLength = 8;

  // User Roles
  static const String roleCustomer = 'customer';
  static const String roleDriver = 'driver';
  static const String roleStore = 'store';
  static const String roleAdmin = 'admin';
  /// Role token produced by [RoleResolver] for merchants (collection name).
  static const String roleMerchant = 'merchant';
}
