import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/errors/failures.dart';

abstract interface class StorageRepository {
  Future<Either<Failure, XFile>> pickImageFromGallery();
  Future<Either<Failure, XFile>> pickImageFromCamera();
  Future<Either<Failure, String>> uploadProfilePicture({
    required String uid,
    required XFile imageFile,
    void Function(double)? onProgress,
  });
  Future<Either<Failure, void>> deleteProfilePicture(String uid);
}
