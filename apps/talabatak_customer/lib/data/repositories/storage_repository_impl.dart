import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/errors/failures.dart';
import '../../domain/repositories/storage_repository.dart';
import '../services/storage_service.dart';

class StorageRepositoryImpl implements StorageRepository {
  const StorageRepositoryImpl(this._storageService);

  final StorageService _storageService;

  @override
  Future<Either<Failure, XFile>> pickImageFromGallery() async {
    return _storageService.pickImageFromGallery();
  }

  @override
  Future<Either<Failure, XFile>> pickImageFromCamera() async {
    return _storageService.pickImageFromCamera();
  }

  @override
  Future<Either<Failure, String>> uploadProfilePicture({
    required String uid,
    required XFile imageFile,
    void Function(double)? onProgress,
  }) async {
    return _storageService.uploadProfilePicture(
      uid: uid,
      imageFile: imageFile,
      onProgress: onProgress,
    );
  }

  @override
  Future<Either<Failure, void>> deleteProfilePicture(String uid) async {
    try {
      await _storageService.deleteProfilePicture(uid);
      return const Right(null);
    } catch (e) {
      return Left(StorageFailure.uploadFailed());
    }
  }
}
