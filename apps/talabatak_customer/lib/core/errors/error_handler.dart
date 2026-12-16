import 'package:firebase_auth/firebase_auth.dart';
import 'failures.dart';

/// Centralized error mapper from platform exceptions to [Failure] objects.
class ErrorHandler {
  ErrorHandler._();

  /// Maps [FirebaseAuthException] to [AuthFailure].
  static AuthFailure handleFirebaseAuth(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-phone-number':
        return AuthFailure.invalidPhone();
      case 'invalid-verification-code':
        return AuthFailure.invalidOtp();
      case 'session-expired':
        return AuthFailure.otpExpired();
      case 'too-many-requests':
        return AuthFailure.tooManyRequests();
      case 'user-disabled':
        return AuthFailure.userDisabled();
      case 'user-not-found':
        return AuthFailure.userNotFound();
      case 'network-request-failed':
        return const AuthFailure(
          message: 'لا يوجد اتصال بالإنترنت.',
          code: 'network-request-failed',
        );
      default:
        return AuthFailure(
          message: e.message ?? 'حدث خطأ في المصادقة.',
          code: e.code,
        );
    }
  }

  /// Maps [FirebaseException] (Firestore, Storage) to the appropriate [Failure].
  static Failure handleFirebaseException(FirebaseException e) {
    switch (e.code) {
      case 'not-found':
        return FirestoreFailure.notFound();
      case 'permission-denied':
        return FirestoreFailure.permissionDenied();
      case 'unavailable':
        return FirestoreFailure.unavailable();
      case 'network-request-failed':
        return const NetworkFailure();
      case 'object-not-found':
        return StorageFailure.uploadFailed();
      default:
        return FirestoreFailure(
          message: e.message ?? 'خطأ غير معروف.',
          code: e.code,
        );
    }
  }

  /// Maps generic [Exception] to [Failure].
  static Failure handleGenericException(Object e) {
    if (e is FirebaseAuthException) return handleFirebaseAuth(e);
    if (e is FirebaseException) return handleFirebaseException(e);
    return FirestoreFailure(
      message: e.toString(),
      code: 'unknown',
    );
  }
}
