import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:go_router/go_router.dart';
import 'package:talabatak_customer/core/router/route_guard.dart';
import 'package:talabatak_customer/core/constants/route_constants.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';
import 'package:talabatak_customer/presentation/providers/auth_state.dart';
import 'package:talabatak_customer/domain/entities/user_entity.dart';
import 'package:talabatak_customer/core/errors/failures.dart';

@GenerateMocks([AuthProvider, GoRouterState])
import 'route_guard_test.mocks.dart';

void main() {
  late MockAuthProvider mockAuthProvider;
  late MockGoRouterState mockState;

  setUp(() {
    mockAuthProvider = MockAuthProvider();
    mockState = MockGoRouterState();
    provideDummy<AuthState>(const AuthUnauthenticated());
    // Most route tests use a resolved customer role.
    when(mockAuthProvider.userRole).thenReturn('customer');
  });

  void atPath(String path) => when(mockState.matchedLocation).thenReturn(path);

  void withAuthState(AuthState state) =>
      when(mockAuthProvider.state).thenReturn(state);

  String? guard() =>
      RouteGuard.redirect(state: mockState, authProvider: mockAuthProvider);

  // ── Test users ─────────────────────────────────────────────────────
  final completeUser = UserEntity(
    uid: 'uid_123',
    name: 'محمد أحمد',
    phone: '+201001234567',
    email: null,
    photoUrl: null,
    role: 'customer',
    isActive: true,
    isBlocked: false,
    isEmailVerified: true,
    createdAt: DateTime(2025),
    lastLogin: DateTime(2025),
  );

  final incompleteUser = UserEntity(
    uid: 'uid_456',
    name: null,
    phone: '+201001234567',
    email: null,
    photoUrl: null,
    role: 'customer',
    isActive: true,
    isBlocked: false,
    isEmailVerified: true,
    createdAt: DateTime(2025),
    lastLogin: DateTime(2025),
  );

  // ═══════════════════════════════════════════════════════════════════
  // AuthInitial
  // ═══════════════════════════════════════════════════════════════════

  group('AuthInitial', () {
    test('stays on splash', () {
      withAuthState(const AuthInitial());
      atPath(RouteConstants.splash);
      expect(guard(), isNull);
    });

    test('redirects any other route → splash', () {
      withAuthState(const AuthInitial());
      for (final path in [
        RouteConstants.home,
        RouteConstants.login,
        RouteConstants.onboarding,
      ]) {
        atPath(path);
        expect(guard(), RouteConstants.splash, reason: 'path: $path');
      }
    });
  });

  // ═══════════════════════════════════════════════════════════════════
  // AuthLoading
  // ═══════════════════════════════════════════════════════════════════

  group('AuthLoading', () {
    test('stays on splash', () {
      withAuthState(const AuthLoading());
      atPath(RouteConstants.splash);
      expect(guard(), isNull);
    });

    test('redirects any other route → splash', () {
      withAuthState(const AuthLoading());
      for (final path in [
        RouteConstants.login,
        RouteConstants.home,
        RouteConstants.onboarding,
      ]) {
        atPath(path);
        expect(guard(), RouteConstants.splash, reason: 'path: $path');
      }
    });
  });

  // ═══════════════════════════════════════════════════════════════════
  // AuthUnauthenticated
  // ═══════════════════════════════════════════════════════════════════

  group('AuthUnauthenticated', () {
    // ──── THE BUG THAT CAUSED THE FREEZE ────────────────────────────
    // Splash must redirect to onboarding once auth resolves.
    // Previously, splash was listed as a "public route" causing null return.
    test('CRITICAL: redirects splash "/" → onboarding (root cause fix)', () {
      withAuthState(const AuthUnauthenticated());
      atPath(RouteConstants.splash); // '/'
      expect(guard(), RouteConstants.onboarding);
    });
    // ────────────────────────────────────────────────────────────────

    test('allows onboarding', () {
      withAuthState(const AuthUnauthenticated());
      atPath(RouteConstants.onboarding);
      expect(guard(), isNull);
    });

    test('allows login', () {
      withAuthState(const AuthUnauthenticated());
      atPath(RouteConstants.login);
      expect(guard(), isNull);
    });

    test('allows phoneInput', () {
      withAuthState(const AuthUnauthenticated());
      atPath(RouteConstants.phoneInput);
      expect(guard(), isNull);
    });

    test('allows otp', () {
      withAuthState(const AuthUnauthenticated());
      atPath(RouteConstants.otp);
      expect(guard(), isNull);
    });

    test('redirects /home → onboarding', () {
      withAuthState(const AuthUnauthenticated());
      atPath(RouteConstants.home);
      expect(guard(), RouteConstants.onboarding);
    });

    test('redirects /profile-completion → onboarding', () {
      withAuthState(const AuthUnauthenticated());
      atPath(RouteConstants.profileCompletion);
      expect(guard(), RouteConstants.onboarding);
    });
  });

  // ═══════════════════════════════════════════════════════════════════
  // AuthOtpSent
  // ═══════════════════════════════════════════════════════════════════

  group('AuthOtpSent', () {
    const otpState = AuthOtpSent(
      verificationId: 'test-vid',
      phoneNumber: '+201001234567',
    );

    test('allows otp screen', () {
      withAuthState(otpState);
      atPath(RouteConstants.otp);
      expect(guard(), isNull);
    });

    test('allows phoneInput (while sending OTP)', () {
      withAuthState(otpState);
      atPath(RouteConstants.phoneInput);
      expect(guard(), isNull);
    });

    test('redirects splash → otp', () {
      withAuthState(otpState);
      atPath(RouteConstants.splash);
      expect(guard(), RouteConstants.otp);
    });

    test('redirects home → otp', () {
      withAuthState(otpState);
      atPath(RouteConstants.home);
      expect(guard(), RouteConstants.otp);
    });

    test('redirects login → otp (mid-flow guard)', () {
      withAuthState(otpState);
      atPath(RouteConstants.login);
      expect(guard(), RouteConstants.otp);
    });
  });

  // ═══════════════════════════════════════════════════════════════════
  // AuthAuthenticated — profile complete
  // ═══════════════════════════════════════════════════════════════════

  group('AuthAuthenticated (complete profile)', () {
    late AuthAuthenticated state;
    setUp(() => state = AuthAuthenticated(user: completeUser));

    test('allows home', () {
      withAuthState(state);
      atPath(RouteConstants.home);
      expect(guard(), isNull);
    });

    test('redirects splash → home', () {
      withAuthState(state);
      atPath(RouteConstants.splash);
      expect(guard(), RouteConstants.home);
    });

    test('redirects onboarding → home', () {
      withAuthState(state);
      atPath(RouteConstants.onboarding);
      expect(guard(), RouteConstants.home);
    });

    test('redirects login → home', () {
      withAuthState(state);
      atPath(RouteConstants.login);
      expect(guard(), RouteConstants.home);
    });

    test('redirects profileCompletion → home (already done)', () {
      withAuthState(state);
      atPath(RouteConstants.profileCompletion);
      expect(guard(), RouteConstants.home);
    });
  });

  // ═══════════════════════════════════════════════════════════════════
  // AuthAuthenticated — profile incomplete
  // ═══════════════════════════════════════════════════════════════════

  group('AuthAuthenticated (incomplete profile)', () {
    late AuthAuthenticated state;
    setUp(() => state = AuthAuthenticated(user: incompleteUser));

    test('allows profile completion screen', () {
      withAuthState(state);
      atPath(RouteConstants.profileCompletion);
      expect(guard(), isNull);
    });

    test('redirects home → profileCompletion', () {
      withAuthState(state);
      atPath(RouteConstants.home);
      expect(guard(), RouteConstants.profileCompletion);
    });

    test('redirects login → profileCompletion', () {
      withAuthState(state);
      atPath(RouteConstants.login);
      expect(guard(), RouteConstants.profileCompletion);
    });

    test('redirects splash → profileCompletion', () {
      withAuthState(state);
      atPath(RouteConstants.splash);
      expect(guard(), RouteConstants.profileCompletion);
    });
  });

  group('AuthAuthenticated (role routing)', () {
    setUp(() => withAuthState(AuthAuthenticated(user: completeUser)));

    test('waits on splash while the role is unresolved', () {
      when(mockAuthProvider.userRole).thenReturn(null);
      atPath(RouteConstants.home);
      expect(guard(), RouteConstants.splash);

      atPath(RouteConstants.splash);
      expect(guard(), isNull);
    });

    test('routes a resolved driver from splash to its role hub', () {
      when(mockAuthProvider.userRole).thenReturn('driver');
      atPath(RouteConstants.splash);
      expect(guard(), RouteConstants.driverHub);
    });

    test('protects nested driver routes from customer accounts', () {
      when(mockAuthProvider.userRole).thenReturn('customer');
      atPath('${RouteConstants.driverHub}/history');
      expect(guard(), RouteConstants.home);
    });

    test('keeps a driver on its nested route', () {
      when(mockAuthProvider.userRole).thenReturn('driver');
      atPath('${RouteConstants.driverHub}/history');
      expect(guard(), isNull);
    });

    test('redirects a driver away from customer-only routes', () {
      when(mockAuthProvider.userRole).thenReturn('driver');
      atPath(RouteConstants.home);
      expect(guard(), RouteConstants.driverHub);

      atPath(RouteConstants.checkout);
      expect(guard(), RouteConstants.driverHub);
    });

    test('allows shared profile and settings routes for drivers', () {
      when(mockAuthProvider.userRole).thenReturn('driver');
      atPath(RouteConstants.profile);
      expect(guard(), isNull);

      atPath(RouteConstants.settings);
      expect(guard(), isNull);
    });

    test('redirects a driver away from another role hub', () {
      when(mockAuthProvider.userRole).thenReturn('driver');
      atPath(RouteConstants.adminHub);
      expect(guard(), RouteConstants.driverHub);
    });
  });

  // ═══════════════════════════════════════════════════════════════════
  // AuthError
  // ═══════════════════════════════════════════════════════════════════

  group('AuthError', () {
    final errorState = AuthError(
      failure: AuthFailure(message: 'خطأ في التحقق', code: 'error'),
    );

    test('allows login on error', () {
      withAuthState(errorState);
      atPath(RouteConstants.login);
      expect(guard(), isNull);
    });

    test('allows phoneInput on error', () {
      withAuthState(errorState);
      atPath(RouteConstants.phoneInput);
      expect(guard(), isNull);
    });

    test('redirects home → login on error', () {
      withAuthState(errorState);
      atPath(RouteConstants.home);
      expect(guard(), RouteConstants.login);
    });

    test('redirects splash → login on error', () {
      withAuthState(errorState);
      atPath(RouteConstants.splash);
      expect(guard(), RouteConstants.login);
    });
  });

  // ═══════════════════════════════════════════════════════════════════
  // Stress Tests — Rapid Auth State Changes
  // ═══════════════════════════════════════════════════════════════════

  group('Stress: Rapid state transitions', () {
    test('cold start sequence: Initial→Loading→Unauthenticated all at /', () {
      // Initial: stay at splash
      withAuthState(const AuthInitial());
      atPath(RouteConstants.splash);
      expect(guard(), isNull, reason: 'AuthInitial@/ must stay');

      // Loading: stay at splash
      withAuthState(const AuthLoading());
      atPath(RouteConstants.splash);
      expect(guard(), isNull, reason: 'AuthLoading@/ must stay');

      // Unauthenticated: MUST redirect — this was the bug
      withAuthState(const AuthUnauthenticated());
      atPath(RouteConstants.splash);
      expect(
        guard(),
        RouteConstants.onboarding,
        reason: 'AuthUnauthenticated@/ must redirect to onboarding',
      );
    });

    test('session restore sequence: Initial→Loading→Authenticated at /', () {
      withAuthState(const AuthInitial());
      atPath(RouteConstants.splash);
      expect(guard(), isNull);

      withAuthState(const AuthLoading());
      atPath(RouteConstants.splash);
      expect(guard(), isNull);

      withAuthState(AuthAuthenticated(user: completeUser));
      atPath(RouteConstants.splash);
      expect(guard(), RouteConstants.home);
    });

    test('logout sequence: Authenticated→Unauthenticated at /home', () {
      withAuthState(AuthAuthenticated(user: completeUser));
      atPath(RouteConstants.home);
      expect(guard(), isNull);

      withAuthState(const AuthUnauthenticated());
      atPath(RouteConstants.home);
      expect(guard(), RouteConstants.onboarding);
    });

    test('OTP success sequence: OtpSent→Authenticated at /auth/otp', () {
      withAuthState(
        const AuthOtpSent(verificationId: 'vid', phoneNumber: '+201234567890'),
      );
      atPath(RouteConstants.otp);
      expect(guard(), isNull);

      withAuthState(AuthAuthenticated(user: incompleteUser));
      atPath(RouteConstants.otp);
      expect(guard(), RouteConstants.profileCompletion);
    });

    test('Google login: Unauthenticated→Authenticated at /auth/login', () {
      withAuthState(const AuthUnauthenticated());
      atPath(RouteConstants.login);
      expect(guard(), isNull);

      withAuthState(AuthAuthenticated(user: completeUser));
      atPath(RouteConstants.login);
      expect(guard(), RouteConstants.home);
    });

    test('error recovery: Error→Unauthenticated at /auth/login', () {
      final errState = AuthError(
        failure: AuthFailure(message: 'err', code: 'err'),
      );
      withAuthState(errState);
      atPath(RouteConstants.login);
      expect(guard(), isNull);

      withAuthState(const AuthUnauthenticated());
      atPath(RouteConstants.login);
      expect(guard(), isNull);
    });
  });
}
