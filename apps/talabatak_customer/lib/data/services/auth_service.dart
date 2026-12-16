import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart'
    show FirebaseAuthPlatform;
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../core/errors/failures.dart';
import '../../core/errors/error_handler.dart';
import '../../core/logger/app_logger.dart';
import '../../core/constants/app_constants.dart';

/// Authentication service wrapping Firebase Auth and Google Sign-In.
///
/// All methods return [Either<Failure, T>] — callers never deal with
/// raw Firebase exceptions.
///
/// ─── Platform Differences ─────────────────────────────────────────────
/// Phone Auth:
///   • Android/iOS → [verifyPhoneNumber] callbacks + [PhoneAuthProvider]
///   • Web         → [signInWithPhoneNumber] + [RecaptchaVerifier] (invisible)
///                   + [ConfirmationResult.confirm(code)]
///
/// Google Sign-In:
///   • Android/iOS → [google_sign_in] package + Firebase credential
///   • Web         → [signInWithPopup(GoogleAuthProvider())] directly
///                   (avoids google_sign_in popup issues on Flutter Web)
class AuthService {
  AuthService({
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        // On web we use signInWithPopup — GoogleSignIn is never needed.
        // Skipping initialization eliminates the 'ClientID not set' warning.
        _googleSignIn = kIsWeb
            ? null
            : (googleSignIn ?? GoogleSignIn(scopes: ['email', 'profile']));

  final FirebaseAuth _auth;
  final GoogleSignIn? _googleSignIn;

  /// Stored on web after [signInWithPhoneNumber] — used in [verifyOtp].
  ConfirmationResult? _webConfirmationResult;

  static const String _tag = 'AuthService';

  // ─── Stream & Current User ────────────────────────────────────────

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  Stream<User?> get idTokenChanges => _auth.idTokenChanges();
  User? get currentUser => _auth.currentUser;
  bool get isSignedIn => _auth.currentUser != null;

  // ─── Phone Authentication ─────────────────────────────────────────

  /// Send SMS OTP to [phoneNumber] (E.164 format).
  ///
  /// Returns [Right(verificationId)] on success.
  /// On web: uses invisible reCAPTCHA via [RecaptchaVerifier].
  /// On mobile: uses callback-based [verifyPhoneNumber].
  Future<Either<AuthFailure, String>> verifyPhoneNumber(
      String phoneNumber) async {
    AppLogger.info('Sending OTP to $phoneNumber', tag: _tag);
    if (kIsWeb) {
      return _verifyPhoneNumberWeb(phoneNumber);
    }
    return _verifyPhoneNumberMobile(phoneNumber);
  }

  Future<Either<AuthFailure, String>> _verifyPhoneNumberWeb(
      String phoneNumber) async {
    try {
      // reCAPTCHA — compact size, dark theme, fires programmatically on web.
      final verifier = RecaptchaVerifier(
        size: RecaptchaVerifierSize.compact,
        theme: RecaptchaVerifierTheme.dark,
        onSuccess: () =>
            AppLogger.debug('reCAPTCHA verified silently', tag: _tag),
        onError: (FirebaseAuthException e) =>
            AppLogger.error('reCAPTCHA error: ${e.code}', tag: _tag),
        onExpired: () =>
            AppLogger.warning('reCAPTCHA expired', tag: _tag),
        auth: FirebaseAuthPlatform.instance,
      );

      _webConfirmationResult =
          await _auth.signInWithPhoneNumber(phoneNumber, verifier);

      AppLogger.info('OTP sent via web flow.', tag: _tag);
      return Right(_webConfirmationResult!.verificationId);
    } on FirebaseAuthException catch (e, stack) {
      AppLogger.error('verifyPhoneNumber web failed: ${e.code}',
          tag: _tag, error: e, stackTrace: stack);
      _webConfirmationResult = null;
      return Left(ErrorHandler.handleFirebaseAuth(e));
    } catch (e, stack) {
      AppLogger.error('verifyPhoneNumber web unexpected error',
          tag: _tag, error: e, stackTrace: stack);
      _webConfirmationResult = null;
      return Left(AuthFailure.unknown());
    }
  }

  Future<Either<AuthFailure, String>> _verifyPhoneNumberMobile(
      String phoneNumber) async {
    final completer = Completer<Either<AuthFailure, String>>();

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: AppConstants.networkTimeout,

        verificationCompleted: (PhoneAuthCredential credential) async {
          AppLogger.info('Auto-verification triggered (Android)', tag: _tag);
          if (!completer.isCompleted) {
            completer.complete(const Right('auto-verified'));
          }
        },

        verificationFailed: (FirebaseAuthException e) {
          AppLogger.error('Phone verification failed: ${e.code}', tag: _tag);
          if (!completer.isCompleted) {
            completer.complete(Left(ErrorHandler.handleFirebaseAuth(e)));
          }
        },

        codeSent: (String verificationId, int? resendToken) {
          AppLogger.info('OTP sent (mobile). VerificationId received.',
              tag: _tag);
          if (!completer.isCompleted) {
            completer.complete(Right(verificationId));
          }
        },

        codeAutoRetrievalTimeout: (String verificationId) {
          AppLogger.info('Auto-retrieval timeout.', tag: _tag);
          if (!completer.isCompleted) {
            completer.complete(Right(verificationId));
          }
        },
      );

      return await completer.future;
    } on FirebaseAuthException catch (e, stack) {
      AppLogger.error('verifyPhoneNumber mobile failed',
          tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseAuth(e));
    } catch (e, stack) {
      AppLogger.error('verifyPhoneNumber mobile unexpected error',
          tag: _tag, error: e, stackTrace: stack);
      return Left(AuthFailure.unknown());
    }
  }

