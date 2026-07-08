import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:telegram_clone/presentation/core/platform/app_platform.dart';

import '../../core/widgets/app_avatar.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';

class MainHomeScreen extends StatelessWidget {
  const MainHomeScreen({required this.navigationShell, super.key});
  final StatefulNavigationShell navigationShell;

  void _onTap(int index) => navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: _FloatingTabBar(currentIndex: navigationShell.currentIndex, onTap: _onTap),
    );
  }
}

/// A pill-shaped, floating bottom bar (matches the current real Telegram
/// app) instead of an edge-to-edge docked bar.
class _FloatingTabBar extends StatelessWidget {
  const _FloatingTabBar({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _labels = ['Chats', 'Contacts', 'Settings', 'Profile'];

  Widget _iconFor(int index, bool selected) {
    switch (index) {
      case 0:
        return Icon(
          AppPlatform.isIOS
              ? (selected ? CupertinoIcons.chat_bubble_fill : CupertinoIcons.chat_bubble)
              : (selected ? Icons.chat_bubble_rounded : Icons.chat_bubble_outline_rounded),
        );
      case 1:
        return Icon(
          AppPlatform.isIOS
              ? (selected ? CupertinoIcons.person_fill : CupertinoIcons.person)
              : (selected ? Icons.person_rounded : Icons.person_outline_rounded),
        );
      case 2:
        return Icon(
          AppPlatform.isIOS
              ? (selected ? CupertinoIcons.gear_alt_fill : CupertinoIcons.gear)
              : (selected ? Icons.settings_rounded : Icons.settings_outlined),
        );
      default:
        return const _ProfileTabIcon();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? AppColors.darkSecondaryBackground : AppColors.lightBackground;
    final inactiveColor = isDark ? AppColors.secondaryTextDark : AppColors.secondaryText;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: background.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: AppColors.glassHighlight, width: 0.8),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: List.generate(_labels.length, (index) {
                final isSelected = index == currentIndex;
                return Expanded(
                  child: _TabItem(
                    icon: _iconFor(index, isSelected),
                    label: _labels[index],
                    isSelected: isSelected,
                    inactiveColor: inactiveColor,
                    onTap: () => onTap(index),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.inactiveColor,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final bool isSelected;
  final Color inactiveColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selectedColor = AppColors.telegramBlue;

    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: AppDurations.fast,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? selectedColor.withValues(alpha: 0.15) : AppColors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: IconTheme(
            data: IconThemeData(color: isSelected ? selectedColor : inactiveColor, size: 22),
            child: icon,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isSelected ? selectedColor : inactiveColor,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );

    if (AppPlatform.isIOS) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: content,
      );
    }

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.androidRipple,
        child: content,
      ),
    );
  }
}

/// The Profile tab shows the current user's own avatar as its icon instead
/// of a generic glyph, matching the real Telegram app.
class _ProfileTabIcon extends StatelessWidget {
  const _ProfileTabIcon();

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final displayName = user?.userMetadata?['display_name'] as String? ?? 'User';
    final avatarUrl = user?.userMetadata?['avatar_url'] as String?;

    return AppAvatar(name: displayName, imageUrl: avatarUrl, size: 22);
  }
}
