import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/use_case.dart';
import '../../repositories/storage_repository.dart';

class UploadProfilePictureParams {
  const UploadProfilePictureParams({
    required this.uid,
    required this.imageFile,
    this.onProgress,
  });

  final String uid;
  final XFile imageFile;
  final void Function(double)? onProgress;
}

class UploadProfilePictureUseCase implements UseCase<String, UploadProfilePictureParams> {
  const UploadProfilePictureUseCase(this._repository);

  final StorageRepository _repository;

  @override
  Future<Either<Failure, String>> call(UploadProfilePictureParams params) async {
    return _repository.uploadProfilePicture(
      uid: params.uid,
      imageFile: params.imageFile,
      onProgress: params.onProgress,
    );
  }
}
