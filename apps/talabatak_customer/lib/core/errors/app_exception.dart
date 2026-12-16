/// Custom application exception carrying a user-facing message
/// and optional stack trace for logging.
class AppException implements Exception {
  const AppException({
    required this.message,
    this.code,
    this.stackTrace,
  });

  final String message;
  final String? code;
  final StackTrace? stackTrace;

  @override
  String toString() =>
      'AppException(code: $code, message: $message)';
}
