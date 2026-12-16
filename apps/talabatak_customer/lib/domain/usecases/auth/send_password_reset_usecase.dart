import 'package:dartz/dartz.dart';
import '../../repositories/auth_repository.dart';
import '../../../core/errors/failures.dart';

class SendPasswordResetUseCase {
  SendPasswordResetUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<AuthFailure, void>> call(String email) {
    return _repository.sendPasswordResetEmail(email);
  }
}
