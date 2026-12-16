import 'package:equatable/equatable.dart';

/// Sealed hierarchy of all possible application failures.
/// Used as the Left side of [Either] in use cases.
sealed class Failure extends Equatable {
  const Failure({required this.message, this.code});

  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

/// Network connectivity or HTTP failures
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'لا يوجد اتصال بالإنترنت. يرجى التحقق من اتصالك.',
    super.code,
  });
}

/// Firebase Authentication failures
class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.code});

  factory AuthFailure.invalidPhone() => const AuthFailure(
        message: 'رقم الهاتف غير صالح. يرجى إدخال رقم صحيح.',
        code: 'invalid-phone-number',
      );

  factory AuthFailure.invalidOtp() => const AuthFailure(
        message: 'رمز التحقق غير صحيح. يرجى المحاولة مجدداً.',
        code: 'invalid-verification-code',
      );

  factory AuthFailure.otpExpired() => const AuthFailure(
        message: 'انتهت صلاحية رمز التحقق. يرجى طلب رمز جديد.',
        code: 'session-expired',
      );

  factory AuthFailure.tooManyRequests() => const AuthFailure(
        message: 'طلبات كثيرة جداً. يرجى الانتظار قبل المحاولة مجدداً.',
        code: 'too-many-requests',
      );

  factory AuthFailure.userDisabled() => const AuthFailure(
        message: 'تم تعطيل هذا الحساب. يرجى التواصل مع الدعم.',
        code: 'user-disabled',
      );

  factory AuthFailure.googleSignInCancelled() => const AuthFailure(
        message: 'تم إلغاء تسجيل الدخول بحساب Google.',
        code: 'google-sign-in-cancelled',
      );

  factory AuthFailure.googleSignInFailed() => const AuthFailure(
        message: 'فشل تسجيل الدخول بحساب Google. يرجى المحاولة مجدداً.',
        code: 'google-sign-in-failed',
      );

  factory AuthFailure.userNotFound() => const AuthFailure(
        message: 'لم يتم العثور على المستخدم.',
        code: 'user-not-found',
      );

  factory AuthFailure.unknown() => const AuthFailure(
        message: 'حدث خطأ في المصادقة. يرجى المحاولة مجدداً.',
        code: 'unknown',
      );
}

/// Firestore read/write failures
class FirestoreFailure extends Failure {
  const FirestoreFailure({required super.message, super.code});

  factory FirestoreFailure.notFound() => const FirestoreFailure(
        message: 'البيانات المطلوبة غير موجودة.',
        code: 'not-found',
      );

  factory FirestoreFailure.permissionDenied() => const FirestoreFailure(
        message: 'ليس لديك صلاحية للوصول إلى هذه البيانات.',
        code: 'permission-denied',
      );

  factory FirestoreFailure.unavailable() => const FirestoreFailure(
        message: 'الخدمة غير متاحة حالياً. يرجى المحاولة لاحقاً.',
        code: 'unavailable',
      );

  factory FirestoreFailure.unknown() => const FirestoreFailure(
        message: 'حدث خطأ في قاعدة البيانات. يرجى المحاولة مجدداً.',
        code: 'unknown',
      );
}

/// Input validation failures
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code});
}

/// Device permission failures (location, camera, etc.)
class PermissionFailure extends Failure {
  const PermissionFailure({
    super.message = 'الإذن مرفوض. يرجى السماح بالوصول من إعدادات الهاتف.',
    super.code,
  });

  factory PermissionFailure.location() => const PermissionFailure(
        message:
            'الوصول إلى الموقع مرفوض. يرجى تفعيله من إعدادات التطبيق.',
        code: 'location-denied',
      );

  factory PermissionFailure.locationPermanentlyDenied() =>
      const PermissionFailure(
        message:
            'تم رفض الوصول إلى الموقع بشكل دائم. يرجى الذهاب إلى الإعدادات وتفعيله.',
        code: 'location-permanently-denied',
      );

  factory PermissionFailure.camera() => const PermissionFailure(
        message: 'الوصول إلى الكاميرا مرفوض.',
        code: 'camera-denied',
      );

  factory PermissionFailure.storage() => const PermissionFailure(
        message: 'الوصول إلى المعرض مرفوض.',
        code: 'storage-denied',
      );
}

/// Firebase Storage failures
class StorageFailure extends Failure {
  const StorageFailure({required super.message, super.code});

  factory StorageFailure.uploadFailed() => const StorageFailure(
        message: 'فشل رفع الملف. يرجى المحاولة مجدداً.',
        code: 'upload-failed',
      );

  factory StorageFailure.fileTooLarge() => const StorageFailure(
        message: 'حجم الملف كبير جداً. الحد الأقصى 5 ميغابايت.',
        code: 'file-too-large',
      );
}

/// Local Cache / SharedPreferences failures
class CacheFailure extends Failure {
  const CacheFailure({required super.message, super.code});

  factory CacheFailure.readError() => const CacheFailure(
        message: 'فشل قراءة البيانات المخزنة محلياً.',
        code: 'cache-read-error',
      );

  factory CacheFailure.writeError() => const CacheFailure(
        message: 'فشل حفظ البيانات محلياً.',
        code: 'cache-write-error',
      );
}
