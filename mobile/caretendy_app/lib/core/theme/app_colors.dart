import 'package:material_ui/material_ui.dart';

/// Approved Caretendy core brand palette (v1.2).
///
/// Feature widgets must read semantic roles through `context.colors`
/// ([AppColors]) rather than referencing raw brand hex values directly.
abstract final class AppBrandColors {
  static const Color deepSlate = Color(0xFF30364F);
  static const Color softBlueGray = Color(0xFFACBAC4);
  static const Color warmSand = Color(0xFFE1D9BC);
  static const Color softIvory = Color(0xFFF0F0DB);
  static const Color pureWhite = Color(0xFFFFFFFF);
}

/// Centralized semantic color tokens for Caretendy Light (Slate & Porcelain)
/// and Dark (Warm Slate) themes.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceHigh,
    required this.surfaceWarm,
    required this.surfaceSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.brandPrimary,
    required this.brandSecondary,
    required this.warmAccent,
    required this.actionPrimary,
    required this.onActionPrimary,
    required this.actionSecondary,
    required this.onActionSecondary,
    required this.actionDisabled,
    required this.onActionDisabled,
    required this.border,
    required this.divider,
    required this.focusRing,
    required this.navBackground,
    required this.navActiveIndicator,
    required this.navActiveLabel,
    required this.navInactiveLabel,
    required this.statusOverdue,
    required this.statusOverdueContainer,
    required this.statusDueToday,
    required this.statusDueTodayContainer,
    required this.statusDueSoon,
    required this.statusDueSoonContainer,
    required this.statusUpcoming,
    required this.statusUpcomingContainer,
    required this.statusCompleted,
    required this.statusCompletedContainer,
    required this.statusInactive,
    required this.statusInactiveContainer,
    required this.stateError,
    required this.stateErrorContainer,
    required this.onStateError,
    required this.stateInfo,
    required this.stateInfoContainer,
  });

  // Canvas & Surfaces
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceHigh;
  final Color surfaceWarm;
  final Color surfaceSubtle;

  // Text
  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;

  // Brand & Accents
  final Color brandPrimary;
  final Color brandSecondary;
  final Color warmAccent;

  // Actions
  final Color actionPrimary;
  final Color onActionPrimary;
  final Color actionSecondary;
  final Color onActionSecondary;
  final Color actionDisabled;
  final Color onActionDisabled;

  // Borders & Dividers
  final Color border;
  final Color divider;
  final Color focusRing;

  // Bottom Navigation
  final Color navBackground;
  final Color navActiveIndicator;
  final Color navActiveLabel;
  final Color navInactiveLabel;

  // Semantic Statuses (foreground + low-saturation container tint)
  final Color statusOverdue;
  final Color statusOverdueContainer;
  final Color statusDueToday;
  final Color statusDueTodayContainer;
  final Color statusDueSoon;
  final Color statusDueSoonContainer;
  final Color statusUpcoming;
  final Color statusUpcomingContainer;
  final Color statusCompleted;
  final Color statusCompletedContainer;
  final Color statusInactive;
  final Color statusInactiveContainer;

  // Functional States
  final Color stateError;
  final Color stateErrorContainer;
  final Color onStateError;
  final Color stateInfo;
  final Color stateInfoContainer;

  /// Light Theme — Slate & Porcelain (DESIGN_SYSTEM.md v1.2).
  static const AppColors light = AppColors(
    background: AppBrandColors.softIvory, // #F0F0DB
    surface: AppBrandColors.pureWhite, // #FFFFFF
    surfaceElevated: Color(0xFFF7F7ED),
    surfaceHigh: Color(0xFFEFEFDA),
    surfaceWarm: AppBrandColors.warmSand, // #E1D9BC
    surfaceSubtle: Color(0xFFF5F5E0),
    textPrimary: AppBrandColors.deepSlate, // #30364F
    textSecondary: Color(0xFF596174),
    textDisabled: Color(0xFF8C93A3),
    brandPrimary: AppBrandColors.deepSlate, // #30364F
    brandSecondary: AppBrandColors.softBlueGray, // #ACBAC4
    warmAccent: AppBrandColors.warmSand, // #E1D9BC
    actionPrimary: AppBrandColors.deepSlate, // #30364F
    onActionPrimary: AppBrandColors.pureWhite, // #FFFFFF
    actionSecondary: AppBrandColors.pureWhite, // #FFFFFF
    onActionSecondary: AppBrandColors.deepSlate, // #30364F
    actionDisabled: Color(0xFFE4E4D7),
    onActionDisabled: Color(0xFF8C93A3),
    border: Color(0xFFD8D8C9),
    divider: Color(0xFFE5E5D8),
    focusRing: AppBrandColors.deepSlate, // #30364F
    navBackground: AppBrandColors.pureWhite, // #FFFFFF
    navActiveIndicator: Color(0xFFD6E4EF),
    navActiveLabel: AppBrandColors.deepSlate, // #30364F
    navInactiveLabel: Color(0xFF596174),
    statusOverdue: Color(0xFFB85C5C),
    statusOverdueContainer: Color(0xFFF9ECEC),
    statusDueToday: Color(0xFFB58338),
    statusDueTodayContainer: Color(0xFFFDF5E6),
    statusDueSoon: AppBrandColors.deepSlate,
    statusDueSoonContainer: AppBrandColors.warmSand,
    statusUpcoming: Color(0xFF5E7382),
    statusUpcomingContainer: Color(0xFFEDF1F4),
    statusCompleted: Color(0xFF4F7A5A),
    statusCompletedContainer: Color(0xFFECF3EE),
    statusInactive: Color(0xFF596174),
    statusInactiveContainer: Color(0xFFEFEFDA),
    stateError: Color(0xFFBA1A1A),
    stateErrorContainer: Color(0xFFFFDAD6),
    onStateError: AppBrandColors.pureWhite,
    stateInfo: Color(0xFF486071),
    stateInfoContainer: Color(0xFFEDF1F4),
  );

  /// Dark Theme — Warm Slate layered charcoal (DESIGN_SYSTEM.md v1.2).
  static const AppColors dark = AppColors(
    background: Color(0xFF191B23),
    surface: Color(0xFF242731),
    surfaceElevated: Color(0xFF2D303B),
    surfaceHigh: Color(0xFF393A43),
    surfaceWarm: Color(0xFF3C3A34),
    surfaceSubtle: Color(0xFF242731),
    textPrimary: AppBrandColors.softIvory, // #F0F0DB
    textSecondary: AppBrandColors.softBlueGray, // #ACBAC4
    textDisabled: Color(0xFF7B8390),
    brandPrimary: AppBrandColors.deepSlate, // #30364F (brand detail only)
    brandSecondary: AppBrandColors.softBlueGray, // #ACBAC4
    warmAccent: AppBrandColors.warmSand, // #E1D9BC
    actionPrimary: AppBrandColors.warmSand, // #E1D9BC
    onActionPrimary: Color(0xFF191B23),
    actionSecondary: Color(0xFF393A43),
    onActionSecondary: AppBrandColors.softIvory, // #F0F0DB
    actionDisabled: Color(0xFF2D303B),
    onActionDisabled: Color(0xFF7B8390),
    border: Color(0xFF50535E),
    divider: Color(0xFF3B3E49),
    focusRing: AppBrandColors.warmSand, // #E1D9BC
    navBackground: Color(0xFF242731),
    navActiveIndicator: Color(0xFF3C3A34),
    navActiveLabel: AppBrandColors.warmSand, // #E1D9BC
    navInactiveLabel: AppBrandColors.softBlueGray, // #ACBAC4
    statusOverdue: Color(0xFFE57373),
    statusOverdueContainer: Color(0xFF3D262A),
    statusDueToday: Color(0xFFE6B86A),
    statusDueTodayContainer: Color(0xFF3B3324),
    statusDueSoon: AppBrandColors.warmSand, // #E1D9BC
    statusDueSoonContainer: Color(0xFF3C3A34),
    statusUpcoming: AppBrandColors.softBlueGray, // #ACBAC4
    statusUpcomingContainer: Color(0xFF2A303B),
    statusCompleted: Color(0xFF81C784),
    statusCompletedContainer: Color(0xFF243629),
    statusInactive: AppBrandColors.softBlueGray,
    statusInactiveContainer: Color(0xFF2D303B),
    stateError: Color(0xFFFFB4AB),
    stateErrorContainer: Color(0xFF93000A),
    onStateError: Color(0xFF690005),
    stateInfo: AppBrandColors.softBlueGray,
    stateInfoContainer: Color(0xFF2A303B),
  );

  static AppColors of(BuildContext context) {
    final ext = Theme.of(context).extension<AppColors>();
    assert(ext != null, 'AppColors ThemeExtension is missing from ThemeData.');
    return ext!;
  }

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceHigh,
    Color? surfaceWarm,
    Color? surfaceSubtle,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? brandPrimary,
    Color? brandSecondary,
    Color? warmAccent,
    Color? actionPrimary,
    Color? onActionPrimary,
    Color? actionSecondary,
    Color? onActionSecondary,
    Color? actionDisabled,
    Color? onActionDisabled,
    Color? border,
    Color? divider,
    Color? focusRing,
    Color? navBackground,
    Color? navActiveIndicator,
    Color? navActiveLabel,
    Color? navInactiveLabel,
    Color? statusOverdue,
    Color? statusOverdueContainer,
    Color? statusDueToday,
    Color? statusDueTodayContainer,
    Color? statusDueSoon,
    Color? statusDueSoonContainer,
    Color? statusUpcoming,
    Color? statusUpcomingContainer,
    Color? statusCompleted,
    Color? statusCompletedContainer,
    Color? statusInactive,
    Color? statusInactiveContainer,
    Color? stateError,
    Color? stateErrorContainer,
    Color? onStateError,
    Color? stateInfo,
    Color? stateInfoContainer,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      surfaceWarm: surfaceWarm ?? this.surfaceWarm,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      brandPrimary: brandPrimary ?? this.brandPrimary,
      brandSecondary: brandSecondary ?? this.brandSecondary,
      warmAccent: warmAccent ?? this.warmAccent,
      actionPrimary: actionPrimary ?? this.actionPrimary,
      onActionPrimary: onActionPrimary ?? this.onActionPrimary,
      actionSecondary: actionSecondary ?? this.actionSecondary,
      onActionSecondary: onActionSecondary ?? this.onActionSecondary,
      actionDisabled: actionDisabled ?? this.actionDisabled,
      onActionDisabled: onActionDisabled ?? this.onActionDisabled,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      focusRing: focusRing ?? this.focusRing,
      navBackground: navBackground ?? this.navBackground,
      navActiveIndicator: navActiveIndicator ?? this.navActiveIndicator,
      navActiveLabel: navActiveLabel ?? this.navActiveLabel,
      navInactiveLabel: navInactiveLabel ?? this.navInactiveLabel,
      statusOverdue: statusOverdue ?? this.statusOverdue,
      statusOverdueContainer:
          statusOverdueContainer ?? this.statusOverdueContainer,
      statusDueToday: statusDueToday ?? this.statusDueToday,
      statusDueTodayContainer:
          statusDueTodayContainer ?? this.statusDueTodayContainer,
      statusDueSoon: statusDueSoon ?? this.statusDueSoon,
      statusDueSoonContainer:
          statusDueSoonContainer ?? this.statusDueSoonContainer,
      statusUpcoming: statusUpcoming ?? this.statusUpcoming,
      statusUpcomingContainer:
          statusUpcomingContainer ?? this.statusUpcomingContainer,
      statusCompleted: statusCompleted ?? this.statusCompleted,
      statusCompletedContainer:
          statusCompletedContainer ?? this.statusCompletedContainer,
      statusInactive: statusInactive ?? this.statusInactive,
      statusInactiveContainer:
          statusInactiveContainer ?? this.statusInactiveContainer,
      stateError: stateError ?? this.stateError,
      stateErrorContainer: stateErrorContainer ?? this.stateErrorContainer,
      onStateError: onStateError ?? this.onStateError,
      stateInfo: stateInfo ?? this.stateInfo,
      stateInfoContainer: stateInfoContainer ?? this.stateInfoContainer,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceHigh: Color.lerp(surfaceHigh, other.surfaceHigh, t)!,
      surfaceWarm: Color.lerp(surfaceWarm, other.surfaceWarm, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      brandSecondary: Color.lerp(brandSecondary, other.brandSecondary, t)!,
      warmAccent: Color.lerp(warmAccent, other.warmAccent, t)!,
      actionPrimary: Color.lerp(actionPrimary, other.actionPrimary, t)!,
      onActionPrimary: Color.lerp(onActionPrimary, other.onActionPrimary, t)!,
      actionSecondary: Color.lerp(actionSecondary, other.actionSecondary, t)!,
      onActionSecondary: Color.lerp(
        onActionSecondary,
        other.onActionSecondary,
        t,
      )!,
      actionDisabled: Color.lerp(actionDisabled, other.actionDisabled, t)!,
      onActionDisabled: Color.lerp(
        onActionDisabled,
        other.onActionDisabled,
        t,
      )!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
      navBackground: Color.lerp(navBackground, other.navBackground, t)!,
      navActiveIndicator: Color.lerp(
        navActiveIndicator,
        other.navActiveIndicator,
        t,
      )!,
      navActiveLabel: Color.lerp(navActiveLabel, other.navActiveLabel, t)!,
      navInactiveLabel: Color.lerp(
        navInactiveLabel,
        other.navInactiveLabel,
        t,
      )!,
      statusOverdue: Color.lerp(statusOverdue, other.statusOverdue, t)!,
      statusOverdueContainer: Color.lerp(
        statusOverdueContainer,
        other.statusOverdueContainer,
        t,
      )!,
      statusDueToday: Color.lerp(statusDueToday, other.statusDueToday, t)!,
      statusDueTodayContainer: Color.lerp(
        statusDueTodayContainer,
        other.statusDueTodayContainer,
        t,
      )!,
      statusDueSoon: Color.lerp(statusDueSoon, other.statusDueSoon, t)!,
      statusDueSoonContainer: Color.lerp(
        statusDueSoonContainer,
        other.statusDueSoonContainer,
        t,
      )!,
      statusUpcoming: Color.lerp(statusUpcoming, other.statusUpcoming, t)!,
      statusUpcomingContainer: Color.lerp(
        statusUpcomingContainer,
        other.statusUpcomingContainer,
        t,
      )!,
      statusCompleted: Color.lerp(statusCompleted, other.statusCompleted, t)!,
      statusCompletedContainer: Color.lerp(
        statusCompletedContainer,
        other.statusCompletedContainer,
        t,
      )!,
      statusInactive: Color.lerp(statusInactive, other.statusInactive, t)!,
      statusInactiveContainer: Color.lerp(
        statusInactiveContainer,
        other.statusInactiveContainer,
        t,
      )!,
      stateError: Color.lerp(stateError, other.stateError, t)!,
      stateErrorContainer: Color.lerp(
        stateErrorContainer,
        other.stateErrorContainer,
        t,
      )!,
      onStateError: Color.lerp(onStateError, other.onStateError, t)!,
      stateInfo: Color.lerp(stateInfo, other.stateInfo, t)!,
      stateInfoContainer: Color.lerp(
        stateInfoContainer,
        other.stateInfoContainer,
        t,
      )!,
    );
  }
}

/// Convenience accessor for Caretendy semantic colors on [BuildContext].
extension AppColorsContext on BuildContext {
  AppColors get colors => AppColors.of(this);
}
