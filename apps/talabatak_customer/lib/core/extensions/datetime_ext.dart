import 'package:intl/intl.dart';

/// Extension methods on [DateTime] for Talabatak.
extension DateTimeExtension on DateTime {
  /// Format as Arabic-friendly date string: "١ يونيو ٢٠٢٦"
  String get toArabicDate {
    final formatter = DateFormat('d MMMM yyyy', 'ar');
    return formatter.format(this);
  }

  /// Format as short date: "01/06/2026"
  String get toShortDate => DateFormat('dd/MM/yyyy').format(this);

  /// Format as time: "11:30 م"
  String get toArabicTime => DateFormat('hh:mm a', 'ar').format(this);

  /// Format as full date-time: "١ يونيو ٢٠٢٦، ١١:٣٠ ص"
  String get toArabicDateTime => DateFormat('d MMMM yyyy، hh:mm a', 'ar').format(this);

  /// Relative time (e.g., "منذ 5 دقائق", "أمس")
  String get toRelativeArabic {
    final now = DateTime.now();
    final diff = now.difference(this);

    if (diff.inSeconds < 60) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays == 1) return 'أمس';
    if (diff.inDays < 7) return 'منذ ${diff.inDays} أيام';
    return toShortDate;
  }

  /// Check if the date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Check if the date is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Start of day (midnight)
  DateTime get startOfDay => DateTime(year, month, day);

  /// End of day (23:59:59.999)
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  /// Convert to Firestore-compatible Timestamp value (milliseconds)
  int get toMilliseconds => millisecondsSinceEpoch;
}

/// Extension methods on nullable [DateTime]
extension NullableDateTimeExtension on DateTime? {
  String get orNever => this == null ? 'غير محدد' : this!.toArabicDate;
}
