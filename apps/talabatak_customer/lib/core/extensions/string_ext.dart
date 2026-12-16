/// Extension methods on [String] for common transformations used in Talabatak.
extension StringExtension on String {
  /// True if the string is not empty after trimming
  bool get isNotBlank => trim().isNotEmpty;

  /// True if the string is empty or only whitespace
  bool get isBlank => trim().isEmpty;

  /// Validates Egyptian phone number format
  bool get isValidEgyptianPhone {
    final cleaned = replaceAll(RegExp(r'[\s\-\(\)]'), '');
    // Accepts: 01XXXXXXXXX or +201XXXXXXXXX or 201XXXXXXXXX
    return RegExp(r'^(\+?20)?0?1[0-2,5]{1}[0-9]{8}$').hasMatch(cleaned);
  }

  /// Validates a general international phone number
  bool get isValidPhone =>
      RegExp(r'^\+?[1-9]\d{7,14}$').hasMatch(replaceAll(' ', ''));

  /// Validates an email address
  bool get isValidEmail =>
      RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$')
          .hasMatch(this);

  /// Capitalize the first letter of each word
  String get toTitleCase => split(' ')
      .map((word) =>
          word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
      .join(' ');

  /// Remove leading and trailing whitespace from each line
  String get cleanWhitespace =>
      split('\n').map((line) => line.trim()).join('\n').trim();

  /// Check if string contains Arabic characters
  bool get containsArabic => RegExp(r'[\u0600-\u06FF]').hasMatch(this);

  /// Truncate string to [maxLength] with ellipsis
  String truncate(int maxLength) =>
      length > maxLength ? '${substring(0, maxLength)}...' : this;

  /// Format phone for display (Egyptian): 0123 456 7890
  String get formatEgyptianPhone {
    final cleaned = replaceAll(RegExp(r'\D'), '');
    if (cleaned.length == 11 && cleaned.startsWith('0')) {
      return '${cleaned.substring(0, 4)} ${cleaned.substring(4, 7)} ${cleaned.substring(7)}';
    }
    return this;
  }

  /// Convert international format to local Egyptian
  String get toLocalEgyptianPhone {
    if (startsWith('+20')) return '0${substring(3)}';
    if (startsWith('20')) return '0${substring(2)}';
    return this;
  }

  /// Convert to E.164 format for Firebase Phone Auth
  String get toE164Phone {
    final cleaned = replaceAll(RegExp(r'\D'), '');
    if (cleaned.startsWith('0')) return '+20${cleaned.substring(1)}';
    if (cleaned.startsWith('20')) return '+$cleaned';
    if (cleaned.startsWith('1')) return '+20$cleaned';
    return '+$cleaned';
  }
}

/// Extension methods on nullable [String]
extension NullableStringExtension on String? {
  bool get isNullOrEmpty => this == null || this!.isEmpty;
  bool get isNullOrBlank => this == null || this!.trim().isEmpty;
  String get orEmpty => this ?? '';
}
