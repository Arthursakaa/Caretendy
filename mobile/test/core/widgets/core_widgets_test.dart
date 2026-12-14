import 'package:caretendy_app/core/constants/app_assets.dart';
import 'package:caretendy_app/core/theme/theme.dart';
import 'package:caretendy_app/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrapWithTheme(Widget child, {ThemeMode mode = ThemeMode.light}) {
  return MaterialApp(
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: mode,
    home: Scaffold(body: SafeArea(child: child)),
  );
}

void main() {
  group('Buttons (PrimaryButton, SecondaryButton, AppTextButton)', () {
    testWidgets('handles tap, disabled, and loading states', (tester) async {
      var tapped = 0;

      await tester.pumpWidget(
        _wrapWithTheme(
          Column(
            children: [
              PrimaryButton(label: 'Save asset', onPressed: () => tapped++),
              SecondaryButton(label: 'Cancel', onPressed: () => tapped += 10),
              AppTextButton(
                label: 'Learn more',
                onPressed: () => tapped += 100,
              ),
              const PrimaryButton(
                label: 'Saving',
                isLoading: true,
                onPressed: null,
              ),
              const PrimaryButton(label: 'Disabled', onPressed: null),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Save asset'));
      await tester.tap(find.text('Cancel'));
      await tester.tap(find.text('Learn more'));
      await tester.tap(find.text('Disabled'));
      await tester.pump();

      expect(tapped, 111);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group(
    'Form Inputs (AppTextField, PasswordField, SearchField, MoneyInputField)',
    () {
      testWidgets('validates inside Form and supports forceErrorText', (
        tester,
      ) async {
        final formKey = GlobalKey<FormState>();

        await tester.pumpWidget(
          _wrapWithTheme(
            Form(
              key: formKey,
              child: Column(
                children: [
                  AppTextField(
                    label: 'Asset name',
                    hintText: 'e.g. ASUS Vivobook',
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Name is required'
                        : null,
                  ),
                  const PasswordField(
                    label: 'Password',
                    forceErrorText: 'Incorrect password',
                  ),
                ],
              ),
            ),
          ),
        );

        expect(formKey.currentState!.validate(), isFalse);
        await tester.pump();

        expect(find.text('Name is required'), findsOneWidget);
        expect(find.text('Incorrect password'), findsOneWidget);

        // Toggle password visibility
        await tester.tap(find.byTooltip('Show password'));
        await tester.pump();
        expect(find.byTooltip('Hide password'), findsOneWidget);
      });

      testWidgets(
        'SearchField shows clear action and MoneyInputField accepts digits',
        (tester) async {
          final searchCtrl = TextEditingController();
          final moneyCtrl = TextEditingController();
          var cleared = false;

          await tester.pumpWidget(
            _wrapWithTheme(
              Column(
                children: [
                  SearchField(
                    controller: searchCtrl,
                    onClear: () => cleared = true,
                  ),
                  MoneyInputField(label: 'Cost', controller: moneyCtrl),
                ],
              ),
            ),
          );

          await tester.enterText(find.byType(TextField).first, 'Laptop');
          await tester.pump();
          expect(find.byTooltip('Clear search'), findsOneWidget);

          await tester.tap(find.byTooltip('Clear search'));
          await tester.pump();
          expect(searchCtrl.text, isEmpty);
          expect(cleared, isTrue);

          await tester.enterText(find.byType(TextField).last, '250000');
          await tester.pump();
          expect(moneyCtrl.text, '250000');
        },
      );
    },
  );

  group('StatusBadge & AppFilterChip', () {
    testWidgets('renders all CareStatus variants with accessible text labels', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          const Wrap(
            children: [
              StatusBadge(status: CareStatus.overdue),
              StatusBadge(status: CareStatus.dueToday),
              StatusBadge(status: CareStatus.dueSoon),
              StatusBadge(status: CareStatus.upcoming),
              StatusBadge(status: CareStatus.completed),
              StatusBadge(status: CareStatus.inactive),
            ],
          ),
        ),
      );

      expect(find.text('Overdue'), findsOneWidget);
      expect(find.text('Due today'), findsOneWidget);
      expect(find.text('Due soon'), findsOneWidget);
      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Inactive'), findsOneWidget);
    });

    testWidgets('AppFilterChip triggers onTap', (tester) async {
      var selected = false;
      await tester.pumpWidget(
        _wrapWithTheme(
          StatefulBuilder(
            builder: (context, setState) => AppFilterChip(
              label: 'Electronics',
              selected: selected,
              onTap: () => setState(() => selected = !selected),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Electronics'));
      await tester.pumpAndSettle();
      expect(selected, isTrue);
    });
  });

  group('Cards & Tiles (AssetCard, ScheduleListTile, CategoryTile)', () {
    testWidgets('AssetCard, ScheduleListTile toggle, and CategoryTile work', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        var assetTapped = false;
        var scheduleCompleted = false;
        var categorySelected = false;

        await tester.pumpWidget(
          _wrapWithTheme(
            StatefulBuilder(
              builder: (context, setState) => ListView(
                padding: AppSpacing.screenAll,
                children: [
                  AssetCard(
                    name: 'MacBook Pro',
                    category: 'Electronics',
                    nextCareLabel: 'Clean fan • Tomorrow',
                    status: CareStatus.dueSoon,
                    onTap: () => assetTapped = true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ScheduleListTile(
                    title: 'Clean AC filter',
                    assetName: 'Living Room AC',
                    dueLabel: 'Due today',
                    status: CareStatus.dueToday,
                    isHighlighted: true,
                    isCompleted: scheduleCompleted,
                    onToggleComplete: (v) =>
                        setState(() => scheduleCompleted = v),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CategoryTile(
                    label: 'Vehicles',
                    icon: Icons.pedal_bike_outlined,
                    selected: categorySelected,
                    onTap: () => setState(() => categorySelected = true),
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.tap(find.text('MacBook Pro'));
        await tester.pump();
        expect(assetTapped, isTrue);

        await tester.tap(
          find.bySemanticsLabel('Mark Clean AC filter as completed'),
        );
        await tester.pumpAndSettle();
        expect(scheduleCompleted, isTrue);
        expect(find.text('Completed'), findsOneWidget);

        await tester.tap(find.text('Vehicles'));
        await tester.pumpAndSettle();
        expect(categorySelected, isTrue);
      } finally {
        semantics.dispose();
      }
    });
  });

  group('Feedback States & ConfirmDialog', () {
    testWidgets('EmptyState, ErrorState, and LoadingState render actions', (
      tester,
    ) async {
      var emptyTapped = false;
      var retried = false;

      await tester.pumpWidget(
        _wrapWithTheme(
          ListView(
            children: [
              EmptyState(
                title: 'No schedules yet',
                message: 'Create a maintenance schedule to stay ahead.',
                icon: Icons.event_available_outlined,
                actionLabel: 'Add schedule',
                onAction: () => emptyTapped = true,
              ),
              ErrorState(
                title: 'Unable to load',
                message: 'Check your connection and try again.',
                onRetry: () => retried = true,
              ),
              const LoadingState(message: 'Loading assets...'),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Add schedule'));
      await tester.tap(find.text('Try again'));
      await tester.pump();

      expect(emptyTapped, isTrue);
      expect(retried, isTrue);
      expect(find.text('Loading assets...'), findsOneWidget);
    });

    testWidgets(
      'ConfirmDialog.show returns true on confirm and false on cancel',
      (tester) async {
        bool? dialogResult;

        await tester.pumpWidget(
          _wrapWithTheme(
            Builder(
              builder: (context) => PrimaryButton(
                label: 'Delete asset',
                isDestructive: true,
                onPressed: () async {
                  dialogResult = await ConfirmDialog.show(
                    context,
                    title: 'Delete asset?',
                    message: 'This removes all linked care schedules.',
                    confirmLabel: 'Delete',
                    isDestructive: true,
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Delete asset'));
        await tester.pumpAndSettle();
        expect(find.text('Delete asset?'), findsOneWidget);

        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(dialogResult, isFalse);

        await tester.tap(find.text('Delete asset'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(dialogResult, isTrue);
      },
    );
  });

  group('Accessibility & Dark Theme checks', () {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        'Core components pass tap target & label guidelines ($mode)',
        (tester) async {
          final semantics = tester.ensureSemantics();
          try {
            await tester.pumpWidget(
              _wrapWithTheme(
                Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: AppSpacing.screenAll,
                        children: [
                          SectionHeader(
                            title: 'Upcoming',
                            trailingLabel: 'See all',
                            onTrailingPressed: () {},
                          ),
                          const SizedBox(height: AppSpacing.md),
                          PrimaryButton(label: 'Add asset', onPressed: () {}),
                          const SizedBox(height: AppSpacing.sm),
                          SecondaryButton(label: 'Cancel', onPressed: () {}),
                          const SizedBox(height: AppSpacing.md),
                          AssetCard(
                            name: 'Sony Camera',
                            category: 'Electronics',
                            status: CareStatus.upcoming,
                            onTap: () {},
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ScheduleListTile(
                            title: 'Clean sensor',
                            assetName: 'Sony Camera',
                            dueLabel: 'In 5 days',
                            status: CareStatus.upcoming,
                            onToggleComplete: (_) {},
                            onTap: () {},
                          ),
                        ],
                      ),
                    ),
                    CaretendyBottomNav(
                      selected: CaretendyNavDestination.assets,
                      onSelected: (_) {},
                    ),
                  ],
                ),
                mode: mode,
              ),
            );
            await tester.pumpAndSettle();

            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
          } finally {
            semantics.dispose();
          }
        },
      );
    }
  });
}
