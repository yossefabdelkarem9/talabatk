import 'package:go_router/go_router.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';
import 'package:talabatak_customer/presentation/providers/auth_state.dart';
import 'package:talabatak_customer/core/constants/app_constants.dart';
import 'package:talabatak_customer/core/constants/route_constants.dart';
import 'package:talabatak_customer/core/logger/app_logger.dart';

/// Centralized route guard implementing all redirect logic.
///
/// ─── Decision Matrix ──────────────────────────────────────────────────
/// ┌──────────────────────┬──────────────────────────────────────────────┐
/// │ Auth State           │ Redirect                                      │
/// ├──────────────────────┼──────────────────────────────────────────────┤
/// │ Initial / Loading    │ → /splash (always, until auth resolves)       │
/// │ Unauthenticated      │ → /onboarding (any route except auth routes)  │
/// │ OtpSent              │ → /auth/otp (until OTP confirmed)             │
/// │ Authenticated        │ role-resolved → role hub for admin/merchant/  │
/// │                      │ driver, /home for customer                    │
/// │ Error                │ → /auth/login                                 │
/// └──────────────────────┴──────────────────────────────────────────────┘
///
/// ─── Role-Aware Routing (Unified App) ─────────────────────────────────
/// After the profile is complete, the destination "home" depends on the
/// resolved [AuthProvider.userRole]: admin → /admin, merchant → /merchant,
/// driver → /driver, customer → /home. Until role resolution finishes, the
/// user stays on splash. Role hubs and their nested routes are role-protected.
///
/// ─── Critical Design Note ─────────────────────────────────────────────
/// Splash path ('/') is intentionally NOT listed in the public or auth
/// route sets for [AuthUnauthenticated]. This ensures that once auth
/// resolves to unauthenticated the guard immediately redirects the user
/// forward out of the splash screen to onboarding.
///
/// Splash is only a valid landing during [AuthInitial] and [AuthLoading]
/// (while auth state is being resolved). The moment state is known,
/// the guard must push the user to the correct destination.
class RouteGuard {
  const RouteGuard._();

  static const String _tag = 'RouteGuard';

  static String? redirect({
    required GoRouterState state,
    required AuthProvider authProvider,
  }) {
    final location = state.matchedLocation;
    final authState = authProvider.state;

    AppLogger.debug('Guard: ${authState.runtimeType} @ $location', tag: _tag);

    return switch (authState) {
      // ── Loading / Initial ────────────────────────────────────────────
      // Auth is still resolving — keep user at splash until it settles.
      AuthInitial() || AuthLoading() =>
        location == RouteConstants.splash ? null : RouteConstants.splash,

      // ── Unauthenticated ──────────────────────────────────────────────
      // Auth resolved — no longer allow splash; push to auth flow.
      // Note: splash is intentionally excluded from allowed routes.
      AuthUnauthenticated() => _handleUnauthenticated(location),

      // ── OTP Sent (mid-flow) ──────────────────────────────────────────
      AuthOtpSent() => _handleOtpSent(location),

      // ── Authenticated ────────────────────────────────────────────────
      AuthAuthenticated(user: final user) => _handleAuthenticated(
        location,
        user.isProfileComplete,
        user.needsEmailVerification,
        authProvider.userRole,
      ),

      // ── Error ────────────────────────────────────────────────────────
      AuthError() => _isAuthRoute(location) ? null : RouteConstants.login,
    };
  }

  // ─── Private Handlers ─────────────────────────────────────────────

  static String? _handleUnauthenticated(String location) {
    // Allow only auth-specific pages (login, phone, OTP).
    // Splash and onboarding are transitional destinations;
    // onboarding itself is allowed as the landing destination.
    if (location == RouteConstants.onboarding) return null;
    if (_isAuthRoute(location)) return null;
    // Everything else — including splash '/' — redirects to onboarding.
    return RouteConstants.onboarding;
  }

  static String? _handleOtpSent(String location) {
    if (location == RouteConstants.otp) return null;
    if (location == RouteConstants.phoneInput) return null;
    return RouteConstants.otp;
  }

  static String? _handleAuthenticated(
    String location,
    bool isProfileComplete,
    bool needsEmailVerification,
    String? role,
  ) {
    if (needsEmailVerification) {
      if (location == RouteConstants.verifyEmail) return null;
      return RouteConstants.verifyEmail;
    }

    if (!isProfileComplete) {
      if (location == RouteConstants.profileCompletion) return null;
      return RouteConstants.profileCompletion;
    }
    // Profile complete and verified — wait for role resolution before routing.
    if (role == null) {
      return location == RouteConstants.splash ? null : RouteConstants.splash;
    }

    // Profile complete and verified — route by role.
    final String hub = _homeForRole(role);
    // ── Cross-hub protection includes nested role routes. ───────────
    final requestedHub = _roleHubForLocation(location);
    if (requestedHub != null && requestedHub != hub) return hub;
    if (role != AppConstants.roleCustomer &&
        requestedHub == null &&
        !_isSharedRoute(location) &&
        !_isPreHomeRoute(location)) {
      return hub;
    }
    // Evict all pre-home routes to the role's hub.
    if (_isPreHomeRoute(location)) return hub;
    return null;
  }

  // ─── Role Helpers ─────────────────────────────────────────────────

  /// The "home" destination for a resolved role.
  static String _homeForRole(String role) {
    switch (role) {
      case AppConstants.roleAdmin:
        return RouteConstants.adminHub;
      case AppConstants.roleMerchant:
      case AppConstants.roleStore:
        return RouteConstants.merchantHub;
      case AppConstants.roleDriver:
        return RouteConstants.driverHub;
      default:
        // Explicit customer and unrecognized legacy roles use customer home.
        return RouteConstants.home;
    }
  }

  /// Whether [location] is one of the non-customer role hubs.
  static String? _roleHubForLocation(String location) {
    for (final hub in const {
      RouteConstants.driverHub,
      RouteConstants.merchantHub,
      RouteConstants.adminHub,
    }) {
      if (location == hub || location.startsWith('$hub/')) return hub;
    }
    return null;
  }

  static bool _isSharedRoute(String location) => const {
    RouteConstants.profile,
    RouteConstants.settings,
  }.contains(location);

  // ─── Route Sets ───────────────────────────────────────────────────

  /// Auth-flow routes that unauthenticated users may visit.
  static bool _isAuthRoute(String location) => const {
    RouteConstants.login,
    RouteConstants.phoneInput,
    RouteConstants.otp,
    RouteConstants.emailLogin,
    RouteConstants.emailRegister,
    RouteConstants.forgotPassword,
    RouteConstants.verifyEmail,
  }.contains(location);

  /// Routes that authenticated users with complete profiles must leave.
  static bool _isPreHomeRoute(String location) => const {
    RouteConstants.splash,
    RouteConstants.onboarding,
    RouteConstants.login,
    RouteConstants.phoneInput,
    RouteConstants.otp,
    RouteConstants.emailLogin,
    RouteConstants.emailRegister,
    RouteConstants.forgotPassword,
    RouteConstants.verifyEmail,
    RouteConstants.profileCompletion,
  }.contains(location);
}
