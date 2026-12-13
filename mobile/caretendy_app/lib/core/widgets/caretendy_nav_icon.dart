import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';

/// Renders Caretendy's approved custom navigation icons as crisp vector SVGs,
/// automatically selecting the Light or Dark asset variant.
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
    final assetPath = AppAssets.navIcon(destination, brightness);

    return Opacity(
      opacity: isActive ? 1.0 : 0.72,
      child: SvgPicture.asset(
        assetPath,
        width: size,
        height: size,
        semanticsLabel: semanticsLabel,
        excludeFromSemantics: semanticsLabel == null,
      ),
    );
  }
}
