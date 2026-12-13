import 'package:caretendy_app/app/app.dart';
import 'package:caretendy_app/core/constants/app_assets.dart';
import 'package:caretendy_app/core/theme/design_system_preview.dart';
import 'package:caretendy_app/core/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppColors v2.0 — Warm Stone & Terracotta ("Tactile Logbook")', () {
    test('Light theme matches Warm Alabaster & Terracotta tokens', () {
      expect(AppColors.light.background, const Color(0xFFF6F4F0));
      expect(AppColors.light.surface, const Color(0xFFFFFFFF));
      expect(AppColors.light.surfaceElevated, const Color(0xFFEFECE6));
      expect(AppColors.light.surfaceWarm, const Color(0xFFF6E7E0));
      expect(AppColors.light.textPrimary, const Color(0xFF1F2421));
      expect(AppColors.light.textSecondary, const Color(0xFF5C615D));
      expect(AppColors.light.warmAccent, const Color(0xFFC4623D));
      expect(AppColors.light.border, const Color(0xFFEAE5DD));
    });

    test('Dark theme matches Warm Espresso Obsidian & Terracotta tokens', () {
      expect(AppColors.dark.background, const Color(0xFF151311));
      expect(AppColors.dark.surface, const Color(0xFF1F1C19));
      expect(AppColors.dark.surfaceElevated, const Color(0xFF292521));
      expect(AppColors.dark.surfaceHigh, const Color(0xFF332E29));
      expect(AppColors.dark.surfaceWarm, const Color(0xFF35251E));
      expect(AppColors.dark.textPrimary, const Color(0xFFF4EFE8));
      expect(AppColors.dark.textSecondary, const Color(0xFFA9A197));
      expect(AppColors.dark.warmAccent, const Color(0xFFE07A54));
      expect(AppColors.dark.border, const Color(0xFF2E2A25));
    });

    test(
      'Typography uses BricolageGrotesque for headings and Onest for body',
      () {
        expect(AppTypography.displayMobile.fontFamily, 'BricolageGrotesque');
        expect(AppTypography.title.fontFamily, 'BricolageGrotesque');
        expect(AppTypography.body.fontFamily, 'Onest');
        expect(AppTypography.label.fontFamily, 'Onest');
      },
    );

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
    test('resolves theme-aware Concept B brand mark and nav SVG paths', () {
      expect(
        AppAssets.brandMarkSvg(Brightness.light),
        'assets/branding/caretendy_mark_light.svg',
      );
      expect(
        AppAssets.brandMarkSvg(Brightness.dark),
        'assets/branding/caretendy_mark_dark.svg',
      );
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
      'renders Light, toggles to Dark, and passes accessibility guidelines',
      (WidgetTester tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpWidget(
            const CaretendyApp(
              initialThemeMode: ThemeMode.light,
              home: DesignSystemPreviewScreen(),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            find.text('Light — Warm Alabaster & Terracotta'),
            findsOneWidget,
          );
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

          expect(
            find.text('Dark — Warm Espresso Obsidian & Terracotta'),
            findsOneWidget,
          );

          // Open branded splash preview
          await tester.tap(
            find.byKey(const ValueKey<String>('splash-preview-button')),
          );
          await tester.pumpAndSettle();
          expect(find.text('Keep What Matters in Good Shape.'), findsOneWidget);
        } finally {
          semantics.dispose();
        }
      },
    );
  });
}