  /// Step 2: Confirm the OTP entered by the user.
  ///
  /// On web: uses stored [ConfirmationResult.confirm].
  /// On mobile: creates [PhoneAuthProvider.credential] and signs in.
  Future<Either<AuthFailure, UserCredential>> verifyOtp({
    required String verificationId,
    required String otp,
  }) async {
    AppLogger.info('Verifying OTP...', tag: _tag);
    try {
      UserCredential userCredential;

      if (kIsWeb && _webConfirmationResult != null) {
        // Web: use the stored ConfirmationResult
        userCredential = await _webConfirmationResult!.confirm(otp);
        _webConfirmationResult = null; // consume
      } else {
        // Mobile: standard PhoneAuthProvider credential
        final credential = PhoneAuthProvider.credential(
          verificationId: verificationId,
          smsCode: otp,
        );
        userCredential = await _auth.signInWithCredential(credential);
      }

      AppLogger.info(
          'OTP verified. UID: ${userCredential.user?.uid}', tag: _tag);
      return Right(userCredential);
    } on FirebaseAuthException catch (e, stack) {
      AppLogger.error('OTP verification failed: ${e.code}',
          tag: _tag, error: e, stackTrace: stack);
      _webConfirmationResult = null;
      return Left(ErrorHandler.handleFirebaseAuth(e));
    } catch (e, stack) {
      AppLogger.error('verifyOtp unexpected error',
          tag: _tag, error: e, stackTrace: stack);
      _webConfirmationResult = null;
      return Left(AuthFailure.unknown());
    }
  }

  // ─── Email & Password Authentication ──────────────────────────────

