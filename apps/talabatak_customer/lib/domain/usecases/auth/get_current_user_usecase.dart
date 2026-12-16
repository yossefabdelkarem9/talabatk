import '../../../core/usecases/use_case.dart';
import '../../../domain/entities/user_entity.dart';
import '../../repositories/auth_repository.dart';

/// Synchronously retrieve the currently cached [UserEntity].
///
/// Returns [null] if no user is authenticated.
/// This is non-async and uses the in-memory Firebase Auth cache.
/// For a real-time stream, use [StreamAuthStateUseCase] instead.
class GetCurrentUserUseCase {
  const GetCurrentUserUseCase(this._repository);

  final AuthRepository _repository;

  UserEntity? call() => _repository.currentUser;
}

/// Restore the session from Firebase Auth's persistent cache.
///
/// Returns [null] if no valid session exists.
/// Performs a token reload to ensure freshness and detect blocked accounts.
class RestoreSessionUseCase {
  const RestoreSessionUseCase(this._repository);

  final AuthRepository _repository;

  Future<UserEntity?> call() => _repository.restoreSession();
}

/// Real-time stream of the authenticated [UserEntity].
///
/// Emits the current user whenever auth state changes (sign-in, sign-out,
/// token refresh). Emits null when unauthenticated.
class StreamAuthStateUseCase implements StreamUseCase<UserEntity?, NoParams> {
  const StreamAuthStateUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Stream<UserEntity?> call(NoParams params) =>
      _repository.authStateChanges;
}
