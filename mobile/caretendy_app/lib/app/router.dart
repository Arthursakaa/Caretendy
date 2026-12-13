import 'package:go_router/go_router.dart';

import '../core/theme/design_system_preview.dart';
import '../features/auth/presentation/auth_provider.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/sign_in_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/presentation/screens/welcome_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import 'app_routes.dart';
import 'main_shell_screen.dart';
import 'tab_placeholder_screens.dart';

/// Builds Caretendy's declarative [GoRouter] synchronized with [AuthProvider].
GoRouter createAppRouter(
  AuthProvider authProvider, {
  String initialLocation = AppRoutes.splash,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: authProvider,
    redirect: (context, state) {
      final status = authProvider.status;
      final location = state.matchedLocation;

      const authRoutes = <String>{
        AppRoutes.welcome,
        AppRoutes.signIn,
        AppRoutes.register,
      };
      final isSplash = location == AppRoutes.splash;
      final isAuthRoute = authRoutes.contains(location);
      final isDesignSystem = location == AppRoutes.designSystem;

      if (status == AuthStatus.unknown) {
        return isSplash ? null : AppRoutes.splash;
      }

      if (status == AuthStatus.unauthenticated) {
        if (isAuthRoute || isDesignSystem) return null;
        return AppRoutes.welcome;
      }

      // Authenticated
      if (isSplash || isAuthRoute) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.designSystem,
        builder: (context, state) => const DesignSystemPreviewScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeTabShellScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.assets,
                builder: (context, state) => const AssetsTabShellScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.schedule,
                builder: (context, state) => const ScheduleTabShellScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.insights,
                builder: (context, state) => const InsightsTabShellScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
