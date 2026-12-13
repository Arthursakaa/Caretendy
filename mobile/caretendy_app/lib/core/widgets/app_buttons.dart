import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'app_pressable.dart';

/// Primary Caretendy CTA button (`#1F2421` fill in Light, Warm Terracotta
/// `#E07A54` in Dark) using [AppPressable] for restrained scale feedback.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isDestructive = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isDestructive;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null && !isLoading;
    final background = !enabled
        ? colors.actionDisabled
        : isDestructive
        ? colors.stateError
        : colors.actionPrimary;
    final foreground = !enabled
        ? colors.onActionDisabled
        : isDestructive
        ? colors.onStateError
        : colors.onActionPrimary;

    final child = Container(
      width: expand ? double.infinity : null,
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.control,
      ),
      child: _ButtonContent(
        label: label,
        icon: icon,
        isLoading: isLoading,
        foreground: foreground,
      ),
    );

    return AppPressable(
      enabled: enabled,
      onPressed: enabled ? onPressed : null,
      borderRadius: AppRadius.control,
      semanticLabel: isLoading ? '$label, loading' : null,
      child: child,
    );
  }
}

/// Secondary outlined Caretendy action button.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null && !isLoading;

    final child = Container(
      width: expand ? double.infinity : null,
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colors.actionSecondary,
        borderRadius: AppRadius.control,
        border: Border.all(color: enabled ? colors.border : colors.divider),
      ),
      child: _ButtonContent(
        label: label,
        icon: icon,
        isLoading: isLoading,
        foreground: enabled ? colors.onActionSecondary : colors.textDisabled,
      ),
    );

    return AppPressable(
      enabled: enabled,
      onPressed: enabled ? onPressed : null,
      borderRadius: AppRadius.control,
      semanticLabel: isLoading ? '$label, loading' : null,
      child: child,
    );
  }
}

/// Low-emphasis text action button in Terracotta accent.
class AppTextButton extends StatelessWidget {
  const AppTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null;
    final foreground = enabled
        ? (color ?? colors.warmAccent)
        : colors.textDisabled;

    return AppPressable(
      enabled: enabled,
      onPressed: onPressed,
      borderRadius: AppRadius.control,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: _ButtonContent(
            label: label,
            icon: icon,
            isLoading: false,
            foreground: foreground,
          ),
        ),
      ),
    );
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    required this.icon,
    required this.isLoading,
    required this.foreground,
  });

  final String label;
  final IconData? icon;
  final bool isLoading;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(foreground),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelLarge.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
