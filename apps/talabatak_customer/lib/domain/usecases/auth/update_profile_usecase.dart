import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/use_case.dart';
import '../../../domain/entities/user_entity.dart';
import '../../repositories/auth_repository.dart';

/// Params for [UpdateProfileUseCase].
final class UpdateProfileParams extends Equatable {
  const UpdateProfileParams({
    required this.uid,
    this.name,
    this.email,
    this.photoUrl,
  });

  final String uid;
  final String? name;
  final String? email;
  final String? photoUrl;

  @override
  List<Object?> get props => [uid, name, email, photoUrl];
}

/// Update the authenticated user's profile fields.
///
/// Persists changes to Firestore and returns the updated [UserEntity].
class UpdateProfileUseCase implements UseCase<UserEntity, UpdateProfileParams> {
  const UpdateProfileUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, UserEntity>> call(UpdateProfileParams params) async {
    return _repository.updateProfile(
      uid: params.uid,
      name: params.name,
      email: params.email,
      photoUrl: params.photoUrl,
    );
  }
}
