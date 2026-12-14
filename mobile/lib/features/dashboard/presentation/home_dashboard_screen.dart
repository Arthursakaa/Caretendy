import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/app_routes.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../assets/domain/asset_item.dart';
import '../../assets/presentation/assets_provider.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../history/presentation/history_provider.dart';
import '../../schedules/presentation/schedules_provider.dart';

/// Caretendy Home Dashboard (`home_dashboard.png` & `UX_FLOW.md` §4).
class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AssetsProvider>().loadAssets();
      context.read<SchedulesProvider>().loadSchedules();
      context.read<HistoryProvider>().loadLogs();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final brightness = Theme.of(context).brightness;
    final assetsProvider = context.watch<AssetsProvider>();
    final schedulesProvider = context.watch<SchedulesProvider>();
    final user = context.watch<AuthProvider>().user;
    final now = DateTime.now();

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
              key: const ValueKey<String>('home-profile-shortcut'),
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
        child: _buildBody(
          context,
          assetsProvider,
          schedulesProvider,
          now,
          brightness,
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AssetsProvider assetsProvider,
    SchedulesProvider schedulesProvider,
    DateTime now,
    Brightness brightness,
  ) {
    final colors = context.colors;

    if (assetsProvider.isLoading && !assetsProvider.hasLoaded) {
      return const CardListSkeleton(showHeroSummary: true, itemCount: 3);
    }

    if (assetsProvider.errorMessage != null && !assetsProvider.hasLoaded) {
      return ErrorState(
        title: 'Unable to load dashboard',
        message: assetsProvider.errorMessage!,
        onRetry: () => assetsProvider.loadAssets(force: true),
      );
    }

    final upcoming = assetsProvider.upcomingCareAssets;
    final recent = assetsProvider.recentlyAccessedAssets;

    final int activeScheduleCount;
    final int overdueCount;
    final int dueSoonCount;
    if (schedulesProvider.hasLoaded) {
      final activeSchedules = schedulesProvider.allSchedules
          .where((s) => s.isActive)
          .toList(growable: false);
      activeScheduleCount = activeSchedules.length;
      overdueCount = schedulesProvider.overdueSchedules.length;
      dueSoonCount = activeSchedules.where((s) {
        final st = s.statusAt(schedulesProvider.now);
        return st == CareStatus.overdue ||
            st == CareStatus.dueToday ||
            st == CareStatus.dueSoon;
      }).length;
    } else {
      activeScheduleCount = upcoming.length;
      overdueCount = upcoming
          .where((a) => a.nextSchedule?.status == CareStatus.overdue)
          .length;
      dueSoonCount = assetsProvider.dueSoonOrOverdueCount;
    }

    return RefreshIndicator(
      color: colors.warmAccent,
      onRefresh: () => Future.wait([
        assetsProvider.loadAssets(force: true),
        schedulesProvider.loadSchedules(force: true),
        context.read<HistoryProvider>().loadLogs(force: true),
      ]),
      child: ListView(
        padding: AppSpacing.screenAll,
        children: [
          Text(
            AppFormatters.greetingForHour(now.hour),
            style: AppTypography.displayMobile.copyWith(
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppFormatters.headerDate(now),
            style: AppTypography.body.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Compact Asset & Due Soon Summary Banner
          _DashboardSummaryBanner(
            activeAssetCount: assetsProvider.activeAssetCount,
            activeScheduleCount: activeScheduleCount,
            overdueCount: overdueCount,
            dueSoonCount: dueSoonCount,
            onAddAsset: () => context.push(AppRoutes.addAsset),
          ),
          const SizedBox(height: AppSpacing.xxl),

          // Empty state when user has no active assets
          if (assetsProvider.activeAssetCount == 0)
            EmptyState(
              title: 'Start your care logbook',
              message: 'Add your first personal asset to track warranties, schedules, and maintenance history.',
              actionLabel: 'Add your first asset',
              onAction: () => context.push(AppRoutes.addAsset),
            )
          else ...[
            // Next Action Section
            const SectionHeader(
              title: 'Next action',
              trailingLabel: 'Priority',
            ),
            const SizedBox(height: AppSpacing.md),
            if (upcoming.isNotEmpty) ...[
              _PriorityActionCard(
                asset: upcoming.first,
                brightness: brightness,
                onViewDetails: () =>
                    context.push(AppRoutes.assetDetailPath(upcoming.first.id)),
              ),
              if (upcoming.length > 1) ...[
                const SizedBox(height: AppSpacing.md),
                _SecondaryActionCard(
                  asset: upcoming[1],
                  brightness: brightness,
                  onTap: () =>
                      context.push(AppRoutes.assetDetailPath(upcoming[1].id)),
                ),
              ],
            ] else
              Container(
                padding: AppSpacing.cardPadding,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadius.card,
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: colors.statusCompleted,
                      size: 22,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'All caught up! No urgent maintenance tasks right now.',
                        style: AppTypography.bodySmall.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.xxl),

            // Recently Accessed Section
            SectionHeader(
              title: 'Recently accessed',
              trailingLabel: 'See all',
              onTrailingPressed: () => context.go(AppRoutes.assets),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.card,
                border: Border.all(color: colors.border),
              ),
              child: Column(
                children: List.generate(recent.length, (index) {
                  final asset = recent[index];
                  return Column(
                    children: [
                      _RecentAssetRow(
                        asset: asset,
                        brightness: brightness,
                        onTap: () =>
                            context.push(AppRoutes.assetDetailPath(asset.id)),
                      ),
                      if (index < recent.length - 1)
                        Divider(height: 1, color: colors.divider),
                    ],
                  );
                }),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DashboardSummaryBanner extends StatelessWidget {
  const _DashboardSummaryBanner({
    required this.activeAssetCount,
    required this.activeScheduleCount,
    required this.overdueCount,
    required this.dueSoonCount,
    required this.onAddAsset,
  });

  final int activeAssetCount;
  final int activeScheduleCount;
  final int overdueCount;
  final int dueSoonCount;
  final VoidCallback onAddAsset;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBg = isDark ? colors.surfaceElevated : colors.brandPrimary;
    final primaryText = isDark ? colors.textPrimary : colors.onActionPrimary;
    final secondaryText = isDark
        ? colors.textSecondary
        : colors.onActionPrimary.withValues(alpha: 0.72);
    final dividerColor = isDark
        ? colors.border
        : colors.onActionPrimary.withValues(alpha: 0.18);
    final ctaBg = isDark ? colors.actionPrimary : colors.background;
    final ctaFg = isDark ? colors.onActionPrimary : colors.textPrimary;

    final bool hasTrackableSchedules =
        activeAssetCount > 0 && activeScheduleCount > 0;
    final int? healthPercent = hasTrackableSchedules
        ? (((activeScheduleCount - dueSoonCount).clamp(
                    0,
                    activeScheduleCount,
                  ) /
                  activeScheduleCount) *
              100)
            .round()
        : null;

    final ringTrackColor = isDark
        ? colors.border
        : colors.onActionPrimary.withValues(alpha: 0.2);
    final ringFillColor = overdueCount > 0
        ? colors.statusOverdue
        : dueSoonCount > 0
        ? colors.warmAccent
        : colors.statusCompleted;

    final String statusCaption;
    if (activeAssetCount == 0) {
      statusCaption = 'Add an asset to start tracking';
    } else if (activeScheduleCount == 0) {
      statusCaption = 'No active schedules yet';
    } else if (overdueCount > 0 && dueSoonCount > overdueCount) {
      statusCaption = '$overdueCount overdue • $dueSoonCount need attention';
    } else if (overdueCount > 0) {
      statusCaption =
          '$overdueCount overdue ${overdueCount == 1 ? 'schedule' : 'schedules'}';
    } else if (dueSoonCount > 0) {
      statusCaption =
          '$dueSoonCount ${dueSoonCount == 1 ? 'schedule' : 'schedules'} due soon';
    } else {
      statusCaption =
          'All $activeScheduleCount ${activeScheduleCount == 1 ? 'schedule' : 'schedules'} on track';
    }

    final disableAnim = MediaQuery.disableAnimationsOf(context);

    final card = Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cardBg,
        gradient: isDark
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.surfaceElevated, colors.surface],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colors.brandPrimary,
                  colors.brandPrimary.withValues(alpha: 0.92),
                ],
              ),
        borderRadius: AppRadius.card,
        border: isDark ? Border.all(color: colors.border) : null,
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Care Health Ring
              Semantics(
                label: healthPercent == null
                    ? 'Care health score unavailable'
                    : 'Care health score $healthPercent percent on track',
                child: SizedBox(
                  key: const ValueKey<String>('home-health-ring'),
                  width: 56,
                  height: 56,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      RepaintBoundary(
                        child: PieChart(
                          PieChartData(
                            startDegreeOffset: -90,
                            sectionsSpace: 0,
                            centerSpaceRadius: 21,
                            pieTouchData: PieTouchData(enabled: false),
                            sections: healthPercent == null ||
                                    healthPercent == 0
                                ? [
                                    PieChartSectionData(
                                      value: 100,
                                      color: ringTrackColor,
                                      radius: 6,
                                      showTitle: false,
                                    ),
                                  ]
                                : [
                                    PieChartSectionData(
                                      value: healthPercent.toDouble(),
                                      color: ringFillColor,
                                      radius: 6,
                                      showTitle: false,
                                    ),
                                    if (healthPercent < 100)
                                      PieChartSectionData(
                                        value: (100 - healthPercent).toDouble(),
                                        color: ringTrackColor,
                                        radius: 6,
                                        showTitle: false,
                                      ),
                                  ],
                          ),
                        ),
                      ),
                      Text(
                        healthPercent == null ? '—' : '$healthPercent%',
                        style: AppTypography.tabular(
                          AppTypography.caption.copyWith(
                            color: healthPercent == null
                                ? secondaryText
                                : primaryText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$activeAssetCount',
                      style: AppTypography.tabular(
                        AppTypography.title.copyWith(color: primaryText),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Active Assets',
                      style: AppTypography.caption.copyWith(
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 36,
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                color: dividerColor,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$dueSoonCount',
                      style: AppTypography.tabular(
                        AppTypography.title.copyWith(
                          color: dueSoonCount > 0 && isDark
                              ? colors.warmAccent
                              : primaryText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Due Soon',
                      style: AppTypography.caption.copyWith(
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Divider(height: 1, color: dividerColor),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  statusCaption,
                  style: AppTypography.caption.copyWith(
                    color: secondaryText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              AppPressable(
                key: const ValueKey<String>('home-add-asset-btn'),
                onPressed: onAddAsset,
                borderRadius: AppRadius.full,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: ctaBg,
                    borderRadius: AppRadius.full,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, size: 18, color: ctaFg),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'Add asset',
                        style: AppTypography.labelLarge.copyWith(
                          color: ctaFg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (disableAnim) return card;
    return card
        .animate()
        .fadeIn(duration: AppMotion.normal)
        .slideY(begin: 0.04, end: 0, duration: AppMotion.normal);
  }
}

class _PriorityActionCard extends StatelessWidget {
  const _PriorityActionCard({
    required this.asset,
    required this.brightness,
    required this.onViewDetails,
  });

  final AssetItem asset;
  final Brightness brightness;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final schedule = asset.nextSchedule!;
    final thumbPath = asset.illustrationPath(brightness);

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: colors.surfaceWarm,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.warmAccent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusBadge(
                      status: schedule.status,
                      backgroundColor: colors.surface,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      schedule.title,
                      style: AppTypography.titleSmall.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${asset.name} • ${asset.category.label}',
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Container(
                width: 68,
                height: 68,
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadius.cardCompact,
                ),
                alignment: Alignment.center,
                child: thumbPath != null
                    ? Image.asset(
                        thumbPath,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      )
                    : Icon(
                        asset.category.icon,
                        size: 28,
                        color: colors.warmAccent,
                      ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: colors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Due ${AppFormatters.shortDate(schedule.dueDate)}',
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              PrimaryButton(
                key: const ValueKey<String>('home-view-details-btn'),
                label: 'View details',
                expand: false,
                onPressed: onViewDetails,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SecondaryActionCard extends StatelessWidget {
  const _SecondaryActionCard({
    required this.asset,
    required this.brightness,
    required this.onTap,
  });

  final AssetItem asset;
  final Brightness brightness;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final schedule = asset.nextSchedule!;
    final thumbPath = asset.illustrationPath(brightness);

    return AppPressable(
      onPressed: onTap,
      borderRadius: AppRadius.card,
      child: Container(
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                borderRadius: AppRadius.cardCompact,
              ),
              alignment: Alignment.center,
              child: thumbPath != null
                  ? Image.asset(
                      thumbPath,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    )
                  : Icon(
                      asset.category.icon,
                      size: 20,
                      color: colors.textSecondary,
                    ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    schedule.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardTitle.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${asset.name} • ${asset.category.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: colors.textDisabled,
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentAssetRow extends StatelessWidget {
  const _RecentAssetRow({
    required this.asset,
    required this.brightness,
    required this.onTap,
  });

  final AssetItem asset;
  final Brightness brightness;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final thumbPath = asset.illustrationPath(brightness);
    final statusCopy = asset.nextSchedule != null ? '1 task due' : 'Up to date';

    return AppPressable(
      onPressed: onTap,
      borderRadius: AppRadius.card,
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                borderRadius: AppRadius.cardCompact,
              ),
              alignment: Alignment.center,
              child: thumbPath != null
                  ? Image.asset(
                      thumbPath,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    )
                  : Icon(
                      asset.category.icon,
                      size: 20,
                      color: colors.textSecondary,
                    ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    asset.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardTitle.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${asset.category.label} • $statusCopy',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: colors.textDisabled,
            ),
          ],
        ),
      ),
    );
  }
}
