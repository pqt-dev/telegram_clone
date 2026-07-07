import 'package:flutter/material.dart';
import 'package:telegram_clone/presentation/core/platform/app_platform.dart';
import 'package:telegram_clone/presentation/extensions/build_context_x.dart';
import 'package:telegram_clone/presentation/theme/app_colors.dart';
import 'package:telegram_clone/presentation/theme/app_motion.dart';
import 'package:telegram_clone/presentation/theme/app_theme_extension.dart';
import 'package:telegram_clone/presentation/theme/app_typography.dart';

import 'app_text.dart';

/// `primary` is a solid filled action; `text`/`destructive` render as plain
/// text (e.g. nav-bar "Cancel"/"Done", dialog buttons) with no fill, matching
/// Telegram's flat button language instead of Material's elevated default.
enum AppButtonVariant { primary, text, destructive }

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.title,
    this.titleColor,
    this.backgroundColor,
    this.onPressed,
    this.width,
    this.height,
    this.padding,
    this.shape,
    this.variant = AppButtonVariant.primary,
  });

  final String title;
  final Color? titleColor;
  final Color? backgroundColor;
  final VoidCallback? onPressed;
  final double? width;
  final double? height;
  final EdgeInsets? padding;
  final OutlinedBorder? shape;
  final AppButtonVariant variant;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onPressed == null || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final isFilled = widget.variant == AppButtonVariant.primary;
    final defaultTextColor = switch (widget.variant) {
      AppButtonVariant.primary => context.color(Palette.primaryButtonText),
      AppButtonVariant.destructive => AppColors.error,
      AppButtonVariant.text => AppColors.telegramBlue,
    };
    final background = widget.backgroundColor ?? context.color(Palette.primaryButtonBackground);
    final textColor = widget.titleColor ?? defaultTextColor;
    final shape =
        widget.shape ??
        const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10)));
    final padding = widget.padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 12);
    final textStyle = AppTypography.button.copyWith(color: textColor, fontWeight: FontWeight.w600);

    final label = SizedBox(
      width: widget.width,
      height: widget.height,
      child: Container(
        padding: padding,
        alignment: Alignment.center,
        decoration: isFilled ? ShapeDecoration(color: background, shape: shape) : null,
        child: AppText(text: widget.title, maxLines: 1, style: textStyle),
      ),
    );

    if (AppPlatform.isIOS) {
      return GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapCancel: () => _setPressed(false),
        onTapUp: (_) => _setPressed(false),
        onTap: widget.onPressed,
        child: AnimatedOpacity(
          duration: AppDurations.fast,
          opacity: _pressed ? 0.6 : 1,
          child: label,
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      shape: isFilled ? shape : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onPressed,
        splashColor: AppColors.androidRipple,
        highlightColor: AppColors.androidRipple,
        child: label,
      ),
    );
  }
}
