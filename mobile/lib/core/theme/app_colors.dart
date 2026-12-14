import 'package:material_ui/material_ui.dart';

/// Approved Caretendy core brand palette — Warm Stone & Terracotta ("Tactile Logbook", v2.0).
///
/// Feature widgets must read semantic roles through `context.colors`
/// ([AppColors]) rather than referencing raw brand hex values directly.
abstract final class AppBrandColors {
  static const Color deepPineCharcoal = Color(0xFF1F2421);
  static const Color terracottaClay = Color(0xFFC4623D);
  static const Color warmTerracotta = Color(0xFFE07A54);
  static const Color warmAlabaster = Color(0xFFF6F4F0);
  static const Color warmStone = Color(0xFF5C615D);
  static const Color warmOffWhite = Color(0xFFF4EFE8);
  static const Color espressoObsidian = Color(0xFF151311);
  static const Color pureWhite = Color(0xFFFFFFFF);
}

/// Centralized semantic color tokens for Caretendy Light (Warm Alabaster)
/// and Dark (Warm Espresso Obsidian) themes.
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

  /// Light Theme — Warm Alabaster & Terracotta ("Tactile Logbook" v2.0).
  static const AppColors light = AppColors(
    background: AppBrandColors.warmAlabaster, // #F6F4F0
    surface: AppBrandColors.pureWhite, // #FFFFFF
    surfaceElevated: Color(0xFFEFECE6),
    surfaceHigh: Color(0xFFE7E2D9),
    surfaceWarm: Color(0xFFF6E7E0),
    surfaceSubtle: Color(0xFFF2EFE9),
    textPrimary: AppBrandColors.deepPineCharcoal, // #1F2421
    textSecondary: AppBrandColors.warmStone, // #5C615D
    textDisabled: Color(0xFF949894),
    brandPrimary: AppBrandColors.deepPineCharcoal, // #1F2421
    brandSecondary: AppBrandColors.warmStone, // #5C615D
    warmAccent: AppBrandColors.terracottaClay, // #C4623D
    actionPrimary: AppBrandColors.deepPineCharcoal, // #1F2421
    onActionPrimary: AppBrandColors.pureWhite, // #FFFFFF
    actionSecondary: AppBrandColors.pureWhite, // #FFFFFF
    onActionSecondary: AppBrandColors.deepPineCharcoal, // #1F2421
    actionDisabled: Color(0xFFE7E2D9),
    onActionDisabled: Color(0xFF949894),
    border: Color(0xFFEAE5DD),
    divider: Color(0xFFEFEBE4),
    focusRing: AppBrandColors.terracottaClay, // #C4623D
    navBackground: AppBrandColors.pureWhite, // #FFFFFF
    navActiveIndicator: Color(0xFFF6E7E0),
    navActiveLabel: AppBrandColors.terracottaClay, // #C4623D
    navInactiveLabel: AppBrandColors.warmStone, // #5C615D
    statusOverdue: Color(0xFFB53D3D),
    statusOverdueContainer: Color(0xFFFCECEC),
    statusDueToday: Color(0xFFA8641E),
    statusDueTodayContainer: Color(0xFFFBF0E1),
    statusDueSoon: AppBrandColors.terracottaClay, // #C4623D
    statusDueSoonContainer: Color(0xFFF6E7E0),
    statusUpcoming: Color(0xFF3D6369),
    statusUpcomingContainer: Color(0xFFE8F1F2),
    statusCompleted: Color(0xFF2F6B4F),
    statusCompletedContainer: Color(0xFFE6F2EC),
    statusInactive: AppBrandColors.warmStone,
    statusInactiveContainer: Color(0xFFEFECE6),
    stateError: Color(0xFFBA1A1A),
    stateErrorContainer: Color(0xFFFFDAD6),
    onStateError: AppBrandColors.pureWhite,
    stateInfo: Color(0xFF3D6369),
    stateInfoContainer: Color(0xFFE8F1F2),
  );

  /// Dark Theme — Warm Espresso Obsidian & Terracotta ("Tactile Logbook" v2.0).
  static const AppColors dark = AppColors(
    background: AppBrandColors.espressoObsidian, // #151311
    surface: Color(0xFF1F1C19),
    surfaceElevated: Color(0xFF292521),
    surfaceHigh: Color(0xFF332E29),
    surfaceWarm: Color(0xFF35251E),
    surfaceSubtle: Color(0xFF1A1815),
    textPrimary: AppBrandColors.warmOffWhite, // #F4EFE8
    textSecondary: Color(0xFFA9A197),
    textDisabled: Color(0xFF6E675F),
    brandPrimary: AppBrandColors.warmOffWhite, // #F4EFE8
    brandSecondary: Color(0xFFA9A197),
    warmAccent: AppBrandColors.warmTerracotta, // #E07A54
    actionPrimary: AppBrandColors.warmTerracotta, // #E07A54
    onActionPrimary: AppBrandColors.espressoObsidian, // #151311
    actionSecondary: Color(0xFF292521),
    onActionSecondary: AppBrandColors.warmOffWhite, // #F4EFE8
    actionDisabled: Color(0xFF292521),
    onActionDisabled: Color(0xFF6E675F),
    border: Color(0xFF2E2A25),
    divider: Color(0xFF26221E),
    focusRing: AppBrandColors.warmTerracotta, // #E07A54
    navBackground: Color(0xFF1B1815),
    navActiveIndicator: Color(0xFF35251E),
    navActiveLabel: AppBrandColors.warmTerracotta, // #E07A54
    navInactiveLabel: Color(0xFFA9A197),
    statusOverdue: Color(0xFFEB7A7A),
    statusOverdueContainer: Color(0xFF3A2020),
    statusDueToday: Color(0xFFE8B165),
    statusDueTodayContainer: Color(0xFF362A1B),
    statusDueSoon: AppBrandColors.warmTerracotta, // #E07A54
    statusDueSoonContainer: Color(0xFF35251E),
    statusUpcoming: Color(0xFF82B3BA),
    statusUpcomingContainer: Color(0xFF1D2C2E),
    statusCompleted: Color(0xFF6FC097),
    statusCompletedContainer: Color(0xFF1B2F25),
    statusInactive: Color(0xFFA9A197),
    statusInactiveContainer: Color(0xFF292521),
    stateError: Color(0xFFFFB4AB),
    stateErrorContainer: Color(0xFF93000A),
    onStateError: Color(0xFF690005),
    stateInfo: Color(0xFF82B3BA),
    stateInfoContainer: Color(0xFF1D2C2E),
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
