import 'package:flutter_svg/flutter_svg.dart';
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
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'Schedule',
                      style: AppTypography.displayMobile.copyWith(
                        color: colors.textPrimary,
                      ),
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
      return const LoadingState(message: 'Loading maintenance schedules...');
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
            ? 'You have no tasks matching this filter right now.'
            : 'Add recurring or one-time care reminders to keep your belongings in great shape.',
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
        sections.add(
          ScheduleListTile(
            key: ValueKey<String>('schedule-tile-${schedule.id}'),
            title: schedule.title,
            assetName: schedule.assetName,
            dueLabel: 'Due ${AppFormatters.shortDate(schedule.dueDate)}',
            status: status,
            isHighlighted: highlightTiles,
            isCompleted: !schedule.isActive,
            thumbnailAssetPath: _resolveThumb(
              schedule.illustration,
              brightness,
            ),
            onToggleComplete: schedule.isActive
                ? (_) =>
                      context.push(AppRoutes.completeSchedulePath(schedule.id))
                : null,
            onTap: () =>
                context.push(AppRoutes.scheduleDetailPath(schedule.id)),
          ),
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
          AppSpacing.xxl,
        ),
        children: sections,
      ),
    );
  }
}
