import 'package:material_ui/material_ui.dart';

/// Navigation destinations for Caretendy's five-tab MVP bottom bar.
enum CaretendyNavDestination { home, assets, schedule, insights, profile }

/// Centralized asset paths for Caretendy branding (Concept B Care Signature),
/// Warm Stone & Terracotta navigation SVGs, and theme-aware illustrations.
abstract final class AppAssets {
  // Branding — Concept B ("The Care Signature")
  static const String brandMarkPng = 'assets/branding/caretendy_brand_mark.png';
  static String brandMarkSvg(Brightness brightness) =>
      brightness == Brightness.dark
      ? 'assets/branding/caretendy_mark_dark.svg'
      : 'assets/branding/caretendy_mark_light.svg';

  // Legacy launcher icon exports (retained until Android adaptive icon update)
  static const String appIconMaster =
      'assets/branding/caretendy_app_icon_master.png';
  static const String adaptiveForeground =
      'assets/branding/caretendy_adaptive_foreground.png';
  static const String monochromeIcon =
      'assets/branding/caretendy_monochrome_icon.png';

  // Navigation icons (crisp vector SVGs in Warm Stone & Terracotta duotone)
  static String navIcon(
    CaretendyNavDestination destination,
    Brightness brightness, {
    bool isActive = true,
  }) {
    final name = switch (destination) {
      CaretendyNavDestination.home => 'nav_home',
      CaretendyNavDestination.assets => 'nav_assets',
      CaretendyNavDestination.schedule => 'nav_schedule',
      CaretendyNavDestination.insights => 'nav_insights',
      CaretendyNavDestination.profile => 'nav_profile',
    };
    if (!isActive) {
      return 'assets/icons/navigation/inactive/$name.svg';
    }
    final isDark = brightness == Brightness.dark;
    final folder = isDark ? 'dark' : 'light';
    final suffix = isDark ? 'dark' : 'light';
    return 'assets/icons/navigation/$folder/${name}_$suffix.svg';
  }

  // Empty states
  static String emptyAssets(Brightness brightness) =>
      brightness == Brightness.dark
      ? 'assets/illustrations/empty_states/empty_assets_dark.png'
      : 'assets/illustrations/empty_states/empty_assets_light.png';

  // Maintenance tools illustration
  static String maintenanceTools(Brightness brightness) =>
      brightness == Brightness.dark
      ? 'assets/illustrations/maintenance/maintenance_tools_dark.png'
      : 'assets/illustrations/maintenance/maintenance_tools.png';

  // Asset illustrations
  static String assetLaptop(Brightness brightness) =>
      brightness == Brightness.dark
      ? 'assets/illustrations/assets/dark/asset_laptop_dark.png'
      : 'assets/illustrations/assets/light/asset_laptop.png';

  static String assetCamera(Brightness brightness) =>
      brightness == Brightness.dark
      ? 'assets/illustrations/assets/dark/asset_camera_dark.png'
      : 'assets/illustrations/assets/light/asset_camera.png';

  static String assetAirConditioner(Brightness brightness) =>
      brightness == Brightness.dark
      ? 'assets/illustrations/assets/dark/asset_air_conditioner_dark.png'
      : 'assets/illustrations/assets/light/asset_air_conditioner.png';

  static String assetBicycle(Brightness brightness) =>
      brightness == Brightness.dark
      ? 'assets/illustrations/assets/dark/asset_bicycle_dark.png'
      : 'assets/illustrations/assets/light/asset_bicycle.png';

  /// Note: Dark variant (`asset_water_dispenser_dark.png`) is not yet exported
  /// in `docs/stitch_handoff`; falls back to the light export until provided.
  static const String assetWaterDispenser =
      'assets/illustrations/assets/light/asset_water_dispenser.png';
}
