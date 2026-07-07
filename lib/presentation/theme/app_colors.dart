import 'package:flutter/material.dart';

abstract final class AppColors {
  // Telegram brand
  static const telegramBlue = Color(0xFF2CA5E0);
  static const telegramDarkBlue = Color(0xFF1A7CB8);
  static const telegramLightBlue = Color(0xFF64B5F6);

  // Light theme
  static const lightBackground = Color(0xFFFFFFFF);
  static const lightSecondaryBackground = Color(0xFFF1F3F5);
  static const lightChatBackground = Color(0xFFDAEDFF);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightDivider = Color(0xFFE5E5EA);

  // Dark theme
  static const darkBackground = Color(0xFF0E1621);
  static const darkSecondaryBackground = Color(0xFF1C2733);
  static const darkSurface = Color(0xFF17212B);
  static const darkDivider = Color(0xFF2C3E50);

  // Message bubbles
  static const outgoingBubble = Color(0xFFEFFDDE);
  static const incomingBubble = Color(0xFFFFFFFF);
  static const outgoingBubbleDark = Color(0xFF2B5278);
  static const incomingBubbleDark = Color(0xFF182533);

  // Text
  static const primaryText = Color(0xFF000000);
  static const secondaryText = Color(0xFF8E8E93);
  static const primaryTextDark = Color(0xFFFFFFFF);
  static const secondaryTextDark = Color(0xFF7D8B99);
  static const linkText = Color(0xFF2CA5E0);

  // Status
  static const online = Color(0xFF4CAF50);
  static const offline = Color(0xFF9E9E9E);

  // General
  static const error = Color(0xFFCF2A2A);
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const transparent = Colors.transparent;

  // Adaptive separators (iOS hairline vs Android divider) and overlays
  static const iosSeparatorLight = Color(0x4D3C3C43);
  static const iosSeparatorDark = Color(0xA6545458);
  static const androidRipple = Color(0x1F2CA5E0);
  static const scrim = Color(0x66000000);
  static const fabShadow = Color(0x4D2CA5E0);

  // Liquid Glass surfaces (Telegram 2026 frosted-glass chrome)
  static const glassTintLight = Color(0xB3FFFFFF);
  static const glassTintDark = Color(0xB31C2733);
  static const glassHighlight = Color(0x4DFFFFFF);
  static const glassBlueTint = Color(0xB32CA5E0);

  // Legacy (keep for compatibility)
  static const black87 = Color(0xDE000000);
  static const black54 = Color(0x8A000000);
  static const black12 = Color(0x1F000000);
  static const white70 = Color(0xB3FFFFFF);
  static const white12 = Color(0x1FFFFFFF);
  static const gray70 = Color(0xFFEEEEEE);
  static const gray410 = Color(0xFF979797);
  static const crimsonRed = Color(0xFFCF2A2A);
  static const yellowOcher = Color(0xFFDF9527);
}
