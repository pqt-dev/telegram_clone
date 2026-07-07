import 'package:flutter/animation.dart';

/// Shared animation timing so every custom effect (bubble entrance, button
/// press feedback, sheet transitions) feels consistent app-wide.
abstract final class AppDurations {
  static const fast = Duration(milliseconds: 150);
  static const medium = Duration(milliseconds: 200);
  static const slow = Duration(milliseconds: 250);
}

abstract final class AppCurves {
  static const enter = Curves.easeOutCubic;
  static const exit = Curves.easeInCubic;
}
