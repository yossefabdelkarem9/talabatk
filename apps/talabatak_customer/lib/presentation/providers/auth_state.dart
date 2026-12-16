import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';
import '../../core/errors/failures.dart';

/// Sealed state hierarchy for the authentication flow.
///
/// The [AuthProvider] transitions between these states as the user
/// moves through: initial check → loading → authenticated/unauthenticated
/// → OTP sent → error.
sealed class AuthState extends Equatable {
  const AuthState();
}

/// App has just launched; session check has not started yet.
final class AuthInitial extends AuthState {
  const AuthInitial();

  @override
  List<Object?> get props => [];
}

/// An async auth operation is in progress (sending OTP, verifying, signing in).
final class AuthLoading extends AuthState {
  const AuthLoading();

  @override
  List<Object?> get props => [];
}

/// OTP has been sent; waiting for the user to enter the code.
final class AuthOtpSent extends AuthState {
  const AuthOtpSent({
    required this.verificationId,
    required this.phoneNumber,
  });

  final String verificationId;
  final String phoneNumber;

  @override
  List<Object?> get props => [verificationId, phoneNumber];
}

/// A user is authenticated and their [UserEntity] is available.
final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({required this.user});

  final UserEntity user;

  /// Convenience: true if the user needs to complete their profile.
  bool get needsProfileCompletion => !user.isProfileComplete;

  @override
  List<Object?> get props => [user];
}

/// No user is authenticated (signed out or first launch with no session).
final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();

  @override
  List<Object?> get props => [];
}

/// An auth operation failed. The [failure] carries the user-facing Arabic message.
final class AuthError extends AuthState {
  const AuthError({required this.failure});

  final Failure failure;

  /// Convenience getter for the Arabic error message.
  String get message => failure.message;

  @override
  List<Object?> get props => [failure];
}
