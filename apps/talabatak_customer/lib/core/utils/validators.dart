import '../constants/app_constants.dart';

/// Centralized input validation logic.
/// All validators return a [String] error message (Arabic) or null if valid.
class AppValidators {
  AppValidators._();

  /// Validate Egyptian phone number
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'رقم الهاتف مطلوب';
    }
    final cleaned = value.trim().replaceAll(RegExp(r'[\s\-\(\)+]'), '');
    // Accept: 01XXXXXXXXX (11 digits) or preceded by 20 or +20
    final normalized = cleaned.startsWith('20')
        ? '0${cleaned.substring(2)}'
        : cleaned.startsWith('0')
            ? cleaned
            : '0$cleaned';
    if (!RegExp(r'^01[0-2,5][0-9]{8}$').hasMatch(normalized)) {
      return 'رقم الهاتف غير صالح';
    }
    return null;
  }

  /// Validate OTP code
  static String? otp(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'رمز التحقق مطلوب';
    }
    if (value.trim().length != AppConstants.otpLength) {
      return 'يجب أن يكون الرمز ${AppConstants.otpLength} أرقام';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(value.trim())) {
      return 'رمز التحقق يجب أن يحتوي على أرقام فقط';
    }
    return null;
  }

  /// Validate full name (Arabic or English)
  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'الاسم مطلوب';
    }
    final trimmed = value.trim();
    if (trimmed.length < AppConstants.minNameLength) {
      return 'الاسم يجب أن يكون حرفين على الأقل';
    }
    if (trimmed.length > AppConstants.maxNameLength) {
      return 'الاسم طويل جداً (الحد الأقصى ${AppConstants.maxNameLength} حرفاً)';
    }
    // Accept Arabic, English, and spaces only
    if (!RegExp(r'^[\u0600-\u06FFa-zA-Z\s]+$').hasMatch(trimmed)) {
      return 'الاسم يجب أن يحتوي على حروف فقط';
    }
    return null;
  }

  /// Validate email address (optional field)
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return null; // email is optional
    if (!RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$')
        .hasMatch(value.trim())) {
      return 'البريد الإلكتروني غير صالح';
    }
    return null;
  }

  /// Validate required email
  static String? emailRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'البريد الإلكتروني مطلوب';
    }
    return email(value);
  }

  /// Validate address label
  static String? addressLabel(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'تسمية العنوان مطلوبة';
    }
    if (value.trim().length > 30) {
      return 'التسمية طويلة جداً';
    }
    return null;
  }

  /// Validate address detail line
  static String? addressLine(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'العنوان التفصيلي مطلوب';
    }
    if (value.trim().length < 5) {
      return 'العنوان قصير جداً';
    }
    if (value.trim().length > 200) {
      return 'العنوان طويل جداً';
    }
    return null;
  }

  /// Generic required field validator
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null ? '$fieldName مطلوب' : 'هذا الحقل مطلوب';
    }
    return null;
  }

  /// Validate that value is not null (for dropdowns, pickers, etc.)
  static String? notNull<T>(T? value, {String message = 'هذا الحقل مطلوب'}) {
    if (value == null) return message;
    return null;
  }
}
