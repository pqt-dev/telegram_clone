import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:telegram_clone/generated/locale_keys.g.dart';
import 'package:telegram_clone/presentation/core/platform/app_platform.dart';
import 'package:telegram_clone/presentation/core/widgets/glass_surface.dart';
import 'package:telegram_clone/presentation/theme/app_colors.dart';

class AppActionSheetAction {
  const AppActionSheetAction({
    required this.label,
    this.icon,
    this.isDestructive = false,
    this.isSelected = false,
    this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool isDestructive;
  final bool isSelected;
  final VoidCallback? onTap;
}

/// Contextual choice menu (Settings language/theme picker, chat overflow
/// menus): renders as a native `CupertinoActionSheet` on iOS and a flat
/// Material bottom sheet on Android, instead of a `DropdownButton`/`PopupMenu`.
abstract final class AppActionSheet {
  static Future<void> show(
    BuildContext context, {
    String? title,
    required List<AppActionSheetAction> actions,
  }) {
    if (AppPlatform.isIOS) return _showCupertino(context, title: title, actions: actions);
    return _showMaterial(context, title: title, actions: actions);
  }

  static Future<void> _showCupertino(
    BuildContext context, {
    String? title,
    required List<AppActionSheetAction> actions,
  }) {
    return showCupertinoModalPopup<void>(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        title: title != null ? Text(title) : null,
        actions: [
          for (final action in actions)
            CupertinoActionSheetAction(
              isDestructiveAction: action.isDestructive,
              onPressed: () {
                Navigator.of(sheetContext).pop();
                action.onTap?.call();
              },
              child: Text(action.isSelected ? '${action.label}  ✓' : action.label),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(sheetContext).pop(),
          child: Text(LocaleKeys.cancel.tr()),
        ),
      ),
    );
  }

  static Future<void> _showMaterial(
    BuildContext context, {
    String? title,
    required List<AppActionSheetAction> actions,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.transparent,
      showDragHandle: true,
      builder: (sheetContext) => GlassSurface(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      style: const TextStyle(color: AppColors.secondaryText, fontSize: 13),
                    ),
                  ),
                ),
              for (final action in actions)
                ListTile(
                  leading: action.icon != null
                      ? Icon(
                          action.icon,
                          color: action.isDestructive ? AppColors.error : AppColors.telegramBlue,
                        )
                      : null,
                  title: Text(
                    action.label,
                    style: TextStyle(color: action.isDestructive ? AppColors.error : null),
                  ),
                  trailing: SizedBox(
                    width: 24,
                    child: action.isSelected
                        ? const Icon(Icons.check, color: AppColors.telegramBlue)
                        : null,
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    action.onTap?.call();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
