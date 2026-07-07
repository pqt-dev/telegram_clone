import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:telegram_clone/presentation/core/platform/app_platform.dart';
import 'package:telegram_clone/presentation/theme/app_colors.dart';
import 'package:telegram_clone/presentation/theme/app_typography.dart';

import 'app_text.dart';

class AppBarView extends StatelessWidget implements PreferredSizeWidget {
  const AppBarView({
    super.key,
    this.title,
    this.onBack,
    this.actions,
    this.leading,
    this.canBack = true,
    this.widthIconLeading,
    this.heightIconLeading,
    this.backgroundColor,
    this.titleColor,
  });

  final String? title;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final bool canBack;
  final Widget? leading;
  final double? widthIconLeading;
  final double? heightIconLeading;
  final Color? backgroundColor;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final leadingWidget = leading != null
        ? Padding(
            padding: const EdgeInsets.only(left: 24.0),
            child: leading,
          )
        : (canBack ? _BackButton(onBack: onBack) : null);

    final titleWidget = title != null
        ? AppText(
            text: title!,
            style: AppTypography.navTitle.copyWith(color: titleColor),
          )
        : null;

    final appBar = AppBar(
      scrolledUnderElevation: 0,
      elevation: 0,
      backgroundColor:
          (backgroundColor ?? Theme.of(context).appBarTheme.backgroundColor)?.withValues(alpha: 0.72),
      centerTitle: false,
      leading: leadingWidget,
      title: titleWidget,
      actions: actions,
    );

    // Liquid-glass chrome: blur what scrolls behind the bar + a hairline
    // highlight where the glass meets content, on both platforms.
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.glassHighlight, width: 0.8)),
          ),
          child: appBar,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _BackButton extends StatelessWidget {
  const _BackButton({this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => onBack != null ? onBack!() : context.pop(),
      icon: Icon(AppPlatform.isIOS ? CupertinoIcons.back : Icons.arrow_back),
    );
  }
}
