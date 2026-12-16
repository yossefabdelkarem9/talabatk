import 'package:dartz/dartz.dart';
import '../../entities/user_entity.dart';
import '../../repositories/auth_repository.dart';
import '../../../core/errors/failures.dart';

class RegisterWithEmailUseCase {
  RegisterWithEmailUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<AuthFailure, UserEntity>> call({
    required String email,
    required String password,
  }) {
    return _repository.registerWithEmailAndPassword(
      email: email,
      password: password,
    );
  }
}
