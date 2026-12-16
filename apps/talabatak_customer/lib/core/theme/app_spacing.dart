import 'package:flutter/material.dart';
import 'app_colors.dart';

/// 8pt spacing grid system for consistent layouts.
class AppSpacing {
  AppSpacing._();

  // Base unit: 4px
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 40.0;
  static const double huge = 48.0;
  static const double massive = 64.0;
  static const double epic = 80.0;

  // Border Radii
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 20.0;
  static const double radiusXxl = 24.0;
  static const double radiusFull = 999.0;

  // Icon sizes
  static const double iconXs = 16.0;
  static const double iconSm = 20.0;
  static const double iconMd = 24.0;
  static const double iconLg = 28.0;
  static const double iconXl = 32.0;
  static const double iconXxl = 40.0;
  static const double iconHuge = 48.0;

  // Standard paddings
  static const EdgeInsets pagePadding =
      EdgeInsets.symmetric(horizontal: md, vertical: md);
  static const EdgeInsets pageHorizontalPadding =
      EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets cardPadding = EdgeInsets.all(md);
  static const EdgeInsets cardPaddingLg = EdgeInsets.all(xl);
  static const EdgeInsets buttonPadding =
      EdgeInsets.symmetric(horizontal: xl, vertical: md);
  static const EdgeInsets inputPadding =
      EdgeInsets.symmetric(horizontal: md, vertical: sm);
  static const EdgeInsets chipPadding =
      EdgeInsets.symmetric(horizontal: sm, vertical: xxs);

  // Specific layout dimensions
  static const double appBarHeight = 60.0;
  static const double bottomNavHeight = 72.0;
  static const double buttonHeight = 56.0;
  static const double buttonHeightSm = 44.0;
  static const double inputHeight = 56.0;
  static const double avatarSm = 32.0;
  static const double avatarMd = 48.0;
  static const double avatarLg = 64.0;
  static const double avatarXl = 96.0;
  static const double avatarXxl = 120.0;
  static const double cardElevation = 0.0;
  static const double logoHeight = 80.0;
  static const double onboardingImageHeight = 300.0;
  static const double mapPickerHeight = 300.0;
}

/// Border radius presets
class AppRadius {
  AppRadius._();

  static const BorderRadius xs = BorderRadius.all(Radius.circular(AppSpacing.radiusXs));
  static const BorderRadius sm = BorderRadius.all(Radius.circular(AppSpacing.radiusSm));
  static const BorderRadius md = BorderRadius.all(Radius.circular(AppSpacing.radiusMd));
  static const BorderRadius lg = BorderRadius.all(Radius.circular(AppSpacing.radiusLg));
  static const BorderRadius xl = BorderRadius.all(Radius.circular(AppSpacing.radiusXl));
  static const BorderRadius xxl = BorderRadius.all(Radius.circular(AppSpacing.radiusXxl));
  static const BorderRadius full = BorderRadius.all(Radius.circular(AppSpacing.radiusFull));

  static const BorderRadius topLg = BorderRadius.only(
    topLeft: Radius.circular(AppSpacing.radiusLg),
    topRight: Radius.circular(AppSpacing.radiusLg),
  );

  static const BorderRadius topXl = BorderRadius.only(
    topLeft: Radius.circular(AppSpacing.radiusXl),
    topRight: Radius.circular(AppSpacing.radiusXl),
  );

  static const BorderRadius topXxl = BorderRadius.only(
    topLeft: Radius.circular(AppSpacing.radiusXxl),
    topRight: Radius.circular(AppSpacing.radiusXxl),
  );
}

/// Consistent glass-effect decoration builder
class AppDecorations {
  AppDecorations._();

  static BoxDecoration glassCard({
    BorderRadius? borderRadius,
    Border? border,
  }) =>
      BoxDecoration(
        color: AppColors.glassBg,
        borderRadius: borderRadius ?? AppRadius.lg,
        border: border ??
            Border.all(color: AppColors.glassBorder, width: 1),
        boxShadow: AppColors.cardShadow,
      );

  static BoxDecoration surfaceCard({
    BorderRadius? borderRadius,
  }) =>
      BoxDecoration(
        color: AppColors.surface,
        borderRadius: borderRadius ?? AppRadius.lg,
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: AppColors.cardShadow,
      );

  static BoxDecoration inputDecoration({bool isFocused = false}) =>
      BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.md,
        border: Border.all(
          color: isFocused ? AppColors.electricBlue : AppColors.border,
          width: isFocused ? 1.5 : 1.0,
        ),
      );
}
