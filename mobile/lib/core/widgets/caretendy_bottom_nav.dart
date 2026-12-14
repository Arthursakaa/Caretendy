import 'package:material_ui/material_ui.dart';

import '../constants/app_assets.dart';
import '../theme/theme.dart';
import 'app_pressable.dart';
import 'caretendy_nav_icon.dart';

/// Caretendy's five-tab MVP bottom navigation bar using approved Terracotta
/// duotone vector SVGs for active destinations and clean outline SVGs for
/// inactive destinations.
class CaretendyBottomNav extends StatelessWidget {
  const CaretendyBottomNav({
    super.key,
    required this.selected,
    required this.onSelected,
    this.scheduleBadgeCount = 0,
  });

  final CaretendyNavDestination selected;
  final ValueChanged<CaretendyNavDestination> onSelected;
  final int scheduleBadgeCount;

  static const _labels = <CaretendyNavDestination, String>{
    CaretendyNavDestination.home: 'Home',
    CaretendyNavDestination.assets: 'Assets',
    CaretendyNavDestination.schedule: 'Schedule',
    CaretendyNavDestination.insights: 'Insights',
    CaretendyNavDestination.profile: 'Profile',
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.navBackground,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: CaretendyNavDestination.values.map((destination) {
              final isSelected = destination == selected;
              final label = _labels[destination]!;
              final showBadge =
                  destination == CaretendyNavDestination.schedule &&
                  scheduleBadgeCount > 0;
              return Expanded(
                child: AppPressable(
                  key: ValueKey<String>('nav-${destination.name}'),
                  isSelected: isSelected,
                  semanticLabel: showBadge
                      ? '$label, $scheduleBadgeCount urgent'
                      : label,
                  borderRadius: AppRadius.cardCompact,
                  onPressed: () => onSelected(destination),
                  child: AnimatedContainer(
                    duration: AppMotion.effective(context, AppMotion.fast),
                    curve: AppMotion.standardCurve,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colors.navActiveIndicator
                          : Colors.transparent,
                      borderRadius: AppRadius.cardCompact,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            CaretendyNavIcon(
                              destination: destination,
                              isActive: isSelected,
                            ),
                            if (showBadge)
                              Positioned(
                                right: -8,
                                top: -4,
                                child: ExcludeSemantics(
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      minWidth: 16,
                                      minHeight: 16,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.statusOverdue,
                                      borderRadius: AppRadius.full,
                                      border: Border.all(
                                        color: colors.navBackground,
                                        width: 1.5,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      scheduleBadgeCount > 9
                                          ? '9+'
                                          : '$scheduleBadgeCount',
                                      style: AppTypography.tabular(
                                        AppTypography.caption.copyWith(
                                          fontSize: 10,
                                          height: 1.1,
                                          fontWeight: FontWeight.w700,
                                          color: colors.onActionPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: isSelected
                                ? colors.navActiveLabel
                                : colors.navInactiveLabel,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

/// Section heading with optional trailing text action or metadata count.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailingLabel,
    this.onTrailingPressed,
    this.leadingDotColor,
  });

  final String title;
  final String? trailingLabel;
  final VoidCallback? onTrailingPressed;
  final Color? leadingDotColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              if (leadingDotColor != null) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: leadingDotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (trailingLabel != null && onTrailingPressed != null)
          AppPressable(
            borderRadius: AppRadius.control,
            onPressed: onTrailingPressed,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                child: Text(
                  trailingLabel!,
                  style: AppTypography.label.copyWith(
                    color: colors.warmAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          )
        else if (trailingLabel != null)
          Text(
            trailingLabel!,
            style: AppTypography.label.copyWith(color: colors.textSecondary),
          ),
      ],
    );
  }
}
