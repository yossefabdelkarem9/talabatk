import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/use_case.dart';
import '../../../domain/entities/user_entity.dart';
import '../../repositories/auth_repository.dart';

/// Sign in with Google OAuth.
///
/// Shows the system Google account picker, exchanges tokens with Firebase,
/// creates or updates the Firestore user document, and returns
/// the authenticated [UserEntity] (Right) on success.
class SignInWithGoogleUseCase implements UseCase<UserEntity, NoParams> {
  const SignInWithGoogleUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, UserEntity>> call(NoParams params) async {
    return _repository.signInWithGoogle();
  }
}
