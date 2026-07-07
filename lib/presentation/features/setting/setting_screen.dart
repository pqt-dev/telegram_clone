import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

import '../../../core/di/injection.dart';
import '../../../domain/repositories/auth/auth_repository.dart';
import '../../../generated/locale_keys.g.dart';
import '../../core/dialogs/app_dialog.dart';
import '../../core/platform/app_platform.dart';
import '../../core/widgets/app_action_sheet.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/app_bar_view.dart';
import '../../core/widgets/app_loader.dart';
import '../../router/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/theme_cubit.dart';
import '../auth/auth_cubit.dart';
import '../auth/auth_state.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  String _themeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => LocaleKeys.theme_light.tr(),
      ThemeMode.dark => LocaleKeys.theme_dark.tr(),
      ThemeMode.system => LocaleKeys.theme_system.tr(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthCubit>(),
      child: Builder(builder: _buildScaffold),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final displayName =
        user?.userMetadata?['display_name'] as String? ?? 'User';
    final avatarUrl = user?.userMetadata?['avatar_url'] as String?;
    final phone = user?.phone ?? '';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBarView(title: LocaleKeys.setting.tr(), canBack: false),
        body: ListView(
          children: [
            // ── Profile header ──────────────────────────────────────
            BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                final isUploading = state is AuthLoading;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: GestureDetector(
                    onTap: isUploading
                        ? null
                        : () => context.push(AppRoutes.editProfile),
                    child: Stack(
                      children: [
                        AppAvatar(
                          name: displayName,
                          imageUrl: avatarUrl,
                          size: 72,
                        ),
                        if (isUploading)
                          Positioned.fill(
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.black38,
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: AppLoader(size: 24, strokeWidth: 2, color: Colors.white),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  title: Text(
                    displayName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (phone.isNotEmpty)
                        Text(
                          phone,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.secondaryText,
                          ),
                        ),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.qr_code,
                      color: AppColors.telegramBlue,
                    ),
                    onPressed: () {},
                  ),
                  onTap: isUploading
                      ? null
                      : () => context.push(AppRoutes.editProfile),
                );
              },
            ),

            // ── Quick action row ─────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isDark
                        ? AppColors.darkSecondaryBackground
                        : AppColors.lightDivider,
                  ),
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  _QuickAction(
                    icon: Icons.star_outline,
                    label: 'Saved',
                    onTap: () {},
                  ),
                  _QuickAction(
                    icon: Icons.notifications_outlined,
                    label: 'Notifications',
                    onTap: () {},
                  ),
                  _QuickAction(
                    icon: Icons.call_outlined,
                    label: 'Calls',
                    onTap: () {},
                  ),
                ],
              ),
            ),

            // ── Section 1 ────────────────────────────────────────────
            _SettingItem(
              icon: Icons.notifications_outlined,
              color: const Color(0xFFFF3B30),
              title: 'Notifications and Sounds',
              onTap: () {},
            ),
            _SettingItem(
              icon: Icons.lock_outline,
              color: const Color(0xFF34AADC),
              title: 'Privacy and Security',
              onTap: () {},
            ),
            _SettingItem(
              icon: Icons.data_saver_off_outlined,
              color: const Color(0xFF4CD964),
              title: 'Data and Storage',
              onTap: () {},
            ),
            _SettingItem(
              icon: Icons.chat_bubble_outline,
              color: const Color(0xFF2CA5E0),
              title: 'Chat Settings',
              onTap: () {},
            ),
            _SettingItem(
              icon: Icons.device_hub_outlined,
              color: const Color(0xFF9B59B6),
              title: 'Devices',
              onTap: () {},
            ),

            // ── Divider ──────────────────────────────────────────────
            SizedBox(
              height: 8,
              child: ColoredBox(
                color: isDark
                    ? AppColors.darkBackground
                    : AppColors.lightSecondaryBackground,
              ),
            ),

            // ── Section 2: Appearance ────────────────────────────────
            ListTile(
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF5AC8FA),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.language, color: Colors.white, size: 20),
              ),
              title: Text(LocaleKeys.language.tr()),
              trailing: Text(
                context.locale.languageCode.toUpperCase(),
                style: const TextStyle(color: AppColors.secondaryText),
              ),
              onTap: () => AppActionSheet.show(
                context,
                title: LocaleKeys.language.tr(),
                actions: context.supportedLocales
                    .map(
                      (l) => AppActionSheetAction(
                        label: l.languageCode.toUpperCase(),
                        isSelected: l == context.locale,
                        onTap: () => context.setLocale(l),
                      ),
                    )
                    .toList(),
              ),
            ),
            const Divider(height: 0, indent: 60),

            BlocBuilder<ThemeCubit, ThemeMode>(
              builder: (context, mode) {
                return ListTile(
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF9B59B6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.brightness_6_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  title: Text(LocaleKeys.theme.tr()),
                  trailing: Text(
                    _themeLabel(mode),
                    style: const TextStyle(color: AppColors.secondaryText),
                  ),
                  onTap: () => AppActionSheet.show(
                    context,
                    title: LocaleKeys.theme.tr(),
                    actions: ThemeMode.values
                        .map(
                          (m) => AppActionSheetAction(
                            label: _themeLabel(m),
                            isSelected: m == mode,
                            onTap: () => context.read<ThemeCubit>().setTheme(m),
                          ),
                        )
                        .toList(),
                  ),
                );
              },
            ),

            // ── Divider ──────────────────────────────────────────────
            SizedBox(
              height: 8,
              child: ColoredBox(
                color: isDark
                    ? AppColors.darkBackground
                    : AppColors.lightSecondaryBackground,
              ),
            ),

            // ── Sign Out ─────────────────────────────────────────────
            ListTile(
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.logout, color: Colors.white, size: 20),
              ),
              title: const Text(
                'Sign Out',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () => _confirmSignOut(context),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AppDialog(
        title: 'Sign Out',
        message: 'Are you sure you want to sign out?',
        cancelText: 'Cancel',
        confirmText: 'Sign Out',
        isDestructiveAction: true,
        onCancel: () => Navigator.pop(dialogContext),
        onConfirm: () async {
          Navigator.pop(dialogContext);
          await getIt<AuthRepository>().signOut();
          if (context.mounted) context.go(AppRoutes.phone);
        },
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.telegramBlue, size: 26),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.telegramBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final VoidCallback onTap;

  const _SettingItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          title: Text(title),
          trailing: Icon(
            AppPlatform.isIOS ? CupertinoIcons.chevron_right : Icons.chevron_right,
            color: AppColors.secondaryText,
            size: AppPlatform.isIOS ? 18 : 24,
          ),
          onTap: onTap,
        ),
        const Divider(height: 0, indent: 60),
      ],
    );
  }
}
