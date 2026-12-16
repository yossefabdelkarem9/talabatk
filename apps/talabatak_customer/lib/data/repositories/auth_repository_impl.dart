import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../core/errors/failures.dart';
import '../../core/logger/app_logger.dart';
import '../../core/constants/app_constants.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

/// Concrete implementation of [AuthRepository].
///
/// Orchestrates [AuthService] (Firebase Auth) and [FirestoreService]
/// (user profile persistence). The domain layer never imports from here.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthService authService,
    required FirestoreService firestoreService,
  })  : _authService = authService,
        _firestoreService = firestoreService;

  final AuthService _authService;
  final FirestoreService _firestoreService;

  static const String _tag = 'AuthRepositoryImpl';

  // ─── Auth State ───────────────────────────────────────────────────

  @override
  Stream<UserEntity?> get authStateChanges {
    return _authService.authStateChanges.asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      return _fetchOrCreateUserEntity(firebaseUser);
    });
  }

  @override
  UserEntity? get currentUser {
    final firebaseUser = _authService.currentUser;
    if (firebaseUser == null) return null;
    // Return a minimal entity from Firebase Auth data
    // (Full Firestore data is loaded async via authStateChanges)
    return UserEntity(
      uid: firebaseUser.uid,
      name: firebaseUser.displayName,
      phone: firebaseUser.phoneNumber,
      email: firebaseUser.email,
      photoUrl: firebaseUser.photoURL,
      role: AppConstants.roleCustomer,
      isActive: true,
      isBlocked: false,
      isEmailVerified: firebaseUser.emailVerified,
    );
  }

  // ─── Phone Authentication ─────────────────────────────────────────

  @override
  Future<Either<AuthFailure, String>> verifyPhoneNumber(
      String phoneNumber) async {
    return _authService.verifyPhoneNumber(phoneNumber);
  }

  @override
  Future<Either<AuthFailure, UserEntity>> verifyOtp({
    required String verificationId,
    required String otp,
  }) async {
    AppLogger.info('AuthRepository: verifying OTP', tag: _tag);
    final result = await _authService.verifyOtp(
      verificationId: verificationId,
      otp: otp,
    );

    return result.fold(
      (failure) => Left(failure),
      (credential) async => _handleSignInCredential(credential),
    );
  }

  // ─── Google Sign-In ───────────────────────────────────────────────

  @override
  Future<Either<AuthFailure, UserEntity>> signInWithGoogle() async {
    AppLogger.info('AuthRepository: signing in with Google', tag: _tag);
    final result = await _authService.signInWithGoogle();

    return result.fold(
      (failure) => Left(failure),
      (credential) async => _handleSignInCredential(credential),
    );
  }

  // ─── Email Authentication ─────────────────────────────────────────

  @override
  Future<Either<AuthFailure, UserEntity>> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    AppLogger.info('AuthRepository: registering with email', tag: _tag);
    final result = await _authService.registerWithEmailAndPassword(
      email: email,
      password: password,
    );

    return result.fold(
      (failure) => Left(failure),
      (credential) async => _handleSignInCredential(credential),
    );
  }

  @override
  Future<Either<AuthFailure, UserEntity>> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    AppLogger.info('AuthRepository: signing in with email', tag: _tag);
    final result = await _authService.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    return result.fold(
      (failure) => Left(failure),
      (credential) async => _handleSignInCredential(credential),
    );
  }

  @override
  Future<Either<AuthFailure, void>> sendPasswordResetEmail(String email) async {
    return _authService.sendPasswordResetEmail(email);
  }

  @override
  Future<Either<AuthFailure, void>> sendEmailVerification() async {
    return _authService.sendEmailVerification();
  }

  // ─── Session ──────────────────────────────────────────────────────

  @override
  Future<UserEntity?> restoreSession() async {
    AppLogger.info('AuthRepository: restoring session', tag: _tag);
    final firebaseUser = await _authService.restoreSession();
    if (firebaseUser == null) return null;
    return _fetchOrCreateUserEntity(firebaseUser);
  }

  @override
  Future<Either<AuthFailure, void>> signOut() async {
    try {
      await _authService.signOut();
      return const Right(null);
    } catch (e, stack) {
      AppLogger.error('AuthRepository: signOut failed',
          tag: _tag, error: e, stackTrace: stack);
      return Left(AuthFailure.unknown());
    }
  }

  @override
  Future<Either<AuthFailure, void>> deleteAccount() async {
    return _authService.deleteAccount();
  }

  // ─── Profile ──────────────────────────────────────────────────────

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    required String uid,
    String? name,
    String? email,
    String? photoUrl,
  }) async {
    AppLogger.info('AuthRepository: updating profile for $uid', tag: _tag);
    try {
      final updateData = <String, dynamic>{
        'updatedAt': FirestoreService.serverTimestamp,
      };
      if (name != null) updateData['name'] = name;
      if (email != null) updateData['email'] = email;
      if (photoUrl != null) {
        updateData['photoUrl'] = photoUrl.isEmpty ? FieldValue.delete() : photoUrl;
      }

      final result = await _firestoreService.updateDocument(
        collection: AppConstants.usersCollection,
        docId: uid,
        fields: updateData,
      );

      return await result.fold(
        (failure) => Left(failure),
        (_) async {
          final userResult = await _fetchUserFromFirestore(uid);
          return userResult ?? Left(FirestoreFailure.notFound());
        },
      );
    } catch (e, stack) {
      AppLogger.error('AuthRepository: updateProfile failed',
          tag: _tag, error: e, stackTrace: stack);
      return Left(FirestoreFailure.unknown());
    }
  }

  // ─── Private Helpers ──────────────────────────────────────────────

  /// Called after any successful Firebase sign-in.
  ///
  /// Checks Firestore for an existing user document.
  /// Creates a new document for first-time users.
  /// Updates lastLogin for returning users.
  Future<Either<AuthFailure, UserEntity>> _handleSignInCredential(
    UserCredential credential,
  ) async {
    final firebaseUser = credential.user;
    if (firebaseUser == null) {
      AppLogger.error('Credential has no user after sign-in.', tag: _tag);
      return Left(AuthFailure.unknown());
    }

    try {
      final userEntity = await _fetchOrCreateUserEntity(firebaseUser);
      if (userEntity == null) {
        return Left(AuthFailure.unknown());
      }

      // Check if user is blocked
      if (userEntity.isBlocked) {
        await _authService.signOut();
        return Left(AuthFailure.userDisabled());
      }

      return Right(userEntity);
    } catch (e, stack) {
      AppLogger.error('_handleSignInCredential failed',
          tag: _tag, error: e, stackTrace: stack);
      return Left(AuthFailure.unknown());
    }
  }

  /// Fetch user from Firestore; create document if first-time user.
  Future<UserEntity?> _fetchOrCreateUserEntity(User firebaseUser) async {
    try {
      final docResult = await _firestoreService.getDocument(
        collection: AppConstants.usersCollection,
        docId: firebaseUser.uid,
      );

      return await docResult.fold(
        (failure) {
          AppLogger.error('Failed to fetch user doc: ${failure.message}',
              tag: _tag);
          return null;
        },
        (data) async {
          if (data != null) {
            // Returning user — update lastLogin
            await _firestoreService.updateDocument(
              collection: AppConstants.usersCollection,
              docId: firebaseUser.uid,
              fields: UserModel.lastLoginUpdate(),
            );
            return UserModel.fromMap(firebaseUser.uid, data).toEntity().copyWith(
                  isEmailVerified: firebaseUser.emailVerified,
                );
          } else {
            // First-time user — create document
            return _createNewUserDocument(firebaseUser);
          }
        },
      );
    } catch (e, stack) {
      AppLogger.error('_fetchOrCreateUserEntity failed',
          tag: _tag, error: e, stackTrace: stack);
      return null;
    }
  }

  /// Create a new Firestore user document for first-time sign-up.
  Future<UserEntity?> _createNewUserDocument(User firebaseUser) async {
    AppLogger.info('Creating new user doc for: ${firebaseUser.uid}',
        tag: _tag);
    final newUser = UserModel.newUser(
      uid: firebaseUser.uid,
      phone: firebaseUser.phoneNumber,
      email: firebaseUser.email,
      name: firebaseUser.displayName,
      photoUrl: firebaseUser.photoURL,
    );

    final result = await _firestoreService.setDocument(
      collection: AppConstants.usersCollection,
      docId: firebaseUser.uid,
      data: newUser.toNewUserFirestore(),
    );

    return result.fold(
      (failure) {
        AppLogger.error('Failed to create user doc: ${failure.message}',
            tag: _tag);
        return null;
      },
      (_) {
        AppLogger.info('New user doc created: ${firebaseUser.uid}', tag: _tag);
        return newUser.toEntity().copyWith(
              isEmailVerified: firebaseUser.emailVerified,
            );
      },
    );
  }

  /// Fetch user and return as Either (used after profile update).
  Future<Either<Failure, UserEntity>?> _fetchUserFromFirestore(
      String uid) async {
    final result = await _firestoreService.getDocument(
      collection: AppConstants.usersCollection,
      docId: uid,
    );

    return result.fold(
      (failure) => Left(failure),
      (data) {
        if (data == null) return Left(FirestoreFailure.notFound());
        return Right(UserModel.fromMap(uid, data).toEntity());
      },
    );
  }
}