  /// Register a new user with email and password.
  Future<Either<AuthFailure, UserCredential>> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    AppLogger.info('Registering new user with email...', tag: _tag);
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      AppLogger.info('User registered successfully. UID: ${credential.user?.uid}', tag: _tag);
      return Right(credential);
    } on FirebaseAuthException catch (e, stack) {
      AppLogger.error('Email registration failed: ${e.code}', tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseAuth(e));
    } catch (e, stack) {
      AppLogger.error('Email registration unexpected error', tag: _tag, error: e, stackTrace: stack);
      return Left(AuthFailure.unknown());
    }
  }

  /// Sign in with email and password.
  Future<Either<AuthFailure, UserCredential>> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    AppLogger.info('Signing in with email...', tag: _tag);
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      AppLogger.info('Sign in successful. UID: ${credential.user?.uid}', tag: _tag);
      return Right(credential);
    } on FirebaseAuthException catch (e, stack) {
      AppLogger.error('Email sign in failed: ${e.code}', tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseAuth(e));
    } catch (e, stack) {
      AppLogger.error('Email sign in unexpected error', tag: _tag, error: e, stackTrace: stack);
      return Left(AuthFailure.unknown());
    }
  }

  /// Send a password reset email.
  Future<Either<AuthFailure, void>> sendPasswordResetEmail(String email) async {
    AppLogger.info('Sending password reset email to $email...', tag: _tag);
    try {
      await _auth.sendPasswordResetEmail(email: email);
      AppLogger.info('Password reset email sent.', tag: _tag);
      return const Right(null);
    } on FirebaseAuthException catch (e, stack) {
      AppLogger.error('Send password reset email failed: ${e.code}', tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseAuth(e));
    } catch (e, stack) {
      AppLogger.error('Send password reset email unexpected error', tag: _tag, error: e, stackTrace: stack);
      return Left(AuthFailure.unknown());
    }
  }

  /// Send email verification link to current user.
  Future<Either<AuthFailure, void>> sendEmailVerification() async {
    AppLogger.info('Sending email verification...', tag: _tag);
    try {
      final user = _auth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
        AppLogger.info('Email verification sent.', tag: _tag);
        return const Right(null);
      }
      return const Right(null);
    } on FirebaseAuthException catch (e, stack) {
      AppLogger.error('Send email verification failed: ${e.code}', tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseAuth(e));
    } catch (e, stack) {
      AppLogger.error('Send email verification unexpected error', tag: _tag, error: e, stackTrace: stack);
      return Left(AuthFailure.unknown());
    }
  }

  // ─── Google Sign-In ───────────────────────────────────────────────

  /// Sign in with Google.
  ///
  /// • Web: uses [FirebaseAuth.signInWithPopup] with [GoogleAuthProvider]
  ///        (avoids google_sign_in popup reliability issues on Flutter Web)
  /// • Mobile: uses [google_sign_in] package → Firebase credential
  Future<Either<AuthFailure, UserCredential>> signInWithGoogle() async {
    AppLogger.info('Starting Google Sign-In...', tag: _tag);
    if (kIsWeb) {
      return _signInWithGoogleWeb();
    }
    return _signInWithGoogleMobile();
  }

  Future<Either<AuthFailure, UserCredential>> _signInWithGoogleWeb() async {
    try {
      final googleProvider = GoogleAuthProvider()
        ..addScope('email')
        ..addScope('profile');

      final userCredential = await _auth.signInWithPopup(googleProvider);
      AppLogger.info(
          'Google Sign-In (web) successful. UID: ${userCredential.user?.uid}',
          tag: _tag);
      return Right(userCredential);
    } on FirebaseAuthException catch (e, stack) {
      // popup-closed-by-user is treated as cancellation, not error
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request') {
        AppLogger.info('Google Sign-In popup closed by user.', tag: _tag);
        return Left(AuthFailure.googleSignInCancelled());
      }
      AppLogger.error('Google Sign-In web failed: ${e.code}',
          tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseAuth(e));
    } catch (e, stack) {
      AppLogger.error('Google Sign-In web unexpected error',
          tag: _tag, error: e, stackTrace: stack);
      return Left(AuthFailure.googleSignInFailed());
    }
  }

  Future<Either<AuthFailure, UserCredential>> _signInWithGoogleMobile() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn!.signIn();

      if (googleUser == null) {
        AppLogger.info('Google Sign-In cancelled by user.', tag: _tag);
        return Left(AuthFailure.googleSignInCancelled());
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      if (googleAuth.idToken == null) {
        AppLogger.error('Google ID token is null.', tag: _tag);
        return Left(AuthFailure.googleSignInFailed());
      }

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      AppLogger.info(
          'Google Sign-In (mobile) successful. UID: ${userCredential.user?.uid}',
          tag: _tag);
      return Right(userCredential);
    } on FirebaseAuthException catch (e, stack) {
      AppLogger.error('Google Sign-In mobile Firebase error: ${e.code}',
          tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseAuth(e));
    } catch (e, stack) {
      AppLogger.error('Google Sign-In mobile unexpected error',
          tag: _tag, error: e, stackTrace: stack);
      return Left(AuthFailure.googleSignInFailed());
    }
  }

  // ─── Session Management ───────────────────────────────────────────

  Future<User?> restoreSession() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.reload();
        AppLogger.info('Session restored for UID: ${user.uid}', tag: _tag);
        return _auth.currentUser;
      }
      AppLogger.info('No active session found.', tag: _tag);
      return null;
    } on FirebaseAuthException catch (e) {
      AppLogger.warning('Session restore failed: ${e.code}', tag: _tag);
      if (e.code == 'user-disabled' || e.code == 'user-token-expired') {
        await signOut();
      }
      return null;
    } catch (e, stack) {
      AppLogger.error('restoreSession unexpected error',
          tag: _tag, error: e, stackTrace: stack);
      return null;
    }
  }

  /// Sign out from Firebase and Google.
  ///
  /// Each sign-out is isolated — failure of one does not prevent the other.
  Future<void> signOut() async {
    AppLogger.info('Signing out user: ${_auth.currentUser?.uid}', tag: _tag);
    _webConfirmationResult = null;

    // Firebase sign-out
    try {
      await _auth.signOut();
      AppLogger.info('Firebase signed out.', tag: _tag);
    } catch (e, stack) {
      AppLogger.error('Firebase signOut failed', tag: _tag, error: e, stackTrace: stack);
    }

    // Google sign-out (only relevant for mobile Google auth)
    if (!kIsWeb) {
      try {
        await _googleSignIn?.signOut();
        AppLogger.info('GoogleSignIn signed out.', tag: _tag);
      } catch (e) {
        AppLogger.warning('GoogleSignIn signOut failed (non-critical)',
            tag: _tag);
      }
    }
  }

  Future<void> reloadCurrentUser() async {
    await _auth.currentUser?.reload();
  }

  Future<String?> getIdToken({bool forceRefresh = false}) async {
    return _auth.currentUser?.getIdToken(forceRefresh);
  }

  Future<Either<AuthFailure, void>> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
      return const Right(null);
    } on FirebaseAuthException catch (e, stack) {
      AppLogger.error('Account deletion failed: ${e.code}',
          tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseAuth(e));
    }
  }
}
