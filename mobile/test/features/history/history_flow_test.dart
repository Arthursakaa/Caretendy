import 'package:caretendy_app/app/app.dart';
import 'package:caretendy_app/features/assets/data/asset_repository.dart';
import 'package:caretendy_app/features/auth/data/auth_repository.dart';
import 'package:caretendy_app/features/auth/domain/auth_user.dart';
import 'package:caretendy_app/features/history/data/maintenance_log_repository.dart';
import 'package:caretendy_app/features/history/domain/maintenance_log.dart';
import 'package:caretendy_app/features/history/presentation/history_provider.dart';
import 'package:caretendy_app/features/schedules/data/schedule_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('HistoryProvider unit tests', () {
    test('calculates total & monthly spending, filters by asset, and supports CRUD', () async {
      final refDate = DateTime(2026, 12, 14);
      final provider = HistoryProvider(
        repository: MockMaintenanceLogRepository(simulatedDelay: Duration.zero),
        referenceDate: refDate,
      );

      await provider.loadLogs();
      expect(provider.logCount, 3);
      expect(provider.totalSpending, 355000);
      expect(provider.currentMonthSpending, 85000);

      // Filter by laptop asset
      provider.setSelectedAssetId('asset-laptop-1');
      expect(provider.logCount, 1);
      expect(provider.totalSpending, 150000);
      provider.setSelectedAssetId(null);

      // Create manual log
      final created = await provider.createLog(
        MaintenanceLogInput(
          assetId: 'asset-laptop-1',
          assetName: 'ASUS Vivobook Laptop',
          title: 'SSD upgrade',
          performedDate: refDate,
          cost: 450000,
          providerName: 'Self',
        ),
      );
      expect(created, isNotNull);
      expect(provider.logCount, 4);
      expect(provider.totalSpending, 805000);
      expect(provider.currentMonthSpending, 535000);

      // Update log
      final updated = await provider.updateLog(
        created!.id,
        MaintenanceLogInput(
          assetId: 'asset-laptop-1',
          assetName: 'ASUS Vivobook Laptop',
          title: 'NVMe SSD upgrade',
          performedDate: refDate,
          cost: 500000,
        ),
      );
      expect(updated?.title, 'NVMe SSD upgrade');
      expect(provider.totalSpending, 855000);

      // Delete log
      await provider.deleteLog(created.id);
      expect(provider.logCount, 3);
      expect(provider.totalSpending, 355000);
    });
  });

  group('Milestone 8 Insights & Maintenance History Flow', () {
    testWidgets(
      'Insights tab -> Filter by asset -> Add manual log -> Detail -> Edit -> Delete',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 2856);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpWidget(
            CaretendyApp(
              initialThemeMode: ThemeMode.light,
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
              ),
              scheduleRepository: MockScheduleRepository(
                simulatedDelay: Duration.zero,
              ),
              historyRepository: MockMaintenanceLogRepository(
                simulatedDelay: Duration.zero,
              ),
            ),
          );
          await tester.pumpAndSettle();

          // Navigate to Insights tab
          await tester.tap(find.byKey(const ValueKey<String>('nav-insights')));
          await tester.pumpAndSettle();

          expect(find.text('Rp355,000'), findsOneWidget);
          expect(find.text('Care History'), findsOneWidget);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

          // Filter by Polygon Bicycle (first asset chip)
          await tester.tap(
            find.byKey(const ValueKey<String>('history-filter-asset-bike-2')),
          );
          await tester.pumpAndSettle();
          expect(find.text('Rp85,000'), findsWidgets);
          expect(find.text('Routine fan & vent cleaning'), findsNothing);

          // Reset filter to All assets
          await tester.tap(
            find.byKey(const ValueKey<String>('history-filter-all')),
          );
          await tester.pumpAndSettle();

          // Tap + Log care -> add manual log
          await tester.tap(
            find.byKey(const ValueKey<String>('history-add-log-btn')),
          );
          await tester.pumpAndSettle();
          expect(find.text('Log Maintenance'), findsOneWidget);

          await tester.enterText(
            find.byKey(const ValueKey<String>('log-title-field')),
            'Battery replacement',
          );
          await tester.enterText(
            find.byKey(const ValueKey<String>('log-cost-field')),
            '200000',
          );
          await tester.tap(find.byKey(const ValueKey<String>('save-log-btn')));
          await tester.pumpAndSettle();

          // Returned to Insights -> total spending updated to Rp555,000
          expect(find.text('Rp555,000'), findsOneWidget);

          // Open log detail
          final batteryCard = find.text('Battery replacement');
          await tester.scrollUntilVisible(
            batteryCard,
            240,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
          await tester.pumpAndSettle();
          await tester.tap(batteryCard);
          await tester.pumpAndSettle();
          expect(find.text('Care Log Detail'), findsOneWidget);

          // Overflow -> Delete log -> ConfirmDialog
          await tester.tap(
            find.byKey(const ValueKey<String>('log-detail-overflow')),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Delete log'));
          await tester.pumpAndSettle();
          expect(find.text('Delete maintenance log?'), findsOneWidget);

          await tester.tap(find.text('Delete'));
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(
            find.text('Rp355,000'),
            -240,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text('Rp355,000'), findsOneWidget);
        } finally {
          semantics.dispose();
        }
      },
    );
  });
}
