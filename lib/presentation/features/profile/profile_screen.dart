import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../domain/entities/user.dart';
import '../../core/platform/app_platform.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/app_bar_view.dart';
import '../../core/widgets/app_loader.dart';
import '../../router/app_routes.dart';
import '../../theme/app_colors.dart';
import '../auth/auth_cubit.dart';
import '../auth/auth_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserEntity? _currentUser;

  void _onProfileLoaded(UserEntity user) {
    _currentUser = user;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthCubit>()..loadProfile(),
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          if (state is AuthAuthenticated) _onProfileLoaded(state.user);
          final user = _currentUser;

          return Scaffold(
            appBar: AppBarView(
              title: 'Profile',
              canBack: false,
              actions: [
                IconButton(
                  icon: Icon(
                    AppPlatform.isIOS ? CupertinoIcons.pencil : Icons.edit_outlined,
                  ),
                  onPressed: () => context.push(AppRoutes.editProfile),
                ),
              ],
            ),
            body: user == null
                ? const Center(child: AppLoader())
                : ListView(
                    children: [
                      const SizedBox(height: 24),
                      Center(
                        child: Column(
                          children: [
                            AppAvatar(name: user.displayName, imageUrl: user.avatarUrl, size: 96),
                            const SizedBox(height: 12),
                            Text(
                              user.displayName,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            if (user.username != null && user.username!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                '@${user.username}',
                                style: const TextStyle(fontSize: 14, color: AppColors.secondaryText),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      _ProfileInfoRow(
                        icon: Icons.phone_outlined,
                        color: const Color(0xFF2CA5E0),
                        label: 'Mobile',
                        value: user.phone,
                      ),
                      if (user.username != null && user.username!.isNotEmpty)
                        _ProfileInfoRow(
                          icon: Icons.alternate_email,
                          color: const Color(0xFF5AC8FA),
                          label: 'Username',
                          value: '@${user.username}',
                        ),
                      if (user.bio != null && user.bio!.isNotEmpty)
                        _ProfileInfoRow(
                          icon: Icons.info_outline,
                          color: const Color(0xFF9B59B6),
                          label: 'Bio',
                          value: user.bio!,
                        ),
                      const SizedBox(height: 32),
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _ProfileInfoRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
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
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          title: Text(value),
          subtitle: Text(label, style: const TextStyle(color: AppColors.secondaryText, fontSize: 12)),
        ),
        const Divider(height: 0, indent: 60),
      ],
    );
  }
}
