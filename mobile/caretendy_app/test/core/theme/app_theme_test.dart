import 'package:caretendy_app/app/app.dart';
import 'package:caretendy_app/core/constants/app_assets.dart';
import 'package:caretendy_app/core/theme/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppColors v1.2 tokens', () {
    test('Light theme matches approved Slate & Porcelain tokens', () {
      expect(AppColors.light.background, const Color(0xFFF0F0DB));
      expect(AppColors.light.surface, const Color(0xFFFFFFFF));
      expect(AppColors.light.surfaceElevated, const Color(0xFFF7F7ED));
      expect(AppColors.light.textPrimary, const Color(0xFF30364F));
      expect(AppColors.light.textSecondary, const Color(0xFF596174));
      expect(AppColors.light.brandPrimary, const Color(0xFF30364F));
      expect(AppColors.light.brandSecondary, const Color(0xFFACBAC4));
      expect(AppColors.light.warmAccent, const Color(0xFFE1D9BC));
      expect(AppColors.light.border, const Color(0xFFD8D8C9));
    });

    test('Dark theme matches approved Warm Slate layered charcoal tokens', () {
      expect(AppColors.dark.background, const Color(0xFF191B23));
      expect(AppColors.dark.surface, const Color(0xFF242731));
      expect(AppColors.dark.surfaceElevated, const Color(0xFF2D303B));
      expect(AppColors.dark.surfaceHigh, const Color(0xFF393A43));
      expect(AppColors.dark.surfaceWarm, const Color(0xFF3C3A34));
      expect(AppColors.dark.textPrimary, const Color(0xFFF0F0DB));
      expect(AppColors.dark.textSecondary, const Color(0xFFACBAC4));
      expect(AppColors.dark.warmAccent, const Color(0xFFE1D9BC));
      expect(AppColors.dark.border, const Color(0xFF50535E));
      // Guard against superseded dark navy background (#171D24)
      expect(AppColors.dark.background, isNot(const Color(0xFF171D24)));
    });

    test('ThemeExtension copyWith and lerp work cleanly', () {
      final copied = AppColors.light.copyWith(background: Colors.black);
      expect(copied.background, Colors.black);
      expect(copied.surface, AppColors.light.surface);

      final lerpedStart = AppColors.light.lerp(AppColors.dark, 0.0);
      final lerpedEnd = AppColors.light.lerp(AppColors.dark, 1.0);
      expect(lerpedStart.background, AppColors.light.background);
      expect(lerpedEnd.background, AppColors.dark.background);
    });
  });

  group('ThemeProvider', () {
    test('defaults to ThemeMode.system and notifies only on change', () {
      final provider = ThemeProvider();
      var notifications = 0;
      provider.addListener(() => notifications++);

      expect(provider.themeMode, ThemeMode.system);
      expect(provider.isSystem, isTrue);

      provider.setThemeMode(ThemeMode.system);
      expect(notifications, 0);

      provider.setThemeMode(ThemeMode.dark);
      expect(provider.isDark, isTrue);
      expect(notifications, 1);

      provider.toggleLightDark(Brightness.dark);
      expect(provider.isLight, isTrue);
      expect(notifications, 2);
    });
  });

  group('AppAssets', () {
    test('resolves theme-aware SVG navigation icon paths', () {
      expect(
        AppAssets.navIcon(CaretendyNavDestination.home, Brightness.light),
        'assets/icons/navigation/light/nav_home_light.svg',
      );
      expect(
        AppAssets.navIcon(CaretendyNavDestination.schedule, Brightness.dark),
        'assets/icons/navigation/dark/nav_schedule_dark.svg',
      );
    });
  });

  group('CaretendyApp & DesignSystemPreviewScreen', () {
    testWidgets(
      'renders Light and toggles to Dark theme with accessible targets',
      (WidgetTester tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpWidget(
            const CaretendyApp(initialThemeMode: ThemeMode.light),
          );
          await tester.pumpAndSettle();

          expect(find.text('Light Theme — Slate & Porcelain'), findsOneWidget);
          expect(
            find.byKey(const ValueKey<String>('nav-home')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey<String>('nav-profile')),
            findsOneWidget,
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

          await tester.tap(
            find.byKey(const ValueKey<String>('theme-toggle-button')),
          );
          await tester.pumpAndSettle();

          expect(find.text('Dark Theme — Warm Slate'), findsOneWidget);
        } finally {
          semantics.dispose();
        }
      },
    );
  });
}
