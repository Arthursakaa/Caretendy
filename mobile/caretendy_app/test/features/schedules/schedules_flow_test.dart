import 'package:caretendy_app/app/app.dart';
import 'package:caretendy_app/features/assets/data/asset_repository.dart';
import 'package:caretendy_app/features/auth/data/auth_repository.dart';
import 'package:caretendy_app/features/auth/domain/auth_user.dart';
import 'package:caretendy_app/features/history/data/maintenance_log_repository.dart';
import 'package:caretendy_app/features/schedules/data/schedule_repository.dart';
import 'package:caretendy_app/features/schedules/domain/maintenance_schedule.dart';
import 'package:caretendy_app/features/schedules/presentation/schedules_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('MaintenanceSchedule recurrence clamping', () {
    test(
      'monthly recurrence clamps Jan 31 -> Feb 28 (non-leap) and Feb 29 (leap)',
      () {
        final nonLeap = MaintenanceSchedule(
          id: 's1',
          assetId: 'a1',
          assetName: 'Laptop',
          title: 'Check',
          dueDate: DateTime(2026, 1, 31),
          recurrenceType: RecurrenceType.monthly,
          recurrenceInterval: 1,
        );
        expect(nonLeap.computeNextDueDate(), DateTime(2026, 2, 28));

        final leap = nonLeap.copyWith(dueDate: DateTime(2028, 1, 31));
        expect(leap.computeNextDueDate(), DateTime(2028, 2, 29));
      },
    );

    test('yearly recurrence clamps Feb 29 -> Feb 28 in non-leap year', () {
      final leapDay = MaintenanceSchedule(
        id: 's2',
        assetId: 'a1',
        assetName: 'Laptop',
        title: 'Annual service',
        dueDate: DateTime(2024, 2, 29),
        recurrenceType: RecurrenceType.yearly,
        recurrenceInterval: 1,
      );
      expect(leapDay.computeNextDueDate(), DateTime(2025, 2, 28));
    });
  });

  group('SchedulesProvider unit tests', () {
    test(
      'groups schedules, completes recurring vs one-time, and deactivates',
      () async {
        final refDate = DateTime(2026, 12, 14);
        final provider = SchedulesProvider(
          repository: MockScheduleRepository(
            simulatedDelay: Duration.zero,
            referenceDate: refDate,
          ),
          referenceDate: refDate,
        );

        await provider.loadSchedules();
        expect(provider.overdueSchedules.length, 1);
        expect(provider.todaySchedules.length, 1);
        expect(provider.upcomingSchedules.length, 2);

        // Complete one-time overdue schedule -> creates log + becomes inactive
        final oneTimeId = provider.overdueSchedules.first.id;
        final oneTimeResult = await provider.completeSchedule(
          oneTimeId,
          ScheduleCompletionInput(
            performedDate: refDate,
            actualCost: 120000,
            providerName: 'Sony Center',
          ),
        );
        expect(oneTimeResult, isNotNull);
        expect(oneTimeResult!.updatedSchedule.isActive, isFalse);
        expect(provider.completedLogs.length, 1);
        expect(provider.inactiveSchedules.length, 1);

        // Complete recurring schedule -> advances due date + stays active
        final recurring = provider.todaySchedules.first;
        final priorDue = recurring.dueDate;
        final recurringResult = await provider.completeSchedule(
          recurring.id,
          ScheduleCompletionInput(performedDate: refDate),
        );
        expect(recurringResult, isNotNull);
        expect(recurringResult!.updatedSchedule.isActive, isTrue);
        expect(
          recurringResult.updatedSchedule.dueDate.isAfter(priorDue),
          isTrue,
        );
        expect(provider.completedLogs.length, 2);
      },
    );
  });

  group('Milestone 7 Schedule List, Add & Completion Flow', () {
    testWidgets(
      'Schedule tab filters -> Add Schedule -> Schedule Detail -> Complete & Log',
      (tester) async {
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

          // Navigate to Schedule tab
          await tester.tap(find.byKey(const ValueKey<String>('nav-schedule')));
          await tester.pumpAndSettle();

          expect(find.text('Clean camera sensor'), findsOneWidget);
          expect(find.text('Check tire pressure'), findsOneWidget);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

          // Filter by Today
          await tester.tap(
            find.byKey(const ValueKey<String>('schedule-filter-today')),
          );
          await tester.pumpAndSettle();
          expect(find.text('Check tire pressure'), findsOneWidget);
          expect(find.text('Clean camera sensor'), findsNothing);

          // Reset filter to All
          await tester.tap(
            find.byKey(const ValueKey<String>('schedule-filter-all')),
          );
          await tester.pumpAndSettle();

          // Add new schedule
          await tester.tap(
            find.byKey(const ValueKey<String>('schedule-add-btn')),
          );
          await tester.pumpAndSettle();
          expect(find.text('Add Schedule'), findsOneWidget);

          await tester.enterText(
            find.byKey(const ValueKey<String>('schedule-title-field')),
            'Replace thermal paste',
          );
          await tester.tap(
            find.byKey(const ValueKey<String>('save-schedule-btn')),
          );
          await tester.pumpAndSettle();

          // Tap Clean camera sensor -> Schedule Detail -> Complete maintenance
          await tester.tap(find.text('Clean camera sensor'));
          await tester.pumpAndSettle();
          expect(find.text('Schedule Detail'), findsOneWidget);

          final completeBtn = find.byKey(
            const ValueKey<String>('schedule-complete-btn'),
          );
          await tester.scrollUntilVisible(
            completeBtn,
            200,
            scrollable: find.byType(Scrollable).last,
          );
          await tester.tap(completeBtn);
          await tester.pumpAndSettle();
          expect(find.text('Complete Maintenance'), findsOneWidget);
          expect(
            find.textContaining('creates a maintenance log'),
            findsOneWidget,
          );

          await tester.tap(
            find.byKey(const ValueKey<String>('confirm-complete-schedule-btn')),
          );
          await tester.pumpAndSettle();

          // Returned to Schedule list and one-time overdue item is now inactive
          expect(find.text('Clean camera sensor'), findsNothing);
        } finally {
          semantics.dispose();
        }
      },
    );
  });
}
