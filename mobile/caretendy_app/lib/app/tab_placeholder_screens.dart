import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_assets.dart';
import '../core/theme/theme.dart';
import '../core/widgets/widgets.dart';
import '../features/auth/presentation/auth_provider.dart';
import 'app_routes.dart';

/// Milestone 5 Home Dashboard shell ready for Milestone 6 feature binding.
class HomeTabShellScreen extends StatelessWidget {
  const HomeTabShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final brightness = Theme.of(context).brightness;
    final user = context.watch<AuthProvider>().user;
    final firstName = (user?.name ?? 'there').split(' ').first;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Row(
          children: [
            SvgPicture.asset(
              AppAssets.brandMarkSvg(brightness),
              width: AppSpacing.xxxl,
              height: AppSpacing.xxxl,
              excludeFromSemantics: true,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Caretendy',
              style: AppTypography.title.copyWith(color: colors.textPrimary),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: AppPressable(
              semanticLabel: 'Open profile',
              borderRadius: AppRadius.full,
              onPressed: () => context.go(AppRoutes.profile),
              child: Center(
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: colors.surfaceWarm,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    user?.initials ?? 'C',
                    style: AppTypography.caption.copyWith(
                      color: colors.warmAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenAll,
          children: [
            Text(
              'Good day, $firstName',
              style: AppTypography.displayMobile.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Your personal care logbook is ready.',
              style: AppTypography.body.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xxl),
            EmptyState(
              title: 'Start your care logbook',
              message: 'Add your first personal asset to track warranties, schedules, and maintenance history.',
              actionLabel: 'Go to Assets',
              onAction: () => context.go(AppRoutes.assets),
            ),
          ],
        ),
      ),
    );
  }
}

/// Milestone 5 Assets tab shell ready for Milestone 6 Asset CRUD.
class AssetsTabShellScreen extends StatelessWidget {
  const AssetsTabShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Text(
          'Assets',
          style: AppTypography.title.copyWith(color: colors.textPrimary),
        ),
      ),
      body: const SafeArea(
        child: EmptyState(
          title: 'No assets added yet',
          message: 'Your electronics, home appliances, and gear will appear here once you add them.',
        ),
      ),
    );
  }
}

/// Milestone 5 Schedule tab shell ready for Milestone 7 Maintenance Schedules.
class ScheduleTabShellScreen extends StatelessWidget {
  const ScheduleTabShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Text(
          'Schedule',
          style: AppTypography.title.copyWith(color: colors.textPrimary),
        ),
      ),
      body: const SafeArea(
        child: EmptyState(
          title: 'No maintenance schedules yet',
          message: 'Upcoming, due today, and overdue care reminders will be organized here.',
          icon: Icons.event_available_outlined,
        ),
      ),
    );
  }
}

/// Milestone 5 Insights/History tab shell ready for Milestone 8 Care History.
class InsightsTabShellScreen extends StatelessWidget {
  const InsightsTabShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Text(
          'Insights',
          style: AppTypography.title.copyWith(color: colors.textPrimary),
        ),
      ),
      body: const SafeArea(
        child: EmptyState(
          title: 'No care history recorded yet',
          message: 'Completed maintenance logs and monthly care spending will appear here.',
          icon: Icons.insights_outlined,
        ),
      ),
    );
  }
}
