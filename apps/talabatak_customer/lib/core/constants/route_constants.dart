/// Named route paths for GoRouter navigation
library;

class RouteConstants {
  RouteConstants._();

  // ─── Root ─────────────────────────────────────────────────────────
  static const String splash = '/';

  // ─── Onboarding ───────────────────────────────────────────────────
  static const String onboarding = '/onboarding';

  // ─── Auth ─────────────────────────────────────────────────────────
  static const String login = '/auth/login';
  static const String phoneInput = '/auth/phone';
  static const String otp = '/auth/otp';
  static const String emailLogin = '/auth/email-login';
  static const String emailRegister = '/auth/email-register';
  static const String forgotPassword = '/auth/forgot-password';
  static const String verifyEmail = '/auth/verify-email';
  static const String profileCompletion = '/auth/profile-completion';

  // ─── Main App ─────────────────────────────────────────────────────
  static const String home = '/home';
  static const String orders = '/orders';
  static const String addresses = '/addresses';
  static const String profile = '/profile';

  // ─── Address Sub-routes ───────────────────────────────────────────
  static const String addAddress = '/addresses/add';
  static const String editAddress = '/addresses/edit';
  static const String mapPicker = '/addresses/map-picker';

  // ─── Cart Module ──────────────────────────────────────────────────
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderSuccess = '/order-success';
  static const String orderDetails = '/orders/:id';

  // ─── Unified App — Role Hubs ──────────────────────────────────────
  static const String driverHub = '/driver';
  static const String merchantHub = '/merchant';
  static const String adminHub = '/admin';
  static const String settings = '/settings';

  // ─── Module 8 — Restaurants & Search ─────────────────────────────
  static const String restaurants = '/restaurants';
  static const String restaurantDetail = '/restaurants/:id';
  static const String search = '/search';
  static const String categoryRestaurants = '/categories/:categoryId';

  // ─── Route Names (GoRouter named navigation) ──────────────────────
  static const String nameSplash = 'splash';
  static const String nameOnboarding = 'onboarding';
  static const String nameLogin = 'login';
  static const String namePhoneInput = 'phone-input';
  static const String nameOtp = 'otp';
  static const String nameEmailLogin = 'email-login';
  static const String nameEmailRegister = 'email-register';
  static const String nameForgotPassword = 'forgot-password';
  static const String nameVerifyEmail = 'verify-email';
  static const String nameProfileCompletion = 'profile-completion';
  static const String nameHome = 'home';
  static const String nameOrders = 'orders';
  static const String nameAddresses = 'addresses';
  static const String nameProfile = 'profile';
  static const String nameAddAddress = 'add-address';
  static const String nameEditAddress = 'edit-address';
  static const String nameMapPicker = 'map-picker';
  static const String nameRestaurants = 'restaurants';
  static const String nameRestaurantDetail = 'restaurant-detail';
  static const String nameSearch = 'search';
  static const String nameCategoryRestaurants = 'category-restaurants';
  static const String nameCart = 'cart';
  static const String nameCheckout = 'checkout';
  static const String nameOrderSuccess = 'order-success';
  static const String nameOrderDetails = 'order-details';

  // ─── Unified App — Role Hubs ──────────────────────────────────────
  static const String nameDriverHub = 'driver-hub';
  static const String nameMerchantHub = 'merchant-hub';
  static const String nameAdminHub = 'admin-hub';
  static const String nameSettings = 'settings';
}
