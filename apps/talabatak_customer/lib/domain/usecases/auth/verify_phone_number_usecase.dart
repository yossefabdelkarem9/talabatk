import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/use_case.dart';
import '../../repositories/auth_repository.dart';

/// Params for [VerifyPhoneNumberUseCase].
final class VerifyPhoneNumberParams extends Equatable {
  const VerifyPhoneNumberParams({required this.phoneNumber});

  /// Phone number in E.164 format (e.g., +201XXXXXXXXX)
  final String phoneNumber;

  @override
  List<Object?> get props => [phoneNumber];
}

/// Send an OTP SMS to the given phone number.
///
/// Returns the [verificationId] string (Right) needed for OTP confirmation,
/// or an [AuthFailure] (Left) on failure.
class VerifyPhoneNumberUseCase
    implements UseCase<String, VerifyPhoneNumberParams> {
  const VerifyPhoneNumberUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, String>> call(
      VerifyPhoneNumberParams params) async {
    return _repository.verifyPhoneNumber(params.phoneNumber);
  }
}
