import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Talabatak ThemeData factory.
/// Dark mode only for Phase 1.
class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: 'Cairo',

        // ─── Color Scheme ─────────────────────────────────────────
        colorScheme: const ColorScheme.dark(
          primary: AppColors.electricBlue,
          onPrimary: AppColors.textPrimary,
          primaryContainer: AppColors.electricBlueDark,
          onPrimaryContainer: AppColors.textPrimary,
          secondary: AppColors.orangeAccent,
          onSecondary: AppColors.textPrimary,
          secondaryContainer: AppColors.orangeAccentDark,
          onSecondaryContainer: AppColors.textPrimary,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          surfaceContainerHighest: AppColors.surfaceElevated,
          error: AppColors.error,
          onError: AppColors.textPrimary,
          outline: AppColors.border,
          outlineVariant: AppColors.borderLight,
          scrim: AppColors.scrimDark,
        ),

        // ─── Scaffold ─────────────────────────────────────────────
        scaffoldBackgroundColor: AppColors.background,

        // ─── Text Theme ───────────────────────────────────────────
        textTheme: AppTypography.textTheme,
        primaryTextTheme: AppTypography.textTheme,

        // ─── AppBar ───────────────────────────────────────────────
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          titleTextStyle: AppTypography.appBarTitle,
          iconTheme: IconThemeData(
            color: AppColors.textPrimary,
            size: AppSpacing.iconMd,
          ),
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
            systemNavigationBarColor: AppColors.background,
            systemNavigationBarIconBrightness: Brightness.light,
          ),
        ),

        // ─── Card ─────────────────────────────────────────────────
        cardTheme: CardThemeData(
          color: AppColors.surface,
          elevation: AppSpacing.cardElevation,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.lg,
            side: const BorderSide(color: AppColors.border, width: 1),
          ),
          margin: EdgeInsets.zero,
        ),

        // ─── Elevated Button ──────────────────────────────────────
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.electricBlue,
            foregroundColor: AppColors.textPrimary,
            disabledBackgroundColor: AppColors.textDisabled,
            disabledForegroundColor: AppColors.textTertiary,
            elevation: 0,
            shadowColor: Colors.transparent,
            minimumSize: const Size(double.infinity, AppSpacing.buttonHeight),
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.md,
            ),
            textStyle: AppTypography.buttonLarge,
            padding: AppSpacing.buttonPadding,
          ),
        ),

        // ─── Text Button ──────────────────────────────────────────
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.electricBlue,
            textStyle: AppTypography.buttonMedium,
            shape: const RoundedRectangleBorder(borderRadius: AppRadius.md),
            padding: AppSpacing.buttonPadding,
          ),
        ),

        // ─── Outlined Button ──────────────────────────────────────
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.electricBlue,
            side: const BorderSide(color: AppColors.electricBlue, width: 1.5),
            minimumSize: const Size(double.infinity, AppSpacing.buttonHeight),
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.md,
            ),
            textStyle: AppTypography.buttonLarge,
          ),
        ),

        // ─── Input Decoration ─────────────────────────────────────
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: AppSpacing.inputPadding,
          border: OutlineInputBorder(
            borderRadius: AppRadius.md,
            borderSide: const BorderSide(color: AppColors.border, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.md,
            borderSide: const BorderSide(color: AppColors.border, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: AppRadius.md,
            borderSide:
                const BorderSide(color: AppColors.electricBlue, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: AppRadius.md,
            borderSide: const BorderSide(color: AppColors.error, width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: AppRadius.md,
            borderSide: const BorderSide(color: AppColors.error, width: 1.5),
          ),
          hintStyle: AppTypography.bodyMedium.copyWith(
            color: AppColors.textHint,
          ),
          labelStyle: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
          floatingLabelStyle: AppTypography.labelMedium.copyWith(
            color: AppColors.electricBlue,
          ),
          errorStyle: AppTypography.labelSmall.copyWith(
            color: AppColors.error,
          ),
          prefixIconColor: AppColors.textSecondary,
          suffixIconColor: AppColors.textSecondary,
        ),

        // ─── Divider ──────────────────────────────────────────────
        dividerTheme: const DividerThemeData(
          color: AppColors.divider,
          thickness: 1,
          space: 1,
        ),

        // ─── Icon Theme ───────────────────────────────────────────
        iconTheme: const IconThemeData(
          color: AppColors.textSecondary,
          size: AppSpacing.iconMd,
        ),

        // ─── Navigation Bar ───────────────────────────────────────
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.electricBlueGlow,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppTypography.labelSmall.copyWith(
                color: AppColors.electricBlue,
                fontWeight: FontWeight.w700,
              );
            }
            return AppTypography.labelSmall.copyWith(
              color: AppColors.textSecondary,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(
                color: AppColors.electricBlue,
                size: AppSpacing.iconMd,
              );
            }
            return const IconThemeData(
              color: AppColors.textSecondary,
              size: AppSpacing.iconMd,
            );
          }),
        ),

        // ─── Bottom Sheet ─────────────────────────────────────────
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: AppColors.surface,
          modalBackgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.topXxl),
          showDragHandle: false,
          elevation: 0,
        ),

        // ─── Dialog ───────────────────────────────────────────────
        dialogTheme: const DialogThemeData(
          backgroundColor: AppColors.surfaceElevated,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.xl),
        ),

        // ─── Chip ─────────────────────────────────────────────────
        chipTheme: ChipThemeData(
          backgroundColor: AppColors.surfaceElevated,
          labelStyle: AppTypography.labelMedium,
          padding: AppSpacing.chipPadding,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.full),
          side: const BorderSide(color: AppColors.border),
        ),

        // ─── Snack Bar ────────────────────────────────────────────
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.surfaceElevated,
          contentTextStyle: AppTypography.bodyMedium,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.md),
          behavior: SnackBarBehavior.floating,
          elevation: 8,
        ),

        // ─── Switch ───────────────────────────────────────────────
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.electricBlue;
            }
            return AppColors.textSecondary;
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.electricBlueGlow;
            }
            return AppColors.border;
          }),
        ),

        // ─── Progress Indicator ───────────────────────────────────
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: AppColors.electricBlue,
          linearTrackColor: AppColors.border,
        ),

        // ─── List Tile ────────────────────────────────────────────
        listTileTheme: const ListTileThemeData(
          contentPadding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          tileColor: Colors.transparent,
          iconColor: AppColors.textSecondary,
          titleTextStyle: AppTypography.titleSmall,
          subtitleTextStyle: AppTypography.bodySmall,
        ),
      );
}
