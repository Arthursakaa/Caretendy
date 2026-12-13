import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_assets.dart';
import '../theme/app_colors.dart';

/// Renders Caretendy's Warm Stone & Terracotta custom navigation icons as
/// crisp vector SVGs. Active destinations display full Terracotta duotone;
/// inactive destinations stay quiet in Warm Stone.
class CaretendyNavIcon extends StatelessWidget {
  const CaretendyNavIcon({
    super.key,
    required this.destination,
    this.size = 24,
    this.isActive = true,
    this.semanticsLabel,
  });

  final CaretendyNavDestination destination;
  final double size;
  final bool isActive;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final colors = context.colors;
    final assetPath = AppAssets.navIcon(
      destination,
      brightness,
      isActive: isActive,
    );

    return SvgPicture.asset(
      assetPath,
      width: size,
      height: size,
      colorFilter: isActive
          ? null
          : ColorFilter.mode(colors.navInactiveLabel, BlendMode.srcIn),
      semanticsLabel: semanticsLabel,
      excludeFromSemantics: semanticsLabel == null,
    );
  }
}
