import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'app_pressable.dart';
import 'status_badge.dart';

/// Tactile asset summary card for Home and Assets list screens.
class AssetCard extends StatelessWidget {
  const AssetCard({
    super.key,
    required this.name,
    required this.category,
    this.nextCareLabel,
    this.status,
    this.thumbnailAssetPath,
    this.fallbackIcon = LucideIcons.package,
    this.heroTag,
    this.onTap,
  });

  final String name;
  final String category;
  final String? nextCareLabel;
  final CareStatus? status;
  final String? thumbnailAssetPath;
  final IconData fallbackIcon;
  final Object? heroTag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final content = Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.card,
        border: isDark ? Border.all(color: colors.border) : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: colors.brandPrimary.withValues(alpha: 0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _AssetThumbnail(
            assetPath: thumbnailAssetPath,
            fallbackIcon: fallbackIcon,
            size: 56,
            heroTag: heroTag,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.cardTitle.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    if (status != null) ...[
                      const SizedBox(width: AppSpacing.sm),
                      StatusBadge(status: status!),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                if (nextCareLabel != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.event_note_outlined,
                        size: 14,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          nextCareLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: colors.textDisabled,
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return content;

    return AppPressable(
      onPressed: onTap,
      borderRadius: AppRadius.card,
      child: content,
    );
  }
}

/// Visual 2-column Bento grid card for the Assets tab featuring a generous
/// centered illustration, status badge, and soft ambient elevation.
class AssetGridCard extends StatelessWidget {
  const AssetGridCard({
    super.key,
    required this.name,
    required this.category,
    this.nextCareLabel,
    this.status,
    this.thumbnailAssetPath,
    this.fallbackIcon = LucideIcons.package,
    this.heroTag,
    this.onTap,
  });

  final String name;
  final String category;
  final String? nextCareLabel;
  final CareStatus? status;
  final String? thumbnailAssetPath;
  final IconData fallbackIcon;
  final Object? heroTag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final card = Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: isDark ? Border.all(color: colors.border) : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: colors.brandPrimary.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (status != null) StatusBadge(status: status!),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: Center(
              child: _AssetThumbnail(
                assetPath: thumbnailAssetPath,
                fallbackIcon: fallbackIcon,
                size: 76,
                heroTag: heroTag,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.cardTitle.copyWith(color: colors.textPrimary),
          ),
          if (nextCareLabel != null) ...[
            const SizedBox(height: 2),
            Text(
              nextCareLabel!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return card;
    return AppPressable(
      onPressed: onTap,
      borderRadius: BorderRadius.circular(20),
      child: card,
    );
  }
}

/// Maintenance schedule task tile with an accessible 48dp completion toggle,
/// optional asset thumbnail, semantic [StatusBadge], and warm highlight mode
/// for Due Today items.
class ScheduleListTile extends StatelessWidget {
  const ScheduleListTile({
    super.key,
    required this.title,
    required this.assetName,
    required this.dueLabel,
    required this.status,
    this.isCompleted = false,
    this.isHighlighted = false,
    this.thumbnailAssetPath,
    this.onToggleComplete,
    this.onTap,
  });

  final String title;
  final String assetName;
  final String dueLabel;
  final CareStatus status;
  final bool isCompleted;
  final bool isHighlighted;
  final String? thumbnailAssetPath;
  final ValueChanged<bool>? onToggleComplete;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final background = isHighlighted ? colors.surfaceWarm : colors.surface;
    final borderColor = isHighlighted
        ? colors.warmAccent.withValues(alpha: 0.35)
        : colors.border;

    final bodyContent = Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle.copyWith(
                    color: isCompleted
                        ? colors.textSecondary
                        : colors.textPrimary,
                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusBadge(status: isCompleted ? CareStatus.completed : status),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            assetName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Icon(
                Icons.schedule_rounded,
                size: 14,
                color: isHighlighted ? colors.warmAccent : colors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  dueLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: isHighlighted
                        ? colors.warmAccent
                        : colors.textSecondary,
                    fontWeight: isHighlighted
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.card,
        border: isHighlighted || isDark ? Border.all(color: borderColor) : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: colors.brandPrimary.withValues(alpha: 0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (onToggleComplete != null)
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.xs),
              child: Center(
                child: AppPressable(
                  borderRadius: AppRadius.control,
                  enableHaptics: false,
                  semanticLabel: isCompleted
                      ? 'Mark $title as incomplete'
                      : 'Mark $title as completed',
                  isSelected: isCompleted,
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    onToggleComplete!(!isCompleted);
                  },
                  child: Center(
                    child: AnimatedContainer(
                      duration: AppMotion.effective(context, AppMotion.fast),
                      curve: AppMotion.standardCurve,
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? colors.statusCompleted
                            : colors.surface,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isCompleted
                              ? colors.statusCompleted
                              : colors.textDisabled,
                          width: 1.5,
                        ),
                      ),
                      child: isCompleted
                          ? Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: colors.onActionPrimary,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            )
          else
            const SizedBox(width: AppSpacing.md),
          Expanded(
            child: onTap != null
                ? AppPressable(
                    onPressed: onTap,
                    borderRadius: AppRadius.card,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xs,
                        AppSpacing.md,
                        AppSpacing.lg,
                        AppSpacing.md,
                      ),
                      child: Row(
                        children: [
                          if (thumbnailAssetPath != null) ...[
                            _AssetThumbnail(
                              assetPath: thumbnailAssetPath,
                              fallbackIcon: LucideIcons.wrench,
                              size: 40,
                            ),
                            const SizedBox(width: AppSpacing.md),
                          ],
                          bodyContent,
                        ],
                      ),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xs,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    child: Row(
                      children: [
                        if (thumbnailAssetPath != null) ...[
                          _AssetThumbnail(
                            assetPath: thumbnailAssetPath,
                            fallbackIcon: LucideIcons.wrench,
                            size: 40,
                          ),
                          const SizedBox(width: AppSpacing.md),
                        ],
                        bodyContent,
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Selectable tile for 3-column asset category pickers.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.iconAssetPath,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final String? iconAssetPath;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppPressable(
      isSelected: selected,
      borderRadius: AppRadius.cardCompact,
      onPressed: onTap,
      child: AnimatedContainer(
        duration: AppMotion.effective(context, AppMotion.fast),
        curve: AppMotion.standardCurve,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: selected ? colors.surfaceWarm : colors.surface,
          borderRadius: AppRadius.cardCompact,
          border: Border.all(
            color: selected ? colors.warmAccent : colors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: selected ? colors.surface : colors.surfaceElevated,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: iconAssetPath != null
                  ? Padding(
                      padding: const EdgeInsets.all(6),
                      child: Image.asset(
                        iconAssetPath!,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) => Icon(
                          icon ?? LucideIcons.shapes,
                          size: 20,
                          color: selected
                              ? colors.warmAccent
                              : colors.textSecondary,
                        ),
                      ),
                    )
                  : Icon(
                      icon ?? LucideIcons.shapes,
                      size: 20,
                      color: selected
                          ? colors.warmAccent
                          : colors.textSecondary,
                    ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label.copyWith(
                color: selected ? colors.textPrimary : colors.textSecondary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AssetThumbnail extends StatelessWidget {
  const _AssetThumbnail({
    required this.assetPath,
    required this.fallbackIcon,
    required this.size,
    this.heroTag,
  });

  final String? assetPath;
  final IconData fallbackIcon;
  final double size;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final box = Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: AppRadius.cardCompact,
      ),
      alignment: Alignment.center,
      child: assetPath != null
          ? Image.asset(
              assetPath!,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => Icon(
                fallbackIcon,
                size: size * 0.45,
                color: colors.warmAccent,
              ),
            )
          : Icon(fallbackIcon, size: size * 0.45, color: colors.warmAccent),
    );

    if (heroTag == null) return box;
    return Hero(tag: heroTag!, child: box);
  }
}
