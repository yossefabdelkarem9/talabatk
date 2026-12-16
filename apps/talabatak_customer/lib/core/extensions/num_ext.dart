import 'package:intl/intl.dart';

/// Extension methods on [num], [int], [double] for Talabatak.
extension NumExtension on num {
  /// Format as Egyptian Pound currency: "١٠٠.٠٠ ج.م"
  String get toEgyptianCurrency {
    final formatter = NumberFormat.currency(
      locale: 'ar_EG',
      symbol: 'ج.م',
      decimalDigits: 2,
    );
    return formatter.format(this);
  }

  /// Format as currency without symbol
  String get toFormattedNumber {
    final formatter = NumberFormat('#,##0.00', 'ar_EG');
    return formatter.format(this);
  }

  /// Convert meters to kilometers string
  String get metersToKm {
    if (this < 1000) return '${toStringAsFixed(0)} م';
    final km = this / 1000;
    return '${km.toStringAsFixed(1)} كم';
  }

  /// Clamp between [min] and [max]
  num clampBetween(num min, num max) => clamp(min, max);

  /// True if value is between [min] and [max] inclusive
  bool isBetween(num min, num max) => this >= min && this <= max;
}

extension IntExtension on int {
  /// Format seconds as MM:SS countdown
  String get toCountdown {
    final minutes = this ~/ 60;
    final seconds = this % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Arabic ordinal (for step indicators)
  String get toArabicOrdinal {
    switch (this) {
      case 1:
        return 'الأول';
      case 2:
        return 'الثاني';
      case 3:
        return 'الثالث';
      case 4:
        return 'الرابع';
      case 5:
        return 'الخامس';
      default:
        return 'رقم $this';
    }
  }
}
