import '../../assets/domain/asset_category.dart';
import 'maintenance_schedule.dart';

/// A suggested maintenance schedule template tailored to an [AssetCategory].
class MaintenancePreset {
  const MaintenancePreset({
    required this.title,
    required this.recurrenceType,
    required this.recurrenceInterval,
    required this.defaultDueDaysFromNow,
    this.notes,
  });

  final String title;
  final RecurrenceType recurrenceType;
  final int recurrenceInterval;
  final int defaultDueDaysFromNow;
  final String? notes;

  String get intervalSummary {
    if (recurrenceType == RecurrenceType.none) return 'One-time';
    final unit = switch (recurrenceType) {
      RecurrenceType.none => '',
      RecurrenceType.weekly => recurrenceInterval == 1 ? 'week' : 'weeks',
      RecurrenceType.monthly => recurrenceInterval == 1 ? 'month' : 'months',
      RecurrenceType.yearly => recurrenceInterval == 1 ? 'year' : 'years',
    };
    return 'Every $recurrenceInterval $unit';
  }
}

/// Curated, practical English care presets grouped by [AssetCategory].
abstract final class MaintenancePresets {
  static List<MaintenancePreset> forCategory(AssetCategory category) {
    return switch (category) {
      AssetCategory.electronics => const [
        MaintenancePreset(
          title: 'Clean cooling fans & vents',
          recurrenceType: RecurrenceType.monthly,
          recurrenceInterval: 6,
          defaultDueDaysFromNow: 30,
          notes: 'Remove dust buildup from air intakes and exhaust vents.',
        ),
        MaintenancePreset(
          title: 'Backup data & update firmware',
          recurrenceType: RecurrenceType.monthly,
          recurrenceInterval: 3,
          defaultDueDaysFromNow: 14,
          notes: 'Verify cloud/external backup and install security updates.',
        ),
        MaintenancePreset(
          title: 'Inspect battery health',
          recurrenceType: RecurrenceType.monthly,
          recurrenceInterval: 6,
          defaultDueDaysFromNow: 30,
        ),
      ],
      AssetCategory.vehicle => const [
        MaintenancePreset(
          title: 'Engine oil & filter change',
          recurrenceType: RecurrenceType.monthly,
          recurrenceInterval: 3,
          defaultDueDaysFromNow: 30,
          notes: 'Replace engine oil, check filter, and top up fluids.',
        ),
        MaintenancePreset(
          title: 'Brake & tire pressure check',
          recurrenceType: RecurrenceType.monthly,
          recurrenceInterval: 1,
          defaultDueDaysFromNow: 14,
          notes: 'Check tire PSI, tread wear, and brake pad thickness.',
        ),
        MaintenancePreset(
          title: 'Annual full service',
          recurrenceType: RecurrenceType.yearly,
          recurrenceInterval: 1,
          defaultDueDaysFromNow: 60,
        ),
      ],
      AssetCategory.appliances => const [
        MaintenancePreset(
          title: 'Clean filter & evaporator coil',
          recurrenceType: RecurrenceType.monthly,
          recurrenceInterval: 3,
          defaultDueDaysFromNow: 14,
          notes: 'Wash air filter and inspect coil for optimal cooling.',
        ),
        MaintenancePreset(
          title: 'Descale & sanitize unit',
          recurrenceType: RecurrenceType.monthly,
          recurrenceInterval: 6,
          defaultDueDaysFromNow: 30,
        ),
        MaintenancePreset(
          title: 'Power cord & safety check',
          recurrenceType: RecurrenceType.yearly,
          recurrenceInterval: 1,
          defaultDueDaysFromNow: 60,
        ),
      ],
      AssetCategory.furniture => const [
        MaintenancePreset(
          title: 'Condition wood or leather surface',
          recurrenceType: RecurrenceType.monthly,
          recurrenceInterval: 6,
          defaultDueDaysFromNow: 30,
        ),
        MaintenancePreset(
          title: 'Tighten joints & fasteners',
          recurrenceType: RecurrenceType.yearly,
          recurrenceInterval: 1,
          defaultDueDaysFromNow: 60,
        ),
      ],
      AssetCategory.tools => const [
        MaintenancePreset(
          title: 'Clean & lubricate moving parts',
          recurrenceType: RecurrenceType.monthly,
          recurrenceInterval: 3,
          defaultDueDaysFromNow: 14,
        ),
        MaintenancePreset(
          title: 'Inspect blades & battery pack',
          recurrenceType: RecurrenceType.monthly,
          recurrenceInterval: 6,
          defaultDueDaysFromNow: 30,
        ),
      ],
      AssetCategory.other => const [
        MaintenancePreset(
          title: 'General inspection & cleaning',
          recurrenceType: RecurrenceType.monthly,
          recurrenceInterval: 3,
          defaultDueDaysFromNow: 14,
        ),
        MaintenancePreset(
          title: 'Annual condition check',
          recurrenceType: RecurrenceType.yearly,
          recurrenceInterval: 1,
          defaultDueDaysFromNow: 60,
        ),
      ],
    };
  }
}
