import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:talabatak_customer/core/constants/route_constants.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/core/logger/app_logger.dart';
import 'package:talabatak_customer/domain/entities/address_entity.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';
import 'package:talabatak_customer/presentation/screens/address/addresses_screen.dart';
import 'package:talabatak_customer/presentation/screens/address/add_address_screen.dart';
import 'package:talabatak_customer/presentation/screens/address/edit_address_screen.dart';
import 'package:talabatak_customer/presentation/screens/address/map_picker_screen.dart';
import 'package:talabatak_customer/presentation/screens/auth/unified_auth_screen.dart';
import 'package:talabatak_customer/presentation/screens/auth/email_login_screen.dart';
import 'package:talabatak_customer/presentation/screens/auth/email_register_screen.dart';
import 'package:talabatak_customer/presentation/screens/auth/forgot_password_screen.dart';
import 'package:talabatak_customer/presentation/screens/auth/verify_email_screen.dart';
import 'package:talabatak_customer/presentation/screens/auth/otp_screen.dart';
import 'package:talabatak_customer/presentation/screens/auth/phone_input_screen.dart';
import 'package:talabatak_customer/presentation/screens/auth/profile_completion_screen.dart';
import 'package:talabatak_customer/presentation/screens/profile/profile_screen.dart';
import 'package:talabatak_customer/presentation/screens/home/home_screen.dart';
import 'package:talabatak_customer/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:talabatak_customer/presentation/screens/splash/splash_screen.dart';
import 'package:talabatak_customer/presentation/screens/restaurant/restaurant_details_screen.dart';
import 'package:talabatak_customer/presentation/screens/search/search_screen.dart';
import 'package:talabatak_customer/presentation/screens/category/category_screen.dart';
import 'package:talabatak_customer/presentation/screens/cart/cart_screen.dart';
import 'package:talabatak_customer/presentation/screens/checkout/checkout_screen.dart';
import 'package:talabatak_customer/presentation/screens/checkout/order_success_screen.dart';
import 'package:talabatak_customer/presentation/screens/order/orders_screen.dart';
import 'package:talabatak_customer/presentation/screens/order/order_details_screen.dart';
import 'package:talabatak_customer/presentation/screens/settings/shared_settings_screen.dart';
import 'package:talabatak_customer/presentation/screens/role/role_hub_screen.dart';
import 'package:talabatak_customer/domain/entities/order_entity.dart';
import 'auth_router_bridge.dart';
import 'route_guard.dart';

/// Central GoRouter instance for Talabatak.
///
/// ─── Refresh Architecture ─────────────────────────────────────────────
/// Uses [AuthRouterBridge] as [refreshListenable].
///
/// Flow:
///   Firebase Auth  →  AuthProvider._emit()
///   → authStateStream (broadcast stream on microtask queue)
///   → AuthRouterBridge._onAuthStateChanged()
///   → notifyListeners()  (between frames — guaranteed delivery)
///   → GoRouter re-evaluates redirect()
///   → [RouteGuard.redirect] reads authProvider.state synchronously
///   → Navigation executes
///
/// ─── Role Extensibility ───────────────────────────────────────────────
/// The guard's [_handleAuthenticated] branch is the extension point
/// for future Driver / Store / Admin role routing.
class AppRouter {
  AppRouter({required AuthProvider authProvider})
      : _authProvider = authProvider,
        _bridge = AuthRouterBridge(authProvider);

  final AuthProvider _authProvider;
  final AuthRouterBridge _bridge;

