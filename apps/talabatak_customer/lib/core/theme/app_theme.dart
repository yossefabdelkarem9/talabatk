import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Talabatak ThemeData factory — dark (primary) + light (unified app).
class AppTheme {
  AppTheme._();

  /// Light theme — warm, calm, premium surfaces.
  /// Keeps brand colors (electricBlue/orange) on light backgrounds.
  static ThemeData get lightTheme {
    const bg = Color(0xFFF7F8FA);
    const surface = Color(0xFFFFFFFF);
    const elevated = Color(0xFFEFF2F6);
    const txt = Color(0xFF1A2233);
    const txtSecondary = Color(0xFF5A657A);
    const border = Color(0xFFE2E7EE);
    Color darken(Color c, [double amount = .12]) => Color.lerp(c, Colors.black, amount)!;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Cairo',

      colorScheme: const ColorScheme.light(
        primary: AppColors.electricBlue,
        onPrimary: Colors.white,
        primaryContainer: Color(0xFFD6E9FF),
        onPrimaryContainer: Color(0xFF0A2A52),
        secondary: AppColors.orangeAccent,
        onSecondary: Colors.white,
        secondaryContainer: Color(0xFFFFE7CC),
        onSecondaryContainer: Color(0xFF5A2E00),
        surface: surface,
        onSurface: txt,
        surfaceContainerHighest: elevated,
        error: AppColors.error,
        onError: Colors.white,
        outline: border,
        outlineVariant: border,
        scrim: Colors.black54,
      ),

      scaffoldBackgroundColor: bg,

      textTheme: AppTypography.textTheme,
      primaryTextTheme: AppTypography.textTheme,

      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        foregroundColor: txt,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: txt, size: AppSpacing.iconMd),
      ),

      cardTheme: CardThemeData(
        color: surface,
        elevation: AppSpacing.cardElevation,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lg,
          side: const BorderSide(color: border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.electricBlue,
          foregroundColor: Colors.white,
          disabledBackgroundColor: darken(AppColors.electricBlue, .45),
          disabledForegroundColor: Colors.white70,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(double.infinity, AppSpacing.buttonHeight),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.md),
          textStyle: AppTypography.buttonLarge,
          padding: AppSpacing.buttonPadding,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.electricBlue,
          textStyle: AppTypography.buttonMedium,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.md),
          padding: AppSpacing.buttonPadding,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.electricBlue,
          side: const BorderSide(color: AppColors.electricBlue, width: 1.5),
          minimumSize: const Size(double.infinity, AppSpacing.buttonHeight),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.md),
          textStyle: AppTypography.buttonLarge,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: AppSpacing.inputPadding,
        border: OutlineInputBorder(
          borderRadius: AppRadius.md,
          borderSide: const BorderSide(color: border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.md,
          borderSide: const BorderSide(color: border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.md,
          borderSide: const BorderSide(color: AppColors.electricBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.md,
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.md,
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        hintStyle: AppTypography.bodyMedium.copyWith(color: txtSecondary),
        labelStyle: AppTypography.bodyMedium.copyWith(color: txtSecondary),
        floatingLabelStyle:
            AppTypography.labelMedium.copyWith(color: AppColors.electricBlue),
        errorStyle: AppTypography.labelSmall.copyWith(color: AppColors.error),
        prefixIconColor: txtSecondary,
        suffixIconColor: txtSecondary,
      ),

      dividerTheme: const DividerThemeData(color: border, thickness: 1, space: 1),

      iconTheme: const IconThemeData(color: txtSecondary, size: AppSpacing.iconMd),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: const Color(0xFFD6E9FF),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppTypography.labelSmall.copyWith(
              color: AppColors.electricBlue,
              fontWeight: FontWeight.w700,
            );
          }
          return AppTypography.labelSmall.copyWith(color: txtSecondary);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(
                color: AppColors.electricBlue, size: AppSpacing.iconMd);
          }
          return const IconThemeData(color: txtSecondary, size: AppSpacing.iconMd);
        }),
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.topXxl),
        showDragHandle: false,
        elevation: 0,
      ),

      dialogTheme: const DialogThemeData(
        backgroundColor: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xl),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: elevated,
        labelStyle: AppTypography.labelMedium,
        padding: AppSpacing.chipPadding,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.full,
          side: BorderSide(color: border),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: txt,
        contentTextStyle: AppTypography.bodyMedium.copyWith(color: Colors.white),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.md),
        behavior: SnackBarBehavior.floating,
        elevation: 8,
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return Colors.white;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.electricBlue;
          }
          return border;
        }),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.electricBlue,
        linearTrackColor: border,
      ),

      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        tileColor: Colors.transparent,
        iconColor: txtSecondary,
        titleTextStyle: AppTypography.titleSmall,
        subtitleTextStyle: AppTypography.bodySmall,
      ),
    );
  }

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
