import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../assets/domain/asset_item.dart';
import '../../domain/maintenance_schedule.dart';
import '../schedules_provider.dart';

/// Caretendy Maintenance Schedule screen (`maintenance_schedule.png` & `UX_FLOW.md` §6).
class ScheduleListScreen extends StatefulWidget {
  const ScheduleListScreen({super.key});

  @override
  State<ScheduleListScreen> createState() => _ScheduleListScreenState();
}

class _ScheduleListScreenState extends State<ScheduleListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SchedulesProvider>().loadSchedules();
    });
  }

  String? _resolveThumb(
    AssetIllustrationType illustration,
    Brightness brightness,
  ) {
    return switch (illustration) {
      AssetIllustrationType.laptop => AppAssets.assetLaptop(brightness),
      AssetIllustrationType.bicycle => AppAssets.assetBicycle(brightness),
      AssetIllustrationType.airConditioner => AppAssets.assetAirConditioner(
        brightness,
      ),
      AssetIllustrationType.camera => AppAssets.assetCamera(brightness),
      AssetIllustrationType.none => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final brightness = Theme.of(context).brightness;
    final provider = context.watch<SchedulesProvider>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Schedule',
                          style: AppTypography.displayMobile.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        if (provider.hasAnyForCurrentFilter)
                          Text(
                            'Swipe right to complete, left to snooze',
                            style: AppTypography.caption.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  PrimaryButton(
                    key: const ValueKey<String>('schedule-add-btn'),
                    label: 'Add schedule',
                    icon: Icons.add_rounded,
                    expand: false,
                    onPressed: () => context.push(AppRoutes.addSchedule),
                  ),
                ],
              ),
            ),

            // Filter Chips: All, Overdue, Today, Upcoming, Inactive
            SizedBox(
              height: AppSpacing.minTouchTarget,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                children: [
                  for (var i = 0; i < ScheduleFilter.values.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.sm),
                    AppFilterChip(
                      key: ValueKey<String>(
                        'schedule-filter-${ScheduleFilter.values[i].name}',
                      ),
                      label: ScheduleFilter.values[i].label,
                      selected: provider.filter == ScheduleFilter.values[i],
                      onTap: () => provider.setFilter(ScheduleFilter.values[i]),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            Expanded(child: _buildBody(context, provider, brightness)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    SchedulesProvider provider,
    Brightness brightness,
  ) {
    final colors = context.colors;

    if (provider.isLoading && !provider.hasLoaded) {
      return const CardListSkeleton(itemCount: 4);
    }

    if (provider.errorMessage != null && !provider.hasLoaded) {
      return ErrorState(
        title: 'Unable to load schedules',
        message: provider.errorMessage!,
        onRetry: () => provider.loadSchedules(force: true),
      );
    }

    if (!provider.hasAnyForCurrentFilter) {
      final isFiltered = provider.filter != ScheduleFilter.all;
      return EmptyState(
        title: isFiltered
            ? 'No ${provider.filter.label.toLowerCase()} schedules'
            : 'No maintenance schedules yet',
        message: isFiltered
            ? 'No tasks match this filter right now.'
            : 'Add a care reminder with one-tap category presets so nothing wears out unexpectedly.',
        icon: Icons.event_available_outlined,
        actionLabel: isFiltered ? 'Show all schedules' : 'Add schedule',
        onAction: isFiltered
            ? () => provider.setFilter(ScheduleFilter.all)
            : () => context.push(AppRoutes.addSchedule),
      );
    }

    final sections = <Widget>[];
    final filter = provider.filter;

    void addGroup({
      required String title,
      required Color dotColor,
      required List<MaintenanceSchedule> items,
      bool highlightTiles = false,
    }) {
      if (items.isEmpty) return;
      if (sections.isNotEmpty) {
        sections.add(const SizedBox(height: AppSpacing.xxl));
      }
      sections.add(
        SectionHeader(
          title: title,
          leadingDotColor: dotColor,
          trailingLabel:
              '${items.length} ${items.length == 1 ? 'item' : 'items'}',
        ),
      );
      sections.add(const SizedBox(height: AppSpacing.md));
      for (var i = 0; i < items.length; i++) {
        final schedule = items[i];
        final status = schedule.statusAt(provider.now);
        final tile = ScheduleListTile(
          key: ValueKey<String>('schedule-tile-${schedule.id}'),
          title: schedule.title,
          assetName: schedule.assetName,
          dueLabel: 'Due ${AppFormatters.shortDate(schedule.dueDate)}',
          status: status,
          isHighlighted: highlightTiles,
          isCompleted: !schedule.isActive,
          thumbnailAssetPath: _resolveThumb(schedule.illustration, brightness),
          onToggleComplete: schedule.isActive
              ? (_) =>
                    context.push(AppRoutes.completeSchedulePath(schedule.id))
              : null,
          onTap: () => context.push(AppRoutes.scheduleDetailPath(schedule.id)),
        );

        sections.add(
          schedule.isActive
              ? Slidable(
                  key: ValueKey<String>('schedule-slidable-${schedule.id}'),
                  startActionPane: ActionPane(
                    motion: const DrawerMotion(),
                    extentRatio: 0.28,
                    children: [
                      SlidableAction(
                        onPressed: (ctx) => ctx.push(
                          AppRoutes.completeSchedulePath(schedule.id),
                        ),
                        backgroundColor: colors.statusCompleted,
                        foregroundColor: colors.onActionPrimary,
                        icon: Icons.check_rounded,
                        label: 'Done',
                        borderRadius: AppRadius.card,
                      ),
                    ],
                  ),
                  endActionPane: ActionPane(
                    motion: const DrawerMotion(),
                    extentRatio: 0.48,
                    children: [
                      SlidableAction(
                        onPressed: (_) =>
                            _snooze(context, provider, schedule, 3),
                        backgroundColor: colors.warmAccent,
                        foregroundColor: colors.onActionPrimary,
                        icon: Icons.snooze_rounded,
                        label: '+3d',
                        borderRadius: BorderRadius.only(
                          topLeft: AppRadius.card.topLeft,
                          bottomLeft: AppRadius.card.bottomLeft,
                        ),
                      ),
                      SlidableAction(
                        onPressed: (_) =>
                            _snooze(context, provider, schedule, 7),
                        backgroundColor: colors.brandPrimary,
                        foregroundColor: colors.onActionPrimary,
                        icon: Icons.event_repeat_rounded,
                        label: '+7d',
                        borderRadius: BorderRadius.only(
                          topRight: AppRadius.card.topRight,
                          bottomRight: AppRadius.card.bottomRight,
                        ),
                      ),
                    ],
                  ),
                  child: tile,
                )
              : tile,
        );
        if (i < items.length - 1) {
          sections.add(const SizedBox(height: AppSpacing.md));
        }
      }
    }

    if (filter == ScheduleFilter.all || filter == ScheduleFilter.overdue) {
      addGroup(
        title: 'Overdue',
        dotColor: colors.statusOverdue,
        items: provider.overdueSchedules,
      );
    }
    if (filter == ScheduleFilter.all || filter == ScheduleFilter.today) {
      addGroup(
        title: 'Today',
        dotColor: colors.statusDueToday,
        items: provider.todaySchedules,
        highlightTiles: true,
      );
    }
    if (filter == ScheduleFilter.all || filter == ScheduleFilter.upcoming) {
      addGroup(
        title: 'Upcoming',
        dotColor: colors.statusUpcoming,
        items: provider.upcomingSchedules,
      );
    }
    if (filter == ScheduleFilter.inactive) {
      addGroup(
        title: 'Inactive',
        dotColor: colors.statusInactive,
        items: provider.inactiveSchedules,
      );
    }

    return RefreshIndicator(
      color: colors.warmAccent,
      onRefresh: () => provider.loadSchedules(force: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          112,
        ),
        children: sections,
      ),
    );
  }

  Future<void> _snooze(
    BuildContext context,
    SchedulesProvider provider,
    MaintenanceSchedule schedule,
    int days,
  ) async {
    final updated = await provider.snoozeSchedule(schedule.id, days);
    if (!context.mounted) return;
    if (updated != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Snoozed "${schedule.title}" to ${AppFormatters.shortDate(updated.dueDate)}',
          ),
        ),
      );
    }
  }
}
