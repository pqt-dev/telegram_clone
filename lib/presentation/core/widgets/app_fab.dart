import 'package:flutter/material.dart';
import 'package:telegram_clone/presentation/core/platform/app_platform.dart';
import 'package:telegram_clone/presentation/core/widgets/glass_surface.dart';
import 'package:telegram_clone/presentation/theme/app_colors.dart';
import 'package:telegram_clone/presentation/theme/app_motion.dart';

/// Telegram's compose FAB has a soft brand-colored shadow and no Material
/// elevation halo. iOS gets a scale-down press effect instead of ripple.
class AppFab extends StatefulWidget {
  const AppFab({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 56,
    this.backgroundColor,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final Color? backgroundColor;

  @override
  State<AppFab> createState() => _AppFabState();
}

class _AppFabState extends State<AppFab> {
  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final color = widget.backgroundColor ?? AppColors.telegramBlue;
    final icon = Icon(widget.icon, color: AppColors.white, size: widget.size * 0.43);
    final shadow = BoxShadow(
      color: AppColors.fabShadow,
      blurRadius: 12,
      offset: const Offset(0, 4),
    );
    final glass = SizedBox(
      width: widget.size,
      height: widget.size,
      child: GlassSurface(
        borderRadius: BorderRadius.circular(widget.size / 2),
        tintColor: color.withValues(alpha: 0.55),
        child: Center(child: icon),
      ),
    );

    if (AppPlatform.isIOS) {
      return GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapCancel: () => _setPressed(false),
        onTapUp: (_) => _setPressed(false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _pressed ? 0.9 : 1,
          duration: AppDurations.fast,
          curve: AppCurves.enter,
          child: Container(
            decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [shadow]),
            child: glass,
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [shadow]),
      child: Material(
        color: AppColors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: widget.onPressed, child: glass),
      ),
    );
  }
}