  late final GoRouter router = GoRouter(
    initialLocation: RouteConstants.splash,
    debugLogDiagnostics: false,

    // AuthRouterBridge delivers events on microtask queue — never mid-frame.
    refreshListenable: _bridge,

    redirect: (context, state) {
      final destination = RouteGuard.redirect(
        state: state,
        authProvider: _authProvider,
      );
      if (destination != null) {
        AppLogger.info(
          'Router: ${state.matchedLocation} → $destination '
          '[${_authProvider.state.runtimeType}]',
          tag: 'AppRouter',
        );
      }
      return destination;
    },

    routes: [
      GoRoute(
        path: RouteConstants.splash,
        name: RouteConstants.nameSplash,
        pageBuilder: (context, state) => _fade(state, const SplashScreen()),
      ),
      GoRoute(
        path: RouteConstants.onboarding,
        name: RouteConstants.nameOnboarding,
        pageBuilder: (context, state) =>
            _slide(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: RouteConstants.login,
        name: RouteConstants.nameLogin,
        // Unified App: one email screen for every role (selector lives
        // in RouteGuard, not in the UI).
        pageBuilder: (context, state) =>
            _slide(state, const UnifiedAuthScreen()),
      ),
      GoRoute(
        path: RouteConstants.phoneInput,
        name: RouteConstants.namePhoneInput,
        pageBuilder: (context, state) =>
            _slide(state, const PhoneInputScreen()),
      ),
      GoRoute(
        path: RouteConstants.otp,
        name: RouteConstants.nameOtp,
        pageBuilder: (context, state) => _slide(state, const OtpScreen()),
      ),
      GoRoute(
        path: RouteConstants.emailLogin,
        name: RouteConstants.nameEmailLogin,
        pageBuilder: (context, state) => _slide(state, const EmailLoginScreen()),
      ),
      GoRoute(
        path: RouteConstants.emailRegister,
        name: RouteConstants.nameEmailRegister,
        pageBuilder: (context, state) => _slide(state, const EmailRegisterScreen()),
      ),
      GoRoute(
        path: RouteConstants.forgotPassword,
        name: RouteConstants.nameForgotPassword,
        pageBuilder: (context, state) => _slide(state, const ForgotPasswordScreen()),
      ),
      GoRoute(
        path: RouteConstants.verifyEmail,
        name: RouteConstants.nameVerifyEmail,
        pageBuilder: (context, state) => _slide(state, const VerifyEmailScreen()),
      ),

      GoRoute(
        path: RouteConstants.profileCompletion,
        name: RouteConstants.nameProfileCompletion,
        pageBuilder: (context, state) =>
            _slide(state, const ProfileCompletionScreen()),
      ),
      GoRoute(
        path: RouteConstants.profile,
        name: RouteConstants.nameProfile,
        pageBuilder: (context, state) =>
            _slide(state, const ProfileScreen()),
      ),
      GoRoute(
        path: RouteConstants.home,
        name: RouteConstants.nameHome,
        pageBuilder: (context, state) => _fade(state, const HomeScreen()),
      ),

      // ─── Address Module ───────────────────────────────────────────────
      GoRoute(
        path: RouteConstants.addresses,
        name: RouteConstants.nameAddresses,
        pageBuilder: (context, state) =>
            _slide(state, const AddressesScreen()),
      ),
      GoRoute(
        path: RouteConstants.addAddress,
        name: RouteConstants.nameAddAddress,
        pageBuilder: (context, state) =>
            _slide(state, const AddAddressScreen()),
      ),
      GoRoute(
        path: RouteConstants.editAddress,
        name: RouteConstants.nameEditAddress,
        pageBuilder: (context, state) {
          final address = state.extra as AddressEntity;
          return _slide(state, EditAddressScreen(address: address));
        },
      ),
      GoRoute(
        path: RouteConstants.mapPicker,
        name: RouteConstants.nameMapPicker,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? const {};
          final lat = extra['latitude'] as double?;
          final lng = extra['longitude'] as double?;
          return _slide(
            state,
            MapPickerScreen(
              initialLatitude: lat,
              initialLongitude: lng,
            ),
          );
        },
      ),
      // ─── Module 8 — Restaurants & Search ─────────────────────────────
      GoRoute(
        path: RouteConstants.restaurants,
        name: RouteConstants.nameRestaurants,
        pageBuilder: (context, state) =>
            _slide(state, const HomeScreen()),
      ),
      GoRoute(
        path: RouteConstants.restaurantDetail,
        name: RouteConstants.nameRestaurantDetail,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return _slide(state, RestaurantDetailsScreen(restaurantId: id));
        },
      ),
      GoRoute(
        path: RouteConstants.search,
        name: RouteConstants.nameSearch,
        pageBuilder: (context, state) =>
            _slide(state, const SearchScreen()),
      ),
      GoRoute(
        path: RouteConstants.categoryRestaurants,
        name: RouteConstants.nameCategoryRestaurants,
        pageBuilder: (context, state) {
          final categoryId = state.pathParameters['categoryId'] ?? '';
          return _slide(
            state,
            CategoryScreen(categoryId: categoryId),
          );
        },
      ),
      // ─── Module 9 — Cart ───────────────────────────────────────────────
      GoRoute(
        path: RouteConstants.cart,
        name: RouteConstants.nameCart,
        pageBuilder: (context, state) =>
            _slide(state, const CartScreen()),
      ),
      // ─── Module 10 — Checkout & Orders ──────────────────────────────
      GoRoute(
        path: RouteConstants.checkout,
        name: RouteConstants.nameCheckout,
        pageBuilder: (context, state) =>
            _slide(state, const CheckoutScreen()),
      ),
      GoRoute(
        path: RouteConstants.orderSuccess,
        name: RouteConstants.nameOrderSuccess,
        pageBuilder: (context, state) {
          final order = state.extra as OrderEntity;
          return _fade(state, OrderSuccessScreen(order: order));
        },
      ),
      GoRoute(
        path: RouteConstants.orders,
        name: RouteConstants.nameOrders,
        pageBuilder: (context, state) =>
            _fade(state, const OrdersScreen()),
      ),
      GoRoute(
        path: RouteConstants.orderDetails,
        name: RouteConstants.nameOrderDetails,
        pageBuilder: (context, state) {
          final orderId = state.pathParameters['id']!;
          final initialOrder = state.extra as OrderEntity?;
          return _slide(
            state,
            OrderDetailsScreen(orderId: orderId, initialOrder: initialOrder),
          );
        },
      ),

      // ─── Unified App — Shared Settings ───────────────────────────────
      GoRoute(
        path: RouteConstants.settings,
        name: RouteConstants.nameSettings,
        pageBuilder: (context, state) =>
            _slide(state, const SharedSettingsScreen()),
      ),

      // ─── Unified App — Role Hubs (U2 fills the slots) ───────────────
      GoRoute(
        path: RouteConstants.driverHub,
        name: RouteConstants.nameDriverHub,
        pageBuilder: (context, state) => _fade(
          state,
          const RoleHubScreen(
            roleTitle: 'قسم السائق',
            roleSubtitle: 'استلم الطلبات ونفّذها — كل بياناتك هنا',
            icon: Icons.delivery_dining,
            child: _HubPlaceholder(
              icon: Icons.delivery_dining,
              message: 'قسم السائق — العمولات الحية قيد التفعيل (U2)',
            ),
          ),
        ),
      ),
      GoRoute(
        path: RouteConstants.merchantHub,
        name: RouteConstants.nameMerchantHub,
        pageBuilder: (context, state) => _fade(
          state,
          const RoleHubScreen(
            roleTitle: 'قسم التاجر',
            roleSubtitle: 'استقبل الطلبات وجهّزها وسلّمها للسائق',
            icon: Icons.storefront,
            child: _HubPlaceholder(
              icon: Icons.storefront,
              message: 'لوحة التاجر — الطلبات الواردة قيد التفعيل (U2)',
            ),
          ),
        ),
      ),
      GoRoute(
        path: RouteConstants.adminHub,
        name: RouteConstants.nameAdminHub,
        pageBuilder: (context, state) => _fade(
          state,
          const RoleHubScreen(
            roleTitle: 'قسم الإدارة',
            roleSubtitle: 'تحكم كامل في المنصة',
            icon: Icons.admin_panel_settings,
            child: _HubPlaceholder(
              icon: Icons.admin_panel_settings,
              message: 'لوحة الإدارة — التبويبات قيد الدمج (U2)',
            ),
          ),
        ),
      ),
    ],

