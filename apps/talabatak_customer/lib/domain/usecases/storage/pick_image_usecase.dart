import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/use_case.dart';
import '../../repositories/storage_repository.dart';

enum ImageSourceType { gallery, camera }

class PickImageUseCase implements UseCase<XFile, ImageSourceType> {
  const PickImageUseCase(this._repository);

  final StorageRepository _repository;

  @override
  Future<Either<Failure, XFile>> call(ImageSourceType source) async {
    if (source == ImageSourceType.gallery) {
      return _repository.pickImageFromGallery();
    } else {
      return _repository.pickImageFromCamera();
    }
  }
}
