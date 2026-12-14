import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Builds Caretendy's Light (Warm Alabaster) and Dark (Warm Espresso Obsidian)
/// [ThemeData] configurations ("Tactile Logbook", v2.0).
abstract final class AppTheme {
  static ThemeData get light =>
      _build(brightness: Brightness.light, colors: AppColors.light);

  static ThemeData get dark =>
      _build(brightness: Brightness.dark, colors: AppColors.dark);

  static ThemeData _build({
    required Brightness brightness,
    required AppColors colors,
  }) {
    final isDark = brightness == Brightness.dark;
    final textTheme = AppTypography.textTheme(colors);

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.warmAccent,
      onPrimary: isDark ? colors.background : AppBrandColors.pureWhite,
      primaryContainer: colors.surfaceWarm,
      onPrimaryContainer: isDark ? colors.warmAccent : colors.textPrimary,
      secondary: colors.brandPrimary,
      onSecondary: isDark ? colors.background : AppBrandColors.pureWhite,
      secondaryContainer: colors.surfaceElevated,
      onSecondaryContainer: colors.textPrimary,
      tertiary: colors.statusUpcoming,
      onTertiary: isDark ? colors.background : AppBrandColors.pureWhite,
      tertiaryContainer: colors.statusUpcomingContainer,
      onTertiaryContainer: colors.statusUpcoming,
      error: colors.stateError,
      onError: colors.onStateError,
      errorContainer: colors.stateErrorContainer,
      onErrorContainer: isDark ? colors.stateError : const Color(0xFF93000A),
      surface: colors.surface,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      surfaceContainerLowest: colors.surface,
      surfaceContainerLow: colors.surfaceSubtle,
      surfaceContainer: colors.surfaceElevated,
      surfaceContainerHigh: colors.surfaceHigh,
      surfaceContainerHighest: colors.surfaceWarm,
      outline: colors.border,
      outlineVariant: colors.divider,
      shadow: isDark ? const Color(0x40000000) : const Color(0x0F1F2421),
      scrim: const Color(0x66000000),
      inverseSurface: isDark
          ? AppBrandColors.warmOffWhite
          : AppBrandColors.deepPineCharcoal,
      onInverseSurface: isDark
          ? AppBrandColors.espressoObsidian
          : AppBrandColors.warmAlabaster,
      inversePrimary: isDark
          ? AppBrandColors.terracottaClay
          : AppBrandColors.warmTerracotta,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTypography.bodyFont,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.background,
      cardColor: colors.surface,
      dividerColor: colors.divider,
      textTheme: textTheme,
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.title.copyWith(color: colors.textPrimary),
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: colors.navBackground,
                systemNavigationBarIconBrightness: Brightness.light,
              )
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: colors.navBackground,
                systemNavigationBarIconBrightness: Brightness.dark,
              ),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: colors.border, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.divider,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? colors.surfaceHigh : colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        hintStyle: AppTypography.body.copyWith(color: colors.textSecondary),
        labelStyle: AppTypography.labelLarge.copyWith(
          color: colors.textPrimary,
        ),
        helperStyle: AppTypography.bodySmall.copyWith(
          color: colors.textSecondary,
        ),
        errorStyle: AppTypography.bodySmall.copyWith(color: colors.stateError),
        border: OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: colors.border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: colors.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: colors.focusRing, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: colors.stateError, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: colors.stateError, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: colors.divider, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.actionPrimary,
          foregroundColor: colors.onActionPrimary,
          disabledBackgroundColor: colors.actionDisabled,
          disabledForegroundColor: colors.onActionDisabled,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.control),
          textStyle: AppTypography.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: colors.actionSecondary,
          foregroundColor: colors.onActionSecondary,
          disabledForegroundColor: colors.onActionDisabled,
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          side: BorderSide(color: colors.border, width: 1),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.control),
          textStyle: AppTypography.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.warmAccent,
          disabledForegroundColor: colors.textDisabled,
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.control),
          textStyle: AppTypography.labelLarge,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? colors.surfaceElevated : colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.dialog,
          side: BorderSide(color: colors.border, width: 1),
        ),
        titleTextStyle: AppTypography.title.copyWith(color: colors.textPrimary),
        contentTextStyle: AppTypography.body.copyWith(
          color: colors.textSecondary,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? colors.surfaceElevated : colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.bottomSheet,
          side: BorderSide(color: colors.border, width: 1),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.actionPrimary,
        contentTextStyle: AppTypography.label.copyWith(
          color: colors.onActionPrimary,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.control),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),
      extensions: <ThemeExtension<dynamic>>[colors],
    );
  }
}
