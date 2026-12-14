import 'package:caretendy_app/app/app.dart';
import 'package:caretendy_app/app/app_routes.dart';
import 'package:caretendy_app/core/utils/formatters.dart';
import 'package:caretendy_app/features/assets/data/asset_repository.dart';
import 'package:caretendy_app/features/assets/domain/asset_category.dart';
import 'package:caretendy_app/features/auth/data/auth_repository.dart';
import 'package:caretendy_app/features/auth/domain/auth_user.dart';
import 'package:caretendy_app/features/history/data/maintenance_log_repository.dart';
import 'package:caretendy_app/features/history/domain/maintenance_log.dart';
import 'package:caretendy_app/features/history/presentation/history_provider.dart';
import 'package:caretendy_app/features/schedules/data/schedule_repository.dart';
import 'package:caretendy_app/features/schedules/domain/maintenance_presets.dart';
import 'package:caretendy_app/features/schedules/presentation/schedules_provider.dart';
import 'package:flutter/widgets.dart';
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

    test('HistoryProvider.spendingSeries supports 6M, 1Y, and All ranges', () async {
      final refDate = DateTime(2026, 12, 15);
      final repo = MockMaintenanceLogRepository(
        simulatedDelay: Duration.zero,
        initialLogs: [
          MaintenanceLog(
            id: 'l-2025',
            assetId: 'a1',
            assetName: 'Road Bike',
            title: 'Annual overhaul',
            performedDate: DateTime(2025, 5, 10),
            cost: 400000,
          ),
          MaintenanceLog(
            id: 'l-2026-feb',
            assetId: 'a1',
            assetName: 'Road Bike',
            title: 'Brake pads',
            performedDate: DateTime(2026, 2, 14),
            cost: 150000,
          ),
          MaintenanceLog(
            id: 'l-2026-dec',
            assetId: 'a1',
            assetName: 'Road Bike',
            title: 'Chain lube',
            performedDate: DateTime(2026, 12, 10),
            cost: 75000,
          ),
        ],
      );
      final provider = HistoryProvider(repository: repo, referenceDate: refDate);
      await provider.loadLogs();

      // Default 6M
      expect(provider.spendingRange, SpendingRange.sixMonths);
      expect(provider.spendingSeries.length, 6);
      expect(provider.spendingSeries.last.total, 75000);

      // 1Y (12 months)
      provider.setSpendingRange(SpendingRange.oneYear);
      expect(provider.spendingSeries.length, 12);
      expect(
        provider.spendingSeries.fold<int>(0, (s, p) => s + p.total),
        225000,
      );

      // All (yearly buckets across 2025 & 2026)
      provider.setSpendingRange(SpendingRange.allTime);
      expect(provider.spendingSeries.length, 2);
      expect(provider.spendingSeries.first.label, '2025');
      expect(provider.spendingSeries.first.total, 400000);
      expect(provider.spendingSeries.last.label, '2026');
      expect(provider.spendingSeries.last.total, 225000);
    });

    testWidgets(
      'Home Care Health Ring shows em-dash instead of 100% when 0 active assets',
      (tester) async {
        await tester.pumpWidget(
          CaretendyApp(
            useMockData: true,
            initialLocation: AppRoutes.home,
            authRepository: MockAuthRepository(
              simulatedDelay: Duration.zero,
              initialUser: const AuthUser(
                id: 'u1',
                name: 'Arthur Saka',
                email: 'arthur@caretendy.app',
              ),
            ),
            assetRepository: MockAssetRepository(
              simulatedDelay: Duration.zero,
              initialItems: const [],
            ),
            scheduleRepository: MockScheduleRepository(
              simulatedDelay: Duration.zero,
              initialSchedules: const [],
            ),
            historyRepository: MockMaintenanceLogRepository(
              simulatedDelay: Duration.zero,
              initialLogs: const [],
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey<String>('home-health-ring')), findsOneWidget);
        expect(find.text('—'), findsOneWidget);
        expect(find.text('100%'), findsNothing);
        expect(find.text('Add an asset to start tracking'), findsOneWidget);
      },
    );

    testWidgets(
      'AppGuideScreen opens from Profile, walks through all 4 simulations, and finishes',
      (tester) async {
        await tester.pumpWidget(
          CaretendyApp(
            useMockData: true,
            initialLocation: AppRoutes.home,
            authRepository: MockAuthRepository(
              simulatedDelay: Duration.zero,
              initialUser: const AuthUser(
                id: 'u1',
                name: 'Arthur Saka',
                email: 'arthur@caretendy.app',
              ),
            ),
            assetRepository: MockAssetRepository(simulatedDelay: Duration.zero),
            scheduleRepository: MockScheduleRepository(
              simulatedDelay: Duration.zero,
            ),
            historyRepository: MockMaintenanceLogRepository(
              simulatedDelay: Duration.zero,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey<String>('nav-profile')));
        await tester.pumpAndSettle();

        final guideRow = find.byKey(const ValueKey<String>('profile-guide-row'));
        await tester.scrollUntilVisible(
          guideRow,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -140));
        await tester.pumpAndSettle();
        await tester.tap(guideRow);
        await tester.pumpAndSettle();

        expect(find.text('1 of 4'), findsOneWidget);
        expect(find.text('Track every asset & warranty'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey<String>('guide-next-btn')));
        await tester.pumpAndSettle();
        expect(find.text('2 of 4'), findsOneWidget);
        expect(find.text('See what needs care next'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey<String>('guide-next-btn')));
        await tester.pumpAndSettle();
        expect(find.text('3 of 4'), findsOneWidget);
        expect(find.text('Complete or snooze in one tap'), findsOneWidget);

        // Try interactive Done simulation inside slide 3
        await tester.tap(find.byKey(const ValueKey<String>('guide-try-done')));
        await tester.pumpAndSettle();
        expect(find.text('Logged to Care History'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey<String>('guide-next-btn')));
        await tester.pumpAndSettle();
        expect(find.text('4 of 4'), findsOneWidget);
        expect(find.text('Start using Caretendy'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey<String>('guide-next-btn')));
        await tester.pumpAndSettle();
        expect(find.text('App guide & walkthrough'), findsOneWidget);
      },
    );
  });
}
