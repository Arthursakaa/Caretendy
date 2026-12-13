import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'app_pressable.dart';

/// Semantic care & schedule statuses (`DESIGN_SYSTEM.md` & `PRD.md`).
enum CareStatus { overdue, dueToday, dueSoon, upcoming, completed, inactive }

/// Accessible status pill that always pairs semantic color with a dot/icon
/// and explicit text label (never color alone).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.customLabel,
    this.icon,
    this.backgroundColor,
  });

  final CareStatus status;
  final String? customLabel;
  final IconData? icon;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final (Color fg, Color bg, String defaultLabel) = switch (status) {
      CareStatus.overdue => (
        colors.statusOverdue,
        colors.statusOverdueContainer,
        'Overdue',
      ),
      CareStatus.dueToday => (
        colors.statusDueToday,
        colors.statusDueTodayContainer,
        'Due today',
      ),
      CareStatus.dueSoon => (
        colors.statusDueSoon,
        colors.statusDueSoonContainer,
        'Due soon',
      ),
      CareStatus.upcoming => (
        colors.statusUpcoming,
        colors.statusUpcomingContainer,
        'Upcoming',
      ),
      CareStatus.completed => (
        colors.statusCompleted,
        colors.statusCompletedContainer,
        'Completed',
      ),
      CareStatus.inactive => (
        colors.statusInactive,
        colors.statusInactiveContainer,
        'Inactive',
      ),
    };

    final text = customLabel ?? defaultLabel;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? bg,
        borderRadius: AppRadius.control,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Icon(icon, size: 12, color: fg)
          else
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            text,
            style: AppTypography.label.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal category or schedule filter pill with 48dp accessible hit target.
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppPressable(
      isSelected: selected,
      borderRadius: AppRadius.full,
      onPressed: onTap,
      child: Center(
        child: AnimatedContainer(
          duration: AppMotion.effective(context, AppMotion.fast),
          curve: AppMotion.standardCurve,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: selected ? colors.actionPrimary : colors.surface,
            borderRadius: AppRadius.full,
            border: selected ? null : Border.all(color: colors.border),
          ),
          child: Text(
            label,
            style: AppTypography.labelLarge.copyWith(
              color: selected ? colors.onActionPrimary : colors.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
