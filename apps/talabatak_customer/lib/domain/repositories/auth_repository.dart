import 'package:dartz/dartz.dart';
import '../entities/user_entity.dart';
import '../../core/errors/failures.dart';

/// Abstract contract for authentication operations.
///
/// All repository methods return [Either<Failure, T>] — the domain
/// layer never sees raw Firebase exceptions.
/// Implementation lives in [AuthRepositoryImpl] in the data layer.
abstract interface class AuthRepository {
  // ─── Auth State Stream ────────────────────────────────────────────

  /// Real-time stream of the current authenticated [UserEntity].
  /// Emits null when the user signs out or is not authenticated.
  Stream<UserEntity?> get authStateChanges;

  /// Synchronously returns the currently cached [UserEntity], or null.
  UserEntity? get currentUser;

  // ─── Phone Authentication ─────────────────────────────────────────

  /// Step 1: Send OTP SMS to [phoneNumber] (E.164 format).
  /// Returns the [verificationId] string needed to confirm the OTP.
  Future<Either<AuthFailure, String>> verifyPhoneNumber(String phoneNumber);

  /// Step 2: Verify the OTP and sign the user in.
  /// Returns the authenticated [UserEntity] on success.
  Future<Either<AuthFailure, UserEntity>> verifyOtp({
    required String verificationId,
    required String otp,
  });

  // ─── Email Authentication ─────────────────────────────────────────

  /// Register a new user with email and password.
  Future<Either<AuthFailure, UserEntity>> registerWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Sign in with email and password.
  Future<Either<AuthFailure, UserEntity>> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Send a password reset email.
  Future<Either<AuthFailure, void>> sendPasswordResetEmail(String email);

  /// Send email verification link to current user.
  Future<Either<AuthFailure, void>> sendEmailVerification();

  // ─── Google Sign-In ───────────────────────────────────────────────

  /// Sign in with Google OAuth.
  /// Returns the authenticated [UserEntity] on success.
  Future<Either<AuthFailure, UserEntity>> signInWithGoogle();

  // ─── Session ──────────────────────────────────────────────────────

  /// Restore the session from the Firebase Auth cache.
  /// Returns the cached [UserEntity] if the session is still valid, or null.
  Future<UserEntity?> restoreSession();

  /// Sign out from Firebase Auth and Google.
  Future<Either<AuthFailure, void>> signOut();

  /// Permanently delete the current user's account.
  Future<Either<AuthFailure, void>> deleteAccount();

  // ─── Profile ──────────────────────────────────────────────────────

  /// Update the user's profile (name, email, photoUrl) in Firestore.
  Future<Either<Failure, UserEntity>> updateProfile({
    required String uid,
    String? name,
    String? email,
    String? photoUrl,
  });
}
