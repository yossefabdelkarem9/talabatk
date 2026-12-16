import 'package:flutter/foundation.dart';
import '../../domain/usecases/storage/upload_profile_picture_usecase.dart';
import '../../domain/usecases/storage/delete_profile_picture_usecase.dart';
import '../../domain/usecases/storage/pick_image_usecase.dart';
import 'auth_provider.dart';
import 'profile_state.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider({
    required PickImageUseCase pickImage,
    required UploadProfilePictureUseCase uploadProfilePicture,
    required DeleteProfilePictureUseCase deleteProfilePicture,
  })  : _pickImage = pickImage,
        _uploadProfilePicture = uploadProfilePicture,
        _deleteProfilePicture = deleteProfilePicture;

  final PickImageUseCase _pickImage;
  final UploadProfilePictureUseCase _uploadProfilePicture;
  final DeleteProfilePictureUseCase _deleteProfilePicture;

  ProfileState _state = const ProfileInitial();
  ProfileState get state => _state;

  void _emit(ProfileState state) {
    _state = state;
    notifyListeners();
  }

  void resetState() {
    if (_state is! ProfileInitial) {
      _emit(const ProfileInitial());
    }
  }

  /// Update user profile details (delegates to AuthProvider)
  Future<bool> updateProfileDetails(AuthProvider auth, {String? name, String? email}) async {
    _emit(const ProfileLoading());
    final success = await auth.updateProfile(name: name, email: email);
    if (success) {
      _emit(const ProfileSuccess(message: 'تم تحديث الملف الشخصي بنجاح'));
      return true;
    } else {
      _emit(const ProfileError(message: 'فشل تحديث الملف الشخصي'));
      return false;
    }
  }

  /// Upload and set a new profile picture
  Future<bool> updateProfilePicture(AuthProvider auth, ImageSourceType source) async {
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      _emit(const ProfileError(message: 'يجب تسجيل الدخول أولاً'));
      return false;
    }

    _emit(const ProfileLoading());

    // 1. Pick Image
    final pickResult = await _pickImage(source);
    if (pickResult.isLeft()) {
      final failure = pickResult.fold((l) => l, (r) => throw Exception());
      if (failure.code == 'no-image-selected' || failure.code == 'no-image-captured') {
        _emit(const ProfileInitial()); // user cancelled
        return false;
      }
      _emit(ProfileError(message: failure.message));
      return false;
    }
    
    final imageFile = pickResult.getOrElse(() => throw Exception());

    // 2. Upload Image
    final uploadResult = await _uploadProfilePicture(
      UploadProfilePictureParams(
        uid: uid,
        imageFile: imageFile,
        onProgress: (progress) {
          _emit(ProfileLoading(progress: progress));
        },
      ),
    );

    return uploadResult.fold(
      (failure) {
        _emit(ProfileError(message: failure.message));
        return false;
      },
      (photoUrl) async {
        // 3. Update Firestore via AuthProvider
        final success = await auth.updateProfile(photoUrl: photoUrl);
        if (success) {
          _emit(const ProfileSuccess(message: 'تم تحديث الصورة بنجاح'));
          return true;
        } else {
          _emit(const ProfileError(message: 'فشل تحديث بيانات الصورة'));
          return false;
        }
      },
    );
  }

  /// Remove profile picture
  Future<bool> removeProfilePicture(AuthProvider auth) async {
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      _emit(const ProfileError(message: 'يجب تسجيل الدخول أولاً'));
      return false;
    }

    _emit(const ProfileLoading());

    final deleteResult = await _deleteProfilePicture(uid);

    return deleteResult.fold(
      (failure) {
        _emit(ProfileError(message: failure.message));
        return false;
      },
      (_) async {
        // Update Firestore to clear photoUrl
        final success = await auth.updateProfile(photoUrl: ''); // Wait, does empty string remove it? Or null?
        if (success) {
          _emit(const ProfileSuccess(message: 'تم حذف الصورة بنجاح'));
          return true;
        } else {
          _emit(const ProfileError(message: 'فشل تحديث بيانات الصورة'));
          return false;
        }
      },
    );
  }
}
