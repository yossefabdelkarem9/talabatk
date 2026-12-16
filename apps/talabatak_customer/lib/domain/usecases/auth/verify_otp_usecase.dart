import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/use_case.dart';
import '../../../domain/entities/user_entity.dart';
import '../../repositories/auth_repository.dart';

/// Params for [VerifyOtpUseCase].
final class VerifyOtpParams extends Equatable {
  const VerifyOtpParams({
    required this.verificationId,
    required this.otp,
  });

  final String verificationId;
  final String otp;

  @override
  List<Object?> get props => [verificationId, otp];
}

/// Confirm the OTP entered by the user and sign them in.
///
/// Returns the authenticated [UserEntity] (Right) on success,
/// or an [AuthFailure] (Left) on failure.
class VerifyOtpUseCase implements UseCase<UserEntity, VerifyOtpParams> {
  const VerifyOtpUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, UserEntity>> call(VerifyOtpParams params) async {
    return _repository.verifyOtp(
      verificationId: params.verificationId,
      otp: params.otp,
    );
  }
}
