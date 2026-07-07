import 'package:flutter/foundation.dart';

/// Single source of truth for platform-adaptive UI decisions.
///
/// Uses [defaultTargetPlatform] instead of `dart:io Platform` so it stays
/// consistent under widget tests and `debugDefaultTargetPlatformOverride`.
abstract final class AppPlatform {
  static bool get isIOS => defaultTargetPlatform == TargetPlatform.iOS;

  static bool get isAndroid => defaultTargetPlatform == TargetPlatform.android;
}
