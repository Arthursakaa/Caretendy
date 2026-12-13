import 'package:flutter/widgets.dart';

/// Caretendy 4dp spacing scale (`DESIGN_SYSTEM.md` §4).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double space40 = 40;
  static const double space48 = 48;

  // Layout rhythm constants
  static const double screenMargin = lg;
  static const double gutter = lg;
  static const double minTouchTarget = space48;

  // Standard EdgeInsets helpers
  static const EdgeInsets screenHorizontal = EdgeInsets.symmetric(
    horizontal: screenMargin,
  );
  static const EdgeInsets screenAll = EdgeInsets.all(screenMargin);
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets listTilePadding = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: md,
  );
}
