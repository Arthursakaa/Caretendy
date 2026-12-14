import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

/// Caretendy's house interactive surface replacing stock Material ink ripples
/// with a restrained scale press, explicit focus ring, reduced-motion support,
/// and minimum 48dp hit targets.
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.child,
    this.onPressed,
    this.enabled = true,
    this.semanticLabel,
    this.semanticHint,
    this.isSelected,
    this.pressScale = 0.975,
    this.borderRadius,
    this.enforceMinTouchTarget = true,
    this.enableHaptics = true,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final bool enabled;
  final String? semanticLabel;
  final String? semanticHint;
  final bool? isSelected;
  final double pressScale;
  final BorderRadius? borderRadius;
  final bool enforceMinTouchTarget;
  final bool enableHaptics;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _pressed = false;
  bool _focused = false;

  bool get _interactive => widget.enabled && widget.onPressed != null;

  void _handleTap() {
    if (!_interactive) return;
    if (widget.enableHaptics) {
      HapticFeedback.selectionClick();
    }
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final duration = AppMotion.effective(context, AppMotion.press);
    final pressed = _pressed && _interactive;
    final radius = widget.borderRadius ?? AppRadius.control;

    Widget content = widget.child;

    if (widget.enforceMinTouchTarget) {
      content = ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppSpacing.minTouchTarget,
          minHeight: AppSpacing.minTouchTarget,
        ),
        child: content,
      );
    }

    content = AnimatedContainer(
      duration: duration,
      curve: AppMotion.pressCurve,
      transformAlignment: Alignment.center,
      transform: Matrix4.identity()
        ..scaleByDouble(
          pressed ? widget.pressScale : 1.0,
          pressed ? widget.pressScale : 1.0,
          1.0,
          1.0,
        ),
      foregroundDecoration: _focused
          ? BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: colors.focusRing, width: 2),
            )
          : null,
      child: content,
    );

    if (!_interactive) {
      content = Opacity(opacity: 0.55, child: content);
    }

    return Semantics(
      container: true,
      button: true,
      enabled: _interactive,
      selected: widget.isSelected,
      label: widget.semanticLabel,
      hint: widget.semanticHint,
      child: FocusableActionDetector(
        enabled: _interactive,
        onShowFocusHighlight: (focused) {
          if (_focused != focused) {
            setState(() => _focused = focused);
          }
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _interactive
              ? (_) => setState(() => _pressed = true)
              : null,
          onTapUp: _interactive
              ? (_) => setState(() => _pressed = false)
              : null,
          onTapCancel: _interactive
              ? () => setState(() => _pressed = false)
              : null,
          onTap: _interactive ? _handleTap : null,
          child: content,
        ),
      ),
    );
  }
}
