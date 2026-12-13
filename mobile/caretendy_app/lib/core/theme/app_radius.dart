import 'package:flutter/widgets.dart';

/// Caretendy corner radius tokens (`DESIGN_SYSTEM.md` §4 & Stitch specs).
abstract final class AppRadius {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double sheet = 20;
  static const double xl = 24;
  static const double pill = 9999;

  static final BorderRadius control = BorderRadius.circular(sm);
  static final BorderRadius card = BorderRadius.circular(lg);
  static final BorderRadius cardCompact = BorderRadius.circular(md);
  static final BorderRadius bottomSheet = const BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
  static final BorderRadius dialog = BorderRadius.circular(sheet);
  static final BorderRadius full = BorderRadius.circular(pill);
}
