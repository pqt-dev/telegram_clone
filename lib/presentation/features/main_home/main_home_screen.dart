import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:telegram_clone/presentation/core/platform/app_platform.dart';

import '../../theme/app_colors.dart';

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
      bottomNavigationBar: AppPlatform.isIOS
          ? _CupertinoTabBar(currentIndex: navigationShell.currentIndex, onTap: _onTap)
          : _MaterialTabBar(currentIndex: navigationShell.currentIndex, onTap: _onTap),
    );
  }
}

class _CupertinoTabBar extends StatelessWidget {
  const _CupertinoTabBar({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? AppColors.darkSecondaryBackground : AppColors.lightBackground;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: CupertinoTabBar(
          currentIndex: currentIndex,
          onTap: onTap,
          backgroundColor: background.withValues(alpha: 0.7),
          activeColor: AppColors.telegramBlue,
          inactiveColor: isDark ? AppColors.secondaryTextDark : AppColors.secondaryText,
          border: const Border(top: BorderSide(color: AppColors.glassHighlight, width: 0.8)),
          items: const [
            BottomNavigationBarItem(icon: Icon(CupertinoIcons.chat_bubble), activeIcon: Icon(CupertinoIcons.chat_bubble_fill), label: 'Chats'),
            BottomNavigationBarItem(icon: Icon(CupertinoIcons.person), activeIcon: Icon(CupertinoIcons.person_fill), label: 'Contacts'),
            BottomNavigationBarItem(icon: Icon(CupertinoIcons.phone), activeIcon: Icon(CupertinoIcons.phone_fill), label: 'Calls'),
            BottomNavigationBarItem(icon: Icon(CupertinoIcons.gear), activeIcon: Icon(CupertinoIcons.gear_alt_fill), label: 'Settings'),
          ],
        ),
      ),
    );
  }
}

class _MaterialTabBar extends StatelessWidget {
  const _MaterialTabBar({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? AppColors.darkSecondaryBackground : AppColors.lightBackground;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.glassHighlight, width: 0.8)),
          ),
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: onTap,
            elevation: 0,
            backgroundColor: background.withValues(alpha: 0.7),
            type: BottomNavigationBarType.fixed,
            selectedFontSize: 10,
            unselectedFontSize: 10,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.chat_bubble_outline_rounded),
                activeIcon: Icon(Icons.chat_bubble_rounded),
                label: 'Chats',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded),
                activeIcon: Icon(Icons.person_rounded),
                label: 'Contacts',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.phone_outlined),
                activeIcon: Icon(Icons.phone_rounded),
                label: 'Calls',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_outlined),
                activeIcon: Icon(Icons.settings_rounded),
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
