import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:telegram_clone/generated/locale_keys.g.dart';

import '../../extensions/build_context_x.dart';
import '../platform/app_platform.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text.dart';
import '../widgets/glass_surface.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme_extension.dart';

class AppDialog extends StatelessWidget {
  const AppDialog({
    this.title,
    this.message = '',
    this.content,
    this.confirmText,
    this.cancelText,
    this.onCancel,
    this.onConfirm,
    this.isDestructiveAction = false,

    /// If [canPopBySystem] is set to false,
    /// the back navigation gesture (like the system back button or swipe gesture)
    /// will be disabled.
    this.canPopBySystem = true,
    super.key,
  });

  final String? title;
  final String message;

  /// Overrides [message] with an arbitrary widget (e.g. a form field) when set.
  final Widget? content;
  final String? confirmText;
  final String? cancelText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final bool isDestructiveAction;
  final bool canPopBySystem;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: canPopBySystem,
      child: AppPlatform.isIOS ? _buildCupertino(context) : _buildMaterial(context),
    );
  }

  Widget _buildCupertino(BuildContext context) {
    return CupertinoAlertDialog(
      title: title != null ? Text(title!) : null,
      content: content ?? Text(message),
      actions: [
        if (onCancel != null)
          CupertinoDialogAction(
            onPressed: onCancel,
            child: Text(cancelText ?? LocaleKeys.cancel.tr()),
          ),
        if (onConfirm != null)
          CupertinoDialogAction(
            isDestructiveAction: isDestructiveAction,
            onPressed: onConfirm,
            child: Text(confirmText ?? LocaleKeys.ok.tr()),
          ),
      ],
    );
  }

  Widget _buildMaterial(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.transparent,
      child: Column(
        mainAxisSize: .min,
        children: [
          GlassSurface(
            borderRadius: const BorderRadius.all(Radius.circular(16.0)),
            child: _buildBody,
          ),
        ],
      ),
    );
  }

  Widget get _buildBody {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Builder(
              builder: (context) {
                return SizedBox(
                  width: double.infinity,
                  child: AppText(
                    text: title!,
                    color: context.color(Palette.primaryTextColor),
                    textAlign: TextAlign.center,
                  ),
                );
              },
            ),
          content ??
              Builder(
                builder: (context) {
                  return SizedBox(
                    width: double.infinity,
                    child: AppText(
                      text: message,
                      color: context.color(Palette.primaryTextColor),
                      textAlign: TextAlign.center,
                    ),
                  );
                },
              ),
          _buildActions,
        ],
      ),
    );
  }

  Widget get _buildActions {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: 16.0,
      children: [
        if (onCancel != null)
          AppButton(
            title: cancelText ?? LocaleKeys.cancel.tr(),
            variant: AppButtonVariant.text,
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            onPressed: onCancel,
          ),
        if (onConfirm != null)
          AppButton(
            title: confirmText ?? LocaleKeys.ok.tr(),
            variant: isDestructiveAction ? AppButtonVariant.destructive : AppButtonVariant.text,
            titleColor: isDestructiveAction ? AppColors.error : null,
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            onPressed: onConfirm,
          ),
      ],
    );
  }
}
