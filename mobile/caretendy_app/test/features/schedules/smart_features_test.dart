import 'package:caretendy_app/core/utils/formatters.dart';
import 'package:caretendy_app/features/assets/domain/asset_category.dart';
import 'package:caretendy_app/features/schedules/data/schedule_repository.dart';
import 'package:caretendy_app/features/schedules/domain/maintenance_presets.dart';
import 'package:caretendy_app/features/schedules/presentation/schedules_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Tahap 2 Smart Features', () {
    test('MaintenancePresets provides presets for every AssetCategory', () {
      for (final category in AssetCategory.values) {
        final presets = MaintenancePresets.forCategory(category);
        expect(presets, isNotEmpty, reason: 'Missing presets for $category');
        for (final preset in presets) {
          expect(preset.title.trim(), isNotEmpty);
          expect(preset.intervalSummary, isNotEmpty);
        }
      }
    });

    test('SchedulesProvider.snoozeSchedule shifts due date forward', () async {
      final refDate = DateTime(2026, 12, 14);
      final provider = SchedulesProvider(
        repository: MockScheduleRepository(referenceDate: refDate),
        referenceDate: refDate,
      );
      await provider.loadSchedules();
      final target = provider.allSchedules.firstWhere((s) => s.isActive);
      final baseDate = target.dueDate.isAfter(refDate)
          ? target.dueDate
          : refDate;
      final expected = DateTime(
        baseDate.year,
        baseDate.month,
        baseDate.day,
      ).add(const Duration(days: 3));

      final updated = await provider.snoozeSchedule(target.id, 3);
      expect(updated, isNotNull);
      expect(updated!.dueDate, expected);
    });

    test('AppFormatters.currency formats IDR and selectable currencies', () {
      expect(AppFormatters.currency(150000, currencyCode: 'IDR'), 'Rp150,000');
      expect(AppFormatters.currency(49.5, currencyCode: 'USD'), '\$49.50');
      expect(AppFormatters.currency(25, currencyCode: 'SGD'), 'S\$25.00');
      expect(AppFormatters.currency(80, currencyCode: 'MYR'), 'RM80.00');
      expect(AppFormatters.currency(12, currencyCode: 'EUR'), '€12.00');
    });
  });
}
