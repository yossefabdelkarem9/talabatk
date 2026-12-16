import 'package:dartz/dartz.dart';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/errors/failures.dart';
import '../../core/logger/app_logger.dart';
import '../../core/constants/app_constants.dart';

/// Manages Firebase Storage operations.
///
/// All image APIs return [XFile]-based results (platform-agnostic).
/// Upload uses [putData(Uint8List)] on web and [putFile] on mobile
/// for maximum cross-platform compatibility.
class StorageService {
  StorageService({FirebaseStorage? storage, ImagePicker? imagePicker})
      : _storage = storage ?? FirebaseStorage.instance,
        _imagePicker = imagePicker ?? ImagePicker();

  final FirebaseStorage _storage;
  final ImagePicker _imagePicker;

  static const String _tag = 'StorageService';

  // ─── Image Picker ─────────────────────────────────────────────────

  /// Pick an image from the gallery.
  /// Returns [XFile] — works on Android, iOS, and Web.
  Future<Either<StorageFailure, XFile>> pickImageFromGallery() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: AppConstants.imageQuality,
        maxWidth: 800,
        maxHeight: 800,
      );
      if (picked == null) {
        return Left(StorageFailure(
          message: 'لم يتم اختيار صورة',
          code: 'no-image-selected',
        ));
      }
      await _validateXFileSize(picked);
      return Right(picked);
    } catch (e, stack) {
      if (e is StorageFailure) return Left(e);
      AppLogger.error('pickImageFromGallery failed',
          tag: _tag, error: e, stackTrace: stack);
      return Left(StorageFailure.uploadFailed());
    }
  }

  /// Capture an image using the device camera.
  /// Returns [XFile] — works on Android and iOS (not available on Web).
  Future<Either<StorageFailure, XFile>> pickImageFromCamera() async {
    if (kIsWeb) {
      return Left(StorageFailure(
        message: 'الكاميرا غير متاحة على الويب',
        code: 'camera-not-available-web',
      ));
    }
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: AppConstants.imageQuality,
        maxWidth: 800,
        maxHeight: 800,
      );
      if (picked == null) {
        return Left(StorageFailure(
          message: 'لم يتم التقاط صورة',
          code: 'no-image-captured',
        ));
      }
      await _validateXFileSize(picked);
      return Right(picked);
    } catch (e, stack) {
      if (e is StorageFailure) return Left(e);
      AppLogger.error('pickImageFromCamera failed',
          tag: _tag, error: e, stackTrace: stack);
      return Left(StorageFailure.uploadFailed());
    }
  }

  // ─── Upload ───────────────────────────────────────────────────────

  /// Upload a profile picture from [XFile] (cross-platform).
  ///
  /// Uses [putData(Uint8List)] — works on both web and mobile.
  /// Returns the public download URL on success.
  Future<Either<StorageFailure, String>> uploadProfilePicture({
    required String uid,
    required XFile imageFile,
    void Function(double progress)? onProgress,
  }) async {
    AppLogger.info('Uploading profile picture for: $uid', tag: _tag);
    try {
      final ref = _storage
          .ref()
          .child(AppConstants.profilePicturesStoragePath)
          .child(uid)
          .child('profile.jpg');

      final bytes = await imageFile.readAsBytes();

      final uploadTask = ref.putData(
        bytes,
        SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {'uid': uid},
        ),
      );

      if (onProgress != null) {
        uploadTask.snapshotEvents.listen((snapshot) {
          final progress =
              snapshot.bytesTransferred / snapshot.totalBytes;
          onProgress(progress.clamp(0.0, 1.0));
        });
      }

      await uploadTask;
      final downloadUrl = await ref.getDownloadURL();
      AppLogger.info('Profile picture uploaded. URL: $downloadUrl', tag: _tag);
      return Right(downloadUrl);
    } on FirebaseException catch (e, stack) {
      AppLogger.error('uploadProfilePicture Firebase error: ${e.code}',
          tag: _tag, error: e, stackTrace: stack);
      return Left(StorageFailure.uploadFailed());
    } catch (e, stack) {
      AppLogger.error('uploadProfilePicture failed',
          tag: _tag, error: e, stackTrace: stack);
      return Left(StorageFailure.uploadFailed());
    }
  }

  // ─── Delete ───────────────────────────────────────────────────────

  Future<Either<StorageFailure, void>> deleteFile(String path) async {
    AppLogger.info('Deleting storage file: $path', tag: _tag);
    try {
      await _storage.ref(path).delete();
      return const Right(null);
    } on FirebaseException catch (e, stack) {
      if (e.code == 'object-not-found') return const Right(null);
      AppLogger.error('deleteFile failed: $path',
          tag: _tag, error: e, stackTrace: stack);
      return Left(StorageFailure.uploadFailed());
    } catch (e, stack) {
      AppLogger.error('deleteFile unexpected error',
          tag: _tag, error: e, stackTrace: stack);
      return Left(StorageFailure.uploadFailed());
    }
  }

  Future<void> deleteProfilePicture(String uid) async {
    final path =
        '${AppConstants.profilePicturesStoragePath}/$uid/profile.jpg';
    await deleteFile(path);
  }

  // ─── Validation ───────────────────────────────────────────────────

  Future<void> _validateXFileSize(XFile file) async {
    final bytes = await file.readAsBytes();
    final sizeInMB = bytes.length / (1024 * 1024);
    if (sizeInMB > AppConstants.maxImageSizeMB) {
      AppLogger.warning(
          'File too large: ${sizeInMB.toStringAsFixed(2)} MB', tag: _tag);
      throw StorageFailure.fileTooLarge();
    }
  }

  // ─── Download URL ─────────────────────────────────────────────────

  Future<Either<StorageFailure, String>> getDownloadUrl(String path) async {
    try {
      final url = await _storage.ref(path).getDownloadURL();
      return Right(url);
    } on FirebaseException catch (e, stack) {
      AppLogger.error('getDownloadUrl failed: $path',
          tag: _tag, error: e, stackTrace: stack);
      return Left(StorageFailure.uploadFailed());
    }
  }
}
