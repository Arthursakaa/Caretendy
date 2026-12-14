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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final duration = AppMotion.effective(context, AppMotion.normal);

    // Theme-adaptive floating pill dock:
    // Light mode -> Deep Pine Charcoal floating capsule.
    // Dark mode  -> Warm Espresso Elevated capsule with subtle rim.
    // Active pill always uses Terracotta Clay + crisp white foreground so icons
    // never turn dark in Dark mode.
    final dockBg = isDark ? colors.surfaceElevated : colors.brandPrimary;
    final activePillBg = AppBrandColors.terracottaClay;
    const activeFg = AppBrandColors.pureWhite;
    final inactiveFg = isDark
        ? colors.textPrimary.withValues(alpha: 0.78)
        : AppBrandColors.pureWhite.withValues(alpha: 0.74);
    final dockShadow = isDark
        ? Colors.black.withValues(alpha: 0.45)
        : colors.brandPrimary.withValues(alpha: 0.24);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: dockBg,
            borderRadius: AppRadius.full,
            border: isDark ? Border.all(color: colors.border) : null,
            boxShadow: [
              BoxShadow(
                color: dockShadow,
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: CaretendyNavDestination.values.map((destination) {
              final isSelected = destination == selected;
              final label = _labels[destination]!;
              final showBadge =
                  destination == CaretendyNavDestination.schedule &&
                  scheduleBadgeCount > 0;

              return Flexible(
                flex: isSelected ? 2 : 1,
                child: AppPressable(
                  key: ValueKey<String>('nav-${destination.name}'),
                  isSelected: isSelected,
                  semanticLabel: showBadge
                      ? '$label, $scheduleBadgeCount urgent'
                      : label,
                  borderRadius: AppRadius.full,
                  onPressed: () => onSelected(destination),
                  child: AnimatedContainer(
                    duration: duration,
                    curve: AppMotion.pressCurve,
                    height: 48,
                    padding: EdgeInsets.symmetric(
                      horizontal: isSelected ? AppSpacing.md : AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? activePillBg : Colors.transparent,
                      borderRadius: AppRadius.full,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            CaretendyNavIcon(
                              destination: destination,
                              isActive: isSelected,
                              size: 22,
                              overrideColor: isSelected ? activeFg : inactiveFg,
                            ),
                            if (showBadge)
                              Positioned(
                                right: -7,
                                top: -5,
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
                                      color: isSelected
                                          ? dockBg
                                          : colors.statusOverdue,
                                      borderRadius: AppRadius.full,
                                      border: Border.all(
                                        color: isSelected
                                            ? activePillBg
                                            : dockBg,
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
                                          fontSize: 9,
                                          height: 1.1,
                                          fontWeight: FontWeight.w700,
                                          color: AppBrandColors.pureWhite,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (isSelected) ...[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.copyWith(
                                fontWeight: FontWeight.w700,
                                color: activeFg,
                              ),
                            ),
                          ),
                        ],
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
