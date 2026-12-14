import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/design_system_preview.dart';
import '../features/assets/presentation/screens/add_edit_asset_screen.dart';
import '../features/assets/presentation/screens/asset_detail_screen.dart';
import '../features/assets/presentation/screens/assets_list_screen.dart';
import '../features/auth/presentation/auth_provider.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/sign_in_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/presentation/screens/welcome_screen.dart';
import '../features/dashboard/presentation/home_dashboard_screen.dart';
import '../features/history/presentation/screens/add_edit_log_screen.dart';
import '../features/history/presentation/screens/insights_history_screen.dart';
import '../features/history/presentation/screens/maintenance_log_detail_screen.dart';
import '../features/onboarding/presentation/app_guide_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/schedules/presentation/screens/add_edit_schedule_screen.dart';
import '../features/schedules/presentation/screens/complete_schedule_screen.dart';
import '../features/schedules/presentation/screens/schedule_detail_screen.dart';
import '../features/schedules/presentation/screens/schedule_list_screen.dart';
import 'app_routes.dart';
import 'main_shell_screen.dart';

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
      final isDesignSystem =
          kDebugMode && location == AppRoutes.designSystem;

      if (status == AuthStatus.unknown) {
        return isSplash ? null : AppRoutes.splash;
      }

      if (status == AuthStatus.unauthenticated) {
        if (isAuthRoute || isDesignSystem) return null;
        return AppRoutes.welcome;
      }

      // Authenticated
      if (authProvider.shouldShowOnboardingGuide) {
        return location == AppRoutes.guide ? null : AppRoutes.guide;
      }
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
        path: AppRoutes.guide,
        builder: (context, state) => const AppGuideScreen(),
      ),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.designSystem,
          builder: (context, state) => const DesignSystemPreviewScreen(),
        ),
      // Full-screen Asset CRUD & Detail routes
      GoRoute(
        path: AppRoutes.addAsset,
        builder: (context, state) => const AddEditAssetScreen(),
      ),
      GoRoute(
        path: AppRoutes.assetDetail,
        builder: (context, state) =>
            AssetDetailScreen(assetId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.editAsset,
        builder: (context, state) =>
            AddEditAssetScreen(assetId: state.pathParameters['id']!),
      ),
      // Full-screen Schedule CRUD, Detail & Completion routes
      GoRoute(
        path: AppRoutes.addSchedule,
        builder: (context, state) => AddEditScheduleScreen(
          initialAssetId: state.uri.queryParameters['assetId'],
        ),
      ),
      GoRoute(
        path: AppRoutes.scheduleDetail,
        builder: (context, state) =>
            ScheduleDetailScreen(scheduleId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.editSchedule,
        builder: (context, state) =>
            AddEditScheduleScreen(scheduleId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.completeSchedule,
        builder: (context, state) =>
            CompleteScheduleScreen(scheduleId: state.pathParameters['id']!),
      ),
      // Full-screen Maintenance Log CRUD & Detail routes
      GoRoute(
        path: AppRoutes.addLog,
        builder: (context, state) => AddEditLogScreen(
          initialAssetId: state.uri.queryParameters['assetId'],
        ),
      ),
      GoRoute(
        path: AppRoutes.logDetail,
        builder: (context, state) =>
            MaintenanceLogDetailScreen(logId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.editLog,
        builder: (context, state) =>
            AddEditLogScreen(logId: state.pathParameters['id']!),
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
                builder: (context, state) => const HomeDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.assets,
                builder: (context, state) => const AssetsListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.schedule,
                builder: (context, state) => const ScheduleListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.insights,
                builder: (context, state) => const InsightsHistoryScreen(),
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
