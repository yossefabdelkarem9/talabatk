import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/use_case.dart';
import '../../repositories/storage_repository.dart';

class DeleteProfilePictureUseCase implements UseCase<void, String> {
  const DeleteProfilePictureUseCase(this._repository);

  final StorageRepository _repository;

  @override
  Future<Either<Failure, void>> call(String uid) async {
    return _repository.deleteProfilePicture(uid);
  }
}
