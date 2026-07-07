import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/injection.dart';
import '../../../../domain/entities/user.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_bar_view.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_loader.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../theme/app_colors.dart';
import '../../auth/auth_cubit.dart';
import '../../auth/auth_state.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();
  XFile? _avatarFile;
  UserEntity? _currentUser;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _onProfileLoaded(UserEntity user) {
    if (_currentUser != null) return;
    _currentUser = user;
    _nameController.text = user.displayName;
    _usernameController.text = user.username ?? '';
    _bioController.text = user.bio ?? '';
  }

  Future<void> _pickAvatar() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (file != null) setState(() => _avatarFile = file);
  }

  void _save(BuildContext context) {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    final username = _usernameController.text.trim();
    final bio = _bioController.text.trim();
    context.read<AuthCubit>().updateProfile(
          displayName: name,
          username: username.isEmpty ? null : username,
          bio: bio.isEmpty ? null : bio,
          avatarFile: _avatarFile != null ? File(_avatarFile!.path) : null,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthCubit>()..loadProfile(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            _onProfileLoaded(state.user);
            if (_currentUser != null) Navigator.pop(context);
          }
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          if (state is AuthAuthenticated && _currentUser == null) {
            _onProfileLoaded(state.user);
          }

          final isDark = Theme.of(context).brightness == Brightness.dark;

          return Scaffold(
            appBar: AppBarView(
              title: 'Edit Profile',
              canBack: false,
              leading: AppButton(
                title: 'Cancel',
                variant: AppButtonVariant.text,
                titleColor: AppColors.white,
                padding: EdgeInsets.zero,
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                AppButton(
                  title: 'Done',
                  variant: AppButtonVariant.text,
                  titleColor: isLoading ? AppColors.white.withValues(alpha: 0.5) : AppColors.white,
                  onPressed: isLoading ? null : () => _save(context),
                ),
              ],
            ),
            body: isLoading && _currentUser == null
                ? const Center(child: AppLoader())
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        // ── Avatar section ──────────────────────────
                        Container(
                          width: double.infinity,
                          color: isDark
                              ? AppColors.darkSecondaryBackground
                              : AppColors.lightSecondaryBackground,
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: _pickAvatar,
                                child: Stack(
                                  children: [
                                    _avatarFile != null
                                        ? CircleAvatar(
                                            radius: 45,
                                            backgroundImage: FileImage(
                                              File(_avatarFile!.path),
                                            ),
                                          )
                                        : AppAvatar(
                                            name:
                                                _currentUser?.displayName ?? '',
                                            imageUrl: _currentUser?.avatarUrl,
                                            size: 90,
                                          ),
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        width: 28,
                                        height: 28,
                                        decoration: const BoxDecoration(
                                          color: AppColors.telegramBlue,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt,
                                          size: 15,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_currentUser != null) ...[
                                const SizedBox(height: 12),
                                Text(
                                  _currentUser!.displayName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (_currentUser!.phone.isNotEmpty)
                                  Text(
                                    _currentUser!.phone,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.secondaryText,
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // ── Form fields grouped ──────────────────────
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: AppTextField(
                            controller: _nameController,
                            variant: AppTextFieldVariant.boxed,
                            labelText: 'First Name',
                            hintText: 'Your name',
                            textCapitalization: TextCapitalization.words,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // ── Username ─────────────────────────────────
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: AppTextField(
                            controller: _usernameController,
                            variant: AppTextFieldVariant.boxed,
                            labelText: 'Username',
                            hintText: 'username (optional)',
                            prefixText: '@',
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
                          child: Text(
                            'You can choose a username on Telegram. If you do, people will be able to find you by this username and contact you without needing your phone number.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // ── Bio ──────────────────────────────────────
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: AppTextField(
                            controller: _bioController,
                            variant: AppTextFieldVariant.boxed,
                            labelText: 'Bio',
                            hintText: 'A few words about yourself',
                            maxLines: 4,
                            maxLength: 200,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
                          child: Text(
                            'Any details such as age, occupation or city.\nExample: 23 y.o. designer from San Francisco.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        if (isLoading) const AppLoader(),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }
}
