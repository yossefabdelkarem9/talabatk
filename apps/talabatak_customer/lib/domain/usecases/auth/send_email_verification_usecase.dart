import 'package:dartz/dartz.dart';
import '../../repositories/auth_repository.dart';
import '../../../core/errors/failures.dart';

class SendEmailVerificationUseCase {
  SendEmailVerificationUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<AuthFailure, void>> call() {
    return _repository.sendEmailVerification();
  }
}
