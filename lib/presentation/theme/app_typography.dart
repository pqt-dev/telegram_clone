import 'package:flutter/material.dart';
import 'package:telegram_clone/presentation/core/platform/app_platform.dart';

/// Telegram-style type scale, split per platform so text renders with the
/// system font (San Francisco on iOS, Roboto on Android) at Telegram's
/// actual sizes instead of Material's generic defaults.
abstract final class AppTypography {
  static TextStyle get title => AppPlatform.isIOS
      ? const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.4)
      : const TextStyle(fontSize: 20, fontWeight: FontWeight.w500);

  static TextStyle get navTitle => AppPlatform.isIOS
      ? const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -0.4)
      : const TextStyle(fontSize: 20, fontWeight: FontWeight.w500);

  static TextStyle get body => AppPlatform.isIOS
      ? const TextStyle(fontSize: 17, fontWeight: FontWeight.w400, letterSpacing: -0.2)
      : const TextStyle(fontSize: 16, fontWeight: FontWeight.w400);

  static TextStyle get secondary => AppPlatform.isIOS
      ? const TextStyle(fontSize: 15, fontWeight: FontWeight.w400, letterSpacing: -0.2)
      : const TextStyle(fontSize: 14, fontWeight: FontWeight.w400);

  static TextStyle get caption => AppPlatform.isIOS
      ? const TextStyle(fontSize: 13, fontWeight: FontWeight.w400, letterSpacing: -0.1)
      : const TextStyle(fontSize: 12, fontWeight: FontWeight.w400);

  static TextStyle get button => AppPlatform.isIOS
      ? const TextStyle(fontSize: 17, fontWeight: FontWeight.w400, letterSpacing: -0.4)
      : const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.1);
}
