import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/maintenance_schedule.dart';
import '../schedules_provider.dart';

enum _ScheduleMenuAction { edit, deactivate }

/// Schedule Detail screen showing recurrence context, asset link, and
/// completion action (`UX_FLOW.md` §6).
class ScheduleDetailScreen extends StatelessWidget {
  const ScheduleDetailScreen({super.key, required this.scheduleId});

  final String scheduleId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final brightness = Theme.of(context).brightness;
    final provider = context.watch<SchedulesProvider>();
    final schedule = provider.findById(scheduleId);

    if (schedule == null) {
      return Scaffold(
        appBar: AppBar(
          leading: AppPressable(
            semanticLabel: 'Back',
            borderRadius: AppRadius.full,
            onPressed: () => context.pop(),
            child: Center(
              child: Icon(Icons.arrow_back_rounded, color: colors.textPrimary),
            ),
          ),
          title: Text(
            'Schedule Detail',
            style: AppTypography.title.copyWith(color: colors.textPrimary),
          ),
        ),
        body: EmptyState(
          title: 'Schedule not found',
          message: 'This maintenance schedule may have been removed.',
          icon: Icons.event_busy_outlined,
          actionLabel: 'Back to Schedule',
          onAction: () => context.go(AppRoutes.schedule),
        ),
      );
    }

    final status = schedule.statusAt(provider.now);

    return Scaffold(
      appBar: AppBar(
        leading: AppPressable(
          semanticLabel: 'Back',
          borderRadius: AppRadius.full,
          onPressed: () => context.pop(),
          child: Center(
            child: Icon(Icons.arrow_back_rounded, color: colors.textPrimary),
          ),
        ),
        title: Text(
          'Schedule Detail',
          style: AppTypography.title.copyWith(color: colors.textPrimary),
        ),
        actions: [
          if (schedule.isActive)
            PopupMenuButton<_ScheduleMenuAction>(
              key: const ValueKey<String>('schedule-detail-overflow'),
              tooltip: 'More options',
              icon: Icon(Icons.more_vert_rounded, color: colors.textPrimary),
              color: colors.surface,
              onSelected: (action) =>
                  _handleMenuAction(context, schedule, action),
              itemBuilder: (_) => [
                const PopupMenuItem<_ScheduleMenuAction>(
                  value: _ScheduleMenuAction.edit,
                  child: Text('Edit schedule'),
                ),
                PopupMenuItem<_ScheduleMenuAction>(
                  value: _ScheduleMenuAction.deactivate,
                  child: Text(
                    'Deactivate schedule',
                    style: TextStyle(color: colors.stateError),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenAll,
          children: [
            // Hero Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: colors.surfaceWarm,
                borderRadius: AppRadius.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      StatusBadge(
                        status: status,
                        backgroundColor: colors.surface,
                      ),
                      Image.asset(
                        AppAssets.maintenanceTools(brightness),
                        width: 40,
                        height: 40,
                        excludeFromSemantics: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    schedule.title,
                    style: AppTypography.title.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    schedule.assetName,
                    style: AppTypography.body.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Schedule Details Card
            Container(
              width: double.infinity,
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.card,
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Schedule Details',
                    style: AppTypography.cardTitle.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _InfoRow(
                    label: 'Due date',
                    value: AppFormatters.longDate(schedule.dueDate),
                  ),
                  _InfoRow(
                    label: 'Recurrence',
                    value: schedule.recurrenceSummary,
                  ),
                  if (schedule.estimatedCost != null)
                    _InfoRow(
                      label: 'Estimated cost',
                      value: AppFormatters.idr(schedule.estimatedCost!),
                      isTabular: true,
                    ),
                  if (schedule.lastCompletedDate != null)
                    _InfoRow(
                      label: 'Last completed',
                      value: AppFormatters.longDate(
                        schedule.lastCompletedDate!,
                      ),
                    ),
                  if (schedule.description != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Notes',
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      schedule.description!,
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            if (schedule.isActive) ...[
              PrimaryButton(
                key: const ValueKey<String>('schedule-complete-btn'),
                label: 'Complete maintenance',
                icon: Icons.check_circle_outline_rounded,
                onPressed: () =>
                    context.push(AppRoutes.completeSchedulePath(schedule.id)),
              ),
              const SizedBox(height: AppSpacing.sm),
              SecondaryButton(
                label: 'View linked asset',
                icon: Icons.inventory_2_outlined,
                onPressed: () =>
                    context.push(AppRoutes.assetDetailPath(schedule.assetId)),
              ),
            ] else
              Container(
                padding: AppSpacing.cardPadding,
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: AppRadius.card,
                  border: Border.all(color: colors.border),
                ),
                child: Text(
                  'This schedule is inactive and can no longer be completed. Recorded maintenance history remains in Insights.',
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleMenuAction(
    BuildContext context,
    MaintenanceSchedule schedule,
    _ScheduleMenuAction action,
  ) async {
    final provider = context.read<SchedulesProvider>();
    switch (action) {
      case _ScheduleMenuAction.edit:
        context.push(AppRoutes.editSchedulePath(schedule.id));
      case _ScheduleMenuAction.deactivate:
        final confirmed = await ConfirmDialog.show(
          context,
          title: 'Deactivate schedule?',
          message:
              'Deactivating "${schedule.title}" stops future reminders while keeping all recorded care logs.',
          confirmLabel: 'Deactivate',
          isDestructive: true,
        );
        if (!confirmed || !context.mounted) return;
        await provider.deactivateSchedule(schedule.id);
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.isTabular = false,
  });

  final String label;
  final String value;
  final bool isTabular;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = AppTypography.bodySmall.copyWith(
      color: colors.textPrimary,
      fontWeight: FontWeight.w600,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: isTabular ? AppTypography.tabular(style) : style,
            ),
          ),
        ],
      ),
    );
  }
}
