import 'package:flutter/material.dart';

/// Complete Talabatak brand color palette.
/// All colors follow the brand identity: Dark Luxury, Electric Blue, Orange Accents.
class AppColors {
  AppColors._();

  // ─── Primary Brand ───────────────────────────────────────────────
  static const Color electricBlue = Color(0xFF0A84FF);
  static const Color electricBlueDark = Color(0xFF0066CC);
  static const Color electricBlueLight = Color(0xFF4DA6FF);
  static const Color electricBlueGlow = Color(0x330A84FF);

  // ─── Orange Accent ───────────────────────────────────────────────
  static const Color orangeAccent = Color(0xFFFF8A00);
  static const Color orangeAccentDark = Color(0xFFCC6E00);
  static const Color orangeAccentLight = Color(0xFFFFAA4D);
  static const Color orangeAccentGlow = Color(0x33FF8A00);

  // ─── Backgrounds ─────────────────────────────────────────────────
  static const Color background = Color(0xFF050B14);
  static const Color surface = Color(0xFF0D1525);
  static const Color surfaceElevated = Color(0xFF111E32);
  static const Color surfaceHighest = Color(0xFF162236);

  // ─── Deep Navy ───────────────────────────────────────────────────
  static const Color deepNavy = Color(0xFF081120);
  static const Color deepNavyLight = Color(0xFF0D1A2E);

  // ─── Text ────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA7B1C2);
  static const Color textTertiary = Color(0xFF5E6B80);
  static const Color textDisabled = Color(0xFF3A4558);
  static const Color textHint = Color(0xFF4A5568);

  // ─── Status ──────────────────────────────────────────────────────
  static const Color success = Color(0xFF00C853);
  static const Color successLight = Color(0xFF00E676);
  static const Color successBg = Color(0x1A00C853);
  static const Color error = Color(0xFFFF5252);
  static const Color errorLight = Color(0xFFFF8A80);
  static const Color errorBg = Color(0x1AFF5252);
  static const Color warning = Color(0xFFFFAB40);
  static const Color warningBg = Color(0x1AFFAB40);
  static const Color info = Color(0xFF40C4FF);
  static const Color infoBg = Color(0x1A40C4FF);

  // ─── Borders & Dividers ──────────────────────────────────────────
  static const Color border = Color(0xFF1E2D42);
  static const Color borderLight = Color(0xFF253248);
  static const Color borderFocused = Color(0xFF0A84FF);
  static const Color divider = Color(0xFF111E32);

  // ─── Glass Effects ───────────────────────────────────────────────
  static const Color glassBg = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x26FFFFFF);
  static const Color glassBgDark = Color(0x0DFFFFFF);

  // ─── Overlays ────────────────────────────────────────────────────
  static const Color scrimDark = Color(0xCC050B14);
  static const Color scrimLight = Color(0x80050B14);

  // ─── Gradients ───────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [electricBlue, Color(0xFF0066CC)],
  );

  static const LinearGradient orangeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [orangeAccent, Color(0xFFFF6B00)],
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [deepNavy, background],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF081120), Color(0xFF050B14), Color(0xFF081120)],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [surfaceElevated, surface],
  );

  static const LinearGradient blueToOrangeGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [electricBlue, orangeAccent],
  );

  // ─── Shadows ─────────────────────────────────────────────────────
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.4),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: electricBlue.withValues(alpha: 0.04),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get buttonShadow => [
        BoxShadow(
          color: electricBlue.withValues(alpha: 0.4),
          blurRadius: 20,
          offset: const Offset(0, 8),
          spreadRadius: -4,
        ),
      ];

  static List<BoxShadow> get orangeButtonShadow => [
        BoxShadow(
          color: orangeAccent.withValues(alpha: 0.4),
          blurRadius: 20,
          offset: const Offset(0, 8),
          spreadRadius: -4,
        ),
      ];

  static List<BoxShadow> get bottomNavShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.6),
          blurRadius: 32,
          offset: const Offset(0, -8),
        ),
      ];
}
