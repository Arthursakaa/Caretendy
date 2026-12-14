import 'package:caretendy_app/app/app.dart';
import 'package:caretendy_app/features/assets/data/asset_repository.dart';
import 'package:caretendy_app/features/auth/data/auth_repository.dart';
import 'package:caretendy_app/features/history/data/maintenance_log_repository.dart';
import 'package:caretendy_app/features/schedules/data/schedule_repository.dart';
import 'package:caretendy_app/features/auth/presentation/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AuthProvider unit tests', () {
    test(
      'initializes unauthenticated, registers, signs out, and handles errors',
      () async {
        final provider = AuthProvider(
          repository: MockAuthRepository(simulatedDelay: Duration.zero),
        );

        expect(provider.status, AuthStatus.unknown);
        await provider.initialize();
        expect(provider.status, AuthStatus.unauthenticated);
        expect(provider.user, isNull);

        // Duplicate email fails with safe message and field error
        final duplicateOk = await provider.register(
          name: 'Arthur Saka',
          email: 'taken@caretendy.app',
          password: 'password123',
        );
        expect(duplicateOk, isFalse);
        expect(provider.status, AuthStatus.unauthenticated);
        expect(provider.errorMessage, isNotNull);
        expect(provider.emailFieldError, isNotNull);

        // Valid register authenticates
        final registerOk = await provider.register(
          name: 'Arthur Saka',
          email: 'arthur@caretendy.app',
          password: 'password123',
        );
        expect(registerOk, isTrue);
        expect(provider.status, AuthStatus.authenticated);
        expect(provider.user?.name, 'Arthur Saka');
        expect(provider.user?.initials, 'AS');

        // Sign out returns to unauthenticated
        await provider.signOut();
        expect(provider.status, AuthStatus.unauthenticated);
        expect(provider.user, isNull);

        // Invalid credentials rejected
        final badSignIn = await provider.signIn(
          email: 'invalid@caretendy.app',
          password: 'password123',
        );
        expect(badSignIn, isFalse);
        expect(provider.errorMessage, isNotNull);
      },
    );
  });

  group('Milestone 5 Auth & 5-Tab Navigation Flow', () {
    testWidgets(
      'Splash -> Welcome -> Register -> 5-Tab Shell -> Profile Sign Out -> Sign In',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpWidget(
            CaretendyApp(
              initialThemeMode: ThemeMode.light,
              authRepository: MockAuthRepository(simulatedDelay: Duration.zero),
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

          // Redirected from Splash to Welcome
          expect(find.text('Keep what matters in good shape.'), findsOneWidget);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

          // Open Register
          await tester.tap(
            find.byKey(const ValueKey<String>('welcome-get-started-btn')),
          );
          await tester.pumpAndSettle();
          expect(find.text('Create your account'), findsOneWidget);

          // Submit empty form -> validation errors
          final registerSubmitBtn = find.byKey(
            const ValueKey<String>('register-submit-btn'),
          );
          await tester.ensureVisible(registerSubmitBtn);
          await tester.tap(registerSubmitBtn);
          await tester.pumpAndSettle();
          expect(find.text('Enter your full name.'), findsOneWidget);

          // Fill valid registration
          final nameField = find.byKey(
            const ValueKey<String>('register-name-field'),
          );
          await tester.ensureVisible(nameField);
          await tester.enterText(nameField, 'Arthur Saka');
          await tester.enterText(
            find.byKey(const ValueKey<String>('register-email-field')),
            'arthur@caretendy.app',
          );
          await tester.enterText(
            find.byKey(const ValueKey<String>('register-password-field')),
            'password123',
          );
          await tester.enterText(
            find.byKey(
              const ValueKey<String>('register-confirm-password-field'),
            ),
            'password123',
          );
          await tester.ensureVisible(registerSubmitBtn);
          await tester.tap(registerSubmitBtn);
          await tester.pumpAndSettle();

          // Post-registration -> Interactive Visual App Guide with Skip
          final skipGuideBtn = find.byKey(
            const ValueKey<String>('guide-skip-btn'),
          );
          expect(skipGuideBtn, findsOneWidget);
          expect(find.text('Track every asset & warranty'), findsOneWidget);
          await tester.tap(skipGuideBtn);
          await tester.pumpAndSettle();

          // Authenticated -> Home Dashboard tab
          expect(find.text('Active Assets'), findsOneWidget);
          expect(find.text('Next action'), findsOneWidget);

          // Navigate across 5 tabs
          await tester.tap(find.byKey(const ValueKey<String>('nav-assets')));
          await tester.pumpAndSettle();
          expect(find.text('4 personal items'), findsOneWidget);

          await tester.tap(find.byKey(const ValueKey<String>('nav-schedule')));
          await tester.pumpAndSettle();
          expect(find.text('Clean camera sensor'), findsOneWidget);

          await tester.tap(find.byKey(const ValueKey<String>('nav-insights')));
          await tester.pumpAndSettle();
          expect(find.text('TOTAL CARE SPENDING'), findsOneWidget);

          await tester.tap(find.byKey(const ValueKey<String>('nav-profile')));
          await tester.pumpAndSettle();
          expect(find.text('Arthur Saka'), findsOneWidget);
          expect(find.text('arthur@caretendy.app'), findsOneWidget);

          // Switch theme to Dark on Profile
          await tester.tap(find.text('Dark'));
          await tester.pumpAndSettle();

          // Sign out with confirmation dialog
          final signOutBtn = find.byKey(
            const ValueKey<String>('profile-sign-out-btn'),
          );
          await tester.scrollUntilVisible(
            signOutBtn,
            200,
            scrollable: find.byType(Scrollable).last,
          );
          await tester.tap(signOutBtn);
          await tester.pumpAndSettle();
          expect(find.text('Sign out of Caretendy?'), findsOneWidget);

          await tester.tap(find.text('Sign out').last);
          await tester.pumpAndSettle();
          expect(find.text('Keep what matters in good shape.'), findsOneWidget);

          // Open Sign In & test invalid then valid credentials
          await tester.tap(
            find.byKey(const ValueKey<String>('welcome-sign-in-btn')),
          );
          await tester.pumpAndSettle();
          expect(find.text('Welcome back'), findsOneWidget);

          await tester.enterText(
            find.byKey(const ValueKey<String>('sign-in-email-field')),
            'invalid@caretendy.app',
          );
          await tester.enterText(
            find.byKey(const ValueKey<String>('sign-in-password-field')),
            'password123',
          );
          await tester.tap(
            find.byKey(const ValueKey<String>('sign-in-submit-btn')),
          );
          await tester.pumpAndSettle();
          expect(
            find.text(
              'Invalid email or password. Please check your credentials and try again.',
            ),
            findsOneWidget,
          );

          await tester.enterText(
            find.byKey(const ValueKey<String>('sign-in-email-field')),
            'arthur@caretendy.app',
          );
          await tester.tap(
            find.byKey(const ValueKey<String>('sign-in-submit-btn')),
          );
          await tester.pumpAndSettle();
          expect(find.text('Active Assets'), findsOneWidget);
        } finally {
          semantics.dispose();
        }
      },
    );
  });
}
