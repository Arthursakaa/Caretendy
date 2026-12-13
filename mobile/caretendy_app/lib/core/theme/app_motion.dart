import 'package:flutter/widgets.dart';

/// Restrained motion durations honoring Android reduced-motion settings.
abstract final class AppMotion {
  static const Duration press = Duration(milliseconds: 90);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 200);

  static const Curve pressCurve = Curves.easeOutCubic;
  static const Curve standardCurve = Curves.easeOut;

  /// Returns [Duration.zero] when the user has enabled Remove Animations.
  static Duration effective(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}
