import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Caretendy typography scale (v2.0 — Tactile Logbook):
/// - **Headings & Display:** `BricolageGrotesque` (warm humanist character)
/// - **Body, UI & Numerals:** `Onest` (clean, legible modern sans with tnum)
///
/// Honors platform text scaling via Flutter's [TextScaler]; avoid fixed-height
/// containers around text widgets.
abstract final class AppTypography {
  static const String headingFont = 'BricolageGrotesque';
  static const String bodyFont = 'Onest';

  static const TextStyle display = TextStyle(
    fontFamily: headingFont,
    fontSize: 30,
    height: 36 / 30,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
  );

  static const TextStyle displayMobile = TextStyle(
    fontFamily: headingFont,
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.45,
  );

  static const TextStyle headline = TextStyle(
    fontFamily: headingFont,
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
  );

  static const TextStyle title = TextStyle(
    fontFamily: headingFont,
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: headingFont,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: headingFont,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
  );

  static const TextStyle cardSubtitle = TextStyle(
    fontFamily: bodyFont,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: bodyFont,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle body = TextStyle(
    fontFamily: bodyFont,
    fontSize: 14,
    height: 21 / 14,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: bodyFont,
    fontSize: 12,
    height: 17 / 12,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: bodyFont,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
  );

  static const TextStyle label = TextStyle(
    fontFamily: bodyFont,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: bodyFont,
    fontSize: 11,
    height: 15 / 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
  );

  /// Applies tabular numerals (`tnum`) for costs, dates, and metric counts.
  static TextStyle tabular(TextStyle base) =>
      base.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// Maps Caretendy typography tokens onto Material's [TextTheme].
  static TextTheme textTheme(AppColors colors) => TextTheme(
    displayLarge: display.copyWith(color: colors.textPrimary),
    displayMedium: displayMobile.copyWith(color: colors.textPrimary),
    headlineLarge: headline.copyWith(color: colors.textPrimary),
    headlineMedium: title.copyWith(color: colors.textPrimary),
    headlineSmall: titleSmall.copyWith(color: colors.textPrimary),
    titleLarge: cardTitle.copyWith(color: colors.textPrimary),
    titleMedium: cardSubtitle.copyWith(color: colors.textPrimary),
    titleSmall: labelLarge.copyWith(color: colors.textPrimary),
    bodyLarge: bodyLarge.copyWith(color: colors.textPrimary),
    bodyMedium: body.copyWith(color: colors.textPrimary),
    bodySmall: bodySmall.copyWith(color: colors.textSecondary),
    labelLarge: labelLarge.copyWith(color: colors.textPrimary),
    labelMedium: label.copyWith(color: colors.textSecondary),
    labelSmall: caption.copyWith(color: colors.textSecondary),
  );
}
