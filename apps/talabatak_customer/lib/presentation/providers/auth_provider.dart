import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/errors/failures.dart';
import '../../core/logger/app_logger.dart';
import '../../core/usecases/use_case.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/auth/verify_phone_number_usecase.dart';
import '../../domain/usecases/auth/verify_otp_usecase.dart';
import '../../domain/usecases/auth/sign_in_with_google_usecase.dart';
import '../../domain/usecases/auth/sign_out_usecase.dart';
import '../../domain/usecases/auth/get_current_user_usecase.dart';
import '../../domain/usecases/auth/update_profile_usecase.dart';
import '../../domain/usecases/auth/register_with_email_usecase.dart';
import '../../domain/usecases/auth/sign_in_with_email_usecase.dart';
import '../../domain/usecases/auth/send_password_reset_usecase.dart';
import '../../domain/usecases/auth/send_email_verification_usecase.dart';
import '../../domain/usecases/auth/delete_account_usecase.dart';
import 'auth_state.dart';

/// Authentication state controller using [ChangeNotifier] + Provider pattern.
///
/// Orchestrates all auth use cases, maintains the [AuthState] machine,
/// and listens to the Firebase Auth state stream for real-time session tracking.
///
/// Lifecycle:
///  1. [initialize] is called once on app startup → restores session
///  2. [_authStreamSubscription] keeps state in sync with Firebase Auth
///  3. UI reads [state] and calls [sendOtp], [confirmOtp], [signInWithGoogle], [signOut]
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required VerifyPhoneNumberUseCase verifyPhoneNumber,
    required VerifyOtpUseCase verifyOtp,
    required SignInWithGoogleUseCase signInWithGoogle,
    required SignOutUseCase signOut,
    required GetCurrentUserUseCase getCurrentUser,
    required RestoreSessionUseCase restoreSession,
    required StreamAuthStateUseCase streamAuthState,
    required UpdateProfileUseCase updateProfile,
    required RegisterWithEmailUseCase registerWithEmail,
    required SignInWithEmailUseCase signInWithEmail,
    required SendPasswordResetUseCase sendPasswordReset,
    required SendEmailVerificationUseCase sendEmailVerification,
    required DeleteAccountUseCase deleteAccount,
  }) : _verifyPhoneNumber = verifyPhoneNumber,
       _verifyOtp = verifyOtp,
       _signInWithGoogle = signInWithGoogle,
       _signOut = signOut,
       _getCurrentUser = getCurrentUser,
       _restoreSession = restoreSession,
       _streamAuthState = streamAuthState,
       _updateProfile = updateProfile,
       _registerWithEmail = registerWithEmail,
       _signInWithEmail = signInWithEmail,
       _sendPasswordReset = sendPasswordReset,
       _sendEmailVerification = sendEmailVerification,
       _deleteAccount = deleteAccount;

  // ─── Use Cases ────────────────────────────────────────────────────
  final VerifyPhoneNumberUseCase _verifyPhoneNumber;
  final VerifyOtpUseCase _verifyOtp;
  final SignInWithGoogleUseCase _signInWithGoogle;
  final SignOutUseCase _signOut;
  final GetCurrentUserUseCase _getCurrentUser;
  final RestoreSessionUseCase _restoreSession;
  final StreamAuthStateUseCase _streamAuthState;
  final UpdateProfileUseCase _updateProfile;
  final RegisterWithEmailUseCase _registerWithEmail;
  final SignInWithEmailUseCase _signInWithEmail;
  final SendPasswordResetUseCase _sendPasswordReset;
  final SendEmailVerificationUseCase _sendEmailVerification;
  final DeleteAccountUseCase _deleteAccount;

  static const String _tag = 'AuthProvider';

  // ─── State ────────────────────────────────────────────────────────
  AuthState _state = const AuthInitial();
  AuthState get state => _state;

  /// Resolved application role for the authenticated user
  /// ('admin' | 'merchant' | 'driver' | 'customer').
  ///
  /// Null until the splash screen finishes [RoleResolver.resolve].
  /// [RouteGuard] keeps a complete authenticated session on splash until then.
  String? _userRole;
  String? get userRole => _userRole;

  /// Stores the role result from [RoleResolver] and notifies listeners
  /// so [RouteGuard] re-evaluates role-specific destinations.
  void setUserRole(String role) {
    if (_userRole == role) return;
    AppLogger.info('User role stored: $role', tag: _tag);
    _userRole = role;
    notifyListeners();
  }

  /// Convenience getters for common state checks in UI
  bool get isAuthenticated => _state is AuthAuthenticated;
  bool get isLoading => _state is AuthLoading;
  bool get isUnauthenticated => _state is AuthUnauthenticated;
  bool get isOtpSent => _state is AuthOtpSent;

  UserEntity? get currentUser {
    if (_state is AuthAuthenticated) {
      return (_state as AuthAuthenticated).user;
    }
    return _getCurrentUser();
  }

  /// The [verificationId] stored during the OTP flow.
  String? get verificationId =>
      _state is AuthOtpSent ? (_state as AuthOtpSent).verificationId : null;

  /// The phone number the OTP was sent to.
  String? get otpPhoneNumber =>
      _state is AuthOtpSent ? (_state as AuthOtpSent).phoneNumber : null;

  // ─── Subscriptions ────────────────────────────────────────────────
  StreamSubscription<UserEntity?>? _authStreamSubscription;
  bool _initialized = false;

  // ─── Auth State Stream ───────────────────────────────────────
  // Broadcast stream consumed by GoRouterRefreshStream.
  // Using a broadcast controller so multiple listeners can subscribe
  // without interference (router + any future diagnostics listener).
  final StreamController<AuthState> _stateStreamController =
      StreamController<AuthState>.broadcast();

  /// Broadcast stream of [AuthState] changes.
  ///
  /// Consumed by [GoRouterRefreshStream] in [AppRouter] to trigger
  /// GoRouter redirect re-evaluation on every auth state transition.
  Stream<AuthState> get authStateStream => _stateStreamController.stream;

  // ─── Initialization ───────────────────────────────────────────────

  /// Initialize auth state on app startup.
  ///
  /// 1. Restores any cached Firebase session.
  /// 2. Subscribes to the Firebase Auth state stream for real-time updates.
  Future<void> initialize() async {
    if (_initialized) {
      AppLogger.warning(
        'AuthProvider.initialize() called more than once — ignoring.',
        tag: _tag,
      );
      return;
    }
    _initialized = true;
    AppLogger.info('AuthProvider initializing...', tag: _tag);

    // Subscribe to the real-time auth stream
    _authStreamSubscription = _streamAuthState(const NoParams()).listen(
      _onAuthStateChanged,
      onError: (Object error) {
        AppLogger.error('Auth stream error', tag: _tag, error: error);
        _emit(const AuthUnauthenticated());
      },
    );

    // Attempt to restore the cached session immediately
    final restoredUser = await _restoreSession();
    if (restoredUser != null) {
      AppLogger.info('Session restored for: ${restoredUser.uid}', tag: _tag);
      _emit(AuthAuthenticated(user: restoredUser));
    } else {
      // Stream will emit AuthUnauthenticated when Firebase confirms no session
      // We emit it eagerly to avoid a prolonged AuthInitial state
      if (_state is AuthInitial) {
        _emit(const AuthUnauthenticated());
      }
    }
  }

  void _onAuthStateChanged(UserEntity? user) {
    AppLogger.debug('Auth stream emitted: ${user?.uid ?? 'null'}', tag: _tag);
    if (user != null) {
      _emit(AuthAuthenticated(user: user));
    } else {
      // Only update to unauthenticated if not currently in OTP flow
      if (_state is! AuthOtpSent && _state is! AuthLoading) {
        _emit(const AuthUnauthenticated());
      }
    }
  }

  // ─── Phone OTP Flow ───────────────────────────────────────────────

  /// Step 1: Send OTP SMS to [phoneNumber].
  ///
  /// Transitions: Loading → OtpSent | Error
  Future<void> sendOtp(String phoneNumber) async {
    AppLogger.info('Sending OTP to: $phoneNumber', tag: _tag);
    _emit(const AuthLoading());

    final result = await _verifyPhoneNumber(
      VerifyPhoneNumberParams(phoneNumber: phoneNumber),
    );

    result.fold(
      (failure) {
        AppLogger.error('sendOtp failed: ${failure.message}', tag: _tag);
        _emit(AuthError(failure: failure));
      },
      (verificationId) {
        if (verificationId == 'auto-verified') {
          // Android auto-retrieval already signed the user in
          AppLogger.info('Android auto-verification successful.', tag: _tag);
          // The auth stream will pick up the signed-in user automatically
        } else {
          AppLogger.info('OTP sent. Awaiting user input.', tag: _tag);
          _emit(
            AuthOtpSent(
              verificationId: verificationId,
              phoneNumber: phoneNumber,
            ),
          );
        }
      },
    );
  }

  /// Step 2: Confirm the OTP entered by the user.
  ///
  /// Transitions: Loading → Authenticated | Error
  Future<void> confirmOtp({
    required String verificationId,
    required String otp,
  }) async {
    AppLogger.info('Confirming OTP...', tag: _tag);
    _emit(const AuthLoading());

    final result = await _verifyOtp(
      VerifyOtpParams(verificationId: verificationId, otp: otp),
    );

    result.fold(
      (failure) {
        AppLogger.error('confirmOtp failed: ${failure.message}', tag: _tag);
        _emit(AuthError(failure: failure));
      },
      (user) {
        AppLogger.info(
          'OTP confirmed. User authenticated: ${user.uid}',
          tag: _tag,
        );
        _emit(AuthAuthenticated(user: user));
      },
    );
  }

  // ─── Google Sign-In ───────────────────────────────────────────────

  /// Sign in with Google.
  ///
  /// Transitions: Loading → Authenticated | Error
  Future<void> signInWithGoogle() async {
    AppLogger.info('Starting Google Sign-In...', tag: _tag);
    _emit(const AuthLoading());

    final result = await _signInWithGoogle(const NoParams());

    result.fold(
      (failure) {
        AppLogger.error('Google Sign-In failed: ${failure.message}', tag: _tag);
        // Restore previous state if user cancelled
        if (failure is AuthFailure &&
            failure.code == 'google-sign-in-cancelled') {
          _emit(const AuthUnauthenticated());
        } else {
          _emit(AuthError(failure: failure));
        }
      },
      (user) {
        AppLogger.info('Google Sign-In successful: ${user.uid}', tag: _tag);
        _emit(AuthAuthenticated(user: user));
      },
    );
  }

  // ─── Email Authentication ─────────────────────────────────────────

  /// Register with email and password.
  ///
  /// Transitions: Loading → Authenticated | Error
  Future<void> registerWithEmail({
    required String email,
    required String password,
  }) async {
    AppLogger.info('Registering with email...', tag: _tag);
    _emit(const AuthLoading());

    final result = await _registerWithEmail(email: email, password: password);

    result.fold(
      (failure) {
        AppLogger.error(
          'Email registration failed: ${failure.message}',
          tag: _tag,
        );
        _emit(AuthError(failure: failure));
      },
      (user) {
        AppLogger.info('Email registration successful: ${user.uid}', tag: _tag);
        _emit(AuthAuthenticated(user: user));
      },
    );
  }

  /// Sign in with email and password.
  ///
  /// Transitions: Loading → Authenticated | Error
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    AppLogger.info('Signing in with email...', tag: _tag);
    _emit(const AuthLoading());

    final result = await _signInWithEmail(email: email, password: password);

    result.fold(
      (failure) {
        AppLogger.error('Email sign in failed: ${failure.message}', tag: _tag);
        _emit(AuthError(failure: failure));
      },
      (user) {
        AppLogger.info('Email sign in successful: ${user.uid}', tag: _tag);
        _emit(AuthAuthenticated(user: user));
      },
    );
  }

  /// Send password reset email.
  Future<bool> sendPasswordResetEmail(String email) async {
    AppLogger.info('Sending password reset email...', tag: _tag);
    final previousState = _state;
    _emit(const AuthLoading());

    final result = await _sendPasswordReset(email);

    return result.fold(
      (failure) {
        AppLogger.error('Password reset failed: ${failure.message}', tag: _tag);
        _emit(AuthError(failure: failure));
        return false;
      },
      (_) {
        AppLogger.info('Password reset email sent.', tag: _tag);
        _emit(previousState);
        return true;
      },
    );
  }

  /// Send email verification link.
  Future<bool> sendEmailVerification() async {
    AppLogger.info('Sending email verification link...', tag: _tag);

    final result = await _sendEmailVerification();

    return result.fold(
      (failure) {
        AppLogger.error(
          'Email verification failed: ${failure.message}',
          tag: _tag,
        );
        return false;
      },
      (_) {
        AppLogger.info('Email verification link sent.', tag: _tag);
        return true;
      },
    );
  }

  // ─── Sign Out & Delete ──────────────────────────────────────────

  /// Sign out the current user.
  ///
  /// Transitions: Loading → Unauthenticated | Error
  Future<void> signOut() async {
    AppLogger.info('Signing out user: ${currentUser?.uid}', tag: _tag);
    _emit(const AuthLoading());

    final result = await _signOut(const NoParams());

    result.fold(
      (failure) {
        AppLogger.error('Sign out failed: ${failure.message}', tag: _tag);
        _emit(AuthError(failure: failure));
      },
      (_) {
        AppLogger.info('User signed out.', tag: _tag);
        _emit(const AuthUnauthenticated());
      },
    );
  }

  /// Delete the user's account and all associated data.
  Future<bool> deleteAccount() async {
    AppLogger.info('Deleting account for user: ${currentUser?.uid}', tag: _tag);
    _emit(const AuthLoading());

    final result = await _deleteAccount(const NoParams());

    return result.fold(
      (failure) {
        AppLogger.error('Delete account failed: ${failure.message}', tag: _tag);
        _emit(AuthError(failure: failure));
        return false;
      },
      (_) {
        AppLogger.info('Account deleted successfully.', tag: _tag);
        _emit(const AuthUnauthenticated());
        return true;
      },
    );
  }

  // ─── Profile Completion ───────────────────────────────────────────

  /// Complete or update the user's profile.
  ///
  /// Updates Firestore and refreshes the [AuthAuthenticated] state
  /// with the new [UserEntity].
  Future<bool> updateProfile({
    String? name,
    String? email,
    String? photoUrl,
  }) async {
    final uid = currentUser?.uid;
    if (uid == null) {
      AppLogger.warning(
        'updateProfile called without authenticated user.',
        tag: _tag,
      );
      return false;
    }

    AppLogger.info('Updating profile for: $uid', tag: _tag);
    _emit(const AuthLoading());

    final result = await _updateProfile(
      UpdateProfileParams(
        uid: uid,
        name: name,
        email: email,
        photoUrl: photoUrl,
      ),
    );

    return result.fold(
      (failure) {
        AppLogger.error('updateProfile failed: ${failure.message}', tag: _tag);
        _emit(AuthError(failure: failure));
        return false;
      },
      (updatedUser) {
        AppLogger.info('Profile updated for: $uid', tag: _tag);
        _emit(AuthAuthenticated(user: updatedUser));
        return true;
      },
    );
  }

  // ─── Error Recovery ───────────────────────────────────────────────

  /// Clear error state and return to [AuthUnauthenticated].
  /// Call this when the user dismisses an error dialog.
  void clearError() {
    if (_state is AuthError) {
      _emit(const AuthUnauthenticated());
    }
  }

  /// Return to login screen from OTP screen (user pressed "back").
  void cancelOtpFlow() {
    if (_state is AuthOtpSent) {
      _emit(const AuthUnauthenticated());
    }
  }

  // ─── Internal ─────────────────────────────────────────────────────

  void _emit(AuthState newState) {
    if (_state == newState) return; // No redundant rebuilds
    AppLogger.debug(
      'Auth state: ${_state.runtimeType} → ${newState.runtimeType}',
      tag: _tag,
    );
    _state = newState;
    if (newState is AuthUnauthenticated) {
      _userRole = null; // Role is session-scoped — reset with the session
    }
    // 1. Notify stream consumers (GoRouterRefreshStream)
    if (!_stateStreamController.isClosed) {
      _stateStreamController.add(newState);
    }
    // 2. Notify ChangeNotifier listeners (UI Consumers/Providers)
    notifyListeners();
  }

  @override
  void dispose() {
    _stateStreamController.close();
    _authStreamSubscription?.cancel();
    super.dispose();
  }
}
