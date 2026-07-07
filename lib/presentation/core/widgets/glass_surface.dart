import 'dart:ui';

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// Reusable frosted-glass surface for nav bars, tab bars, dialogs, sheets and
/// the compose FAB — approximates Telegram's 2026 "Liquid Glass" chrome with
/// a blur + translucent tint + a thin top highlight. Not a true refraction
/// shader (out of scope) — just blur/tint/highlight, which reads as "glass"
/// at UI chrome scale.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.blurSigma = 24,
    this.tintColor,
    this.showHighlight = true,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final double blurSigma;
  final Color? tintColor;
  final bool showHighlight;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = tintColor ?? (isDark ? AppColors.glassTintDark : AppColors.glassTintLight);

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tint,
            borderRadius: borderRadius,
            border: showHighlight
                ? const Border(top: BorderSide(color: AppColors.glassHighlight, width: 0.8))
                : null,
          ),
          child: child,
        ),
      ),
    );
  }
}
