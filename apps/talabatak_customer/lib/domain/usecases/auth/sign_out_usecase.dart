import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/use_case.dart';
import '../../repositories/auth_repository.dart';

/// Sign out the currently authenticated user.
///
/// Clears the Firebase Auth session and the Google Sign-In session.
/// Returns [Right(null)] on success or [Left(AuthFailure)] on failure.
class SignOutUseCase implements UseCase<void, NoParams> {
  const SignOutUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return _repository.signOut();
  }
}