    errorPageBuilder: (context, state) => MaterialPage(
      key: state.pageKey,
      child: _ErrorScreen(error: state.error),
    ),
  );

  // ─── Transitions ──────────────────────────────────────────────────

  static CustomTransitionPage<void> _fade(GoRouterState s, Widget child) =>
      CustomTransitionPage<void>(
        key: s.pageKey,
        child: child,
        transitionDuration: const Duration(milliseconds: 400),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        // ignore: unnecessary_underscores
        transitionsBuilder: (_, animation, __, child) => FadeTransition(
          opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
          child: child,
        ),
      );

  static CustomTransitionPage<void> _slide(GoRouterState s, Widget child) =>
      CustomTransitionPage<void>(
        key: s.pageKey,
        child: child,
        transitionDuration: const Duration(milliseconds: 350),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        transitionsBuilder: (context, animation, _, child) {
          final isRtl = Directionality.of(context) == TextDirection.rtl;
          final begin = isRtl ? const Offset(-1, 0) : const Offset(1, 0);
          return SlideTransition(
            position: Tween<Offset>(begin: begin, end: Offset.zero)
                .chain(CurveTween(curve: Curves.easeOutCubic))
                .animate(animation),
            child: FadeTransition(
              opacity:
                  CurveTween(curve: Curves.easeIn).animate(animation),
              child: child,
            ),
          );
        },
      );

  void dispose() {
    _bridge.dispose();
    AppLogger.info('AppRouter disposed.', tag: 'AppRouter');
  }
}

// ─── Error Screen ─────────────────────────────────────────────────────

/// Temporary hub body until U2 ports the modules.
class _HubPlaceholder extends StatelessWidget {
  const _HubPlaceholder({required this.icon, required this.message});
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final card = Card(
      child: SizedBox(
        height: 160,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 40, color: AppColors.textTertiary),
              const SizedBox(height: 12),
              Text(
                message,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
    return card;
  }
}


class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen({required this.error});
  final Exception? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050B14),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded,
                color: Color(0xFFFF5252), size: 48),
            const SizedBox(height: 16),
            const Text(
              'حدث خطأ في التنقل',
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              error?.toString() ?? 'صفحة غير موجودة',
              style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  color: Color(0xFFA7B1C2)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
