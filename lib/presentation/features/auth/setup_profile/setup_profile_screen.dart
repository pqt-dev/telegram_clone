import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/injection.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_loader.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../auth_cubit.dart';
import '../auth_state.dart';

class SetupProfileScreen extends StatefulWidget {
  const SetupProfileScreen({super.key});

  @override
  State<SetupProfileScreen> createState() => _SetupProfileScreenState();
}

class _SetupProfileScreenState extends State<SetupProfileScreen> {
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  XFile? _avatarFile;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (file != null) setState(() => _avatarFile = file);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthCubit>(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            context.go(AppRoutes.chats);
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
          return Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 32),
                    // Subtitle description
                    const Text(
                      'Enter your name and optionally add\na profile photo.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.secondaryText,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    // Avatar picker
                    GestureDetector(
                      onTap: _pickAvatar,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 52,
                            backgroundColor: AppColors.telegramBlue,
                            backgroundImage: _avatarFile != null
                                ? FileImage(File(_avatarFile!.path))
                                : null,
                            child: _avatarFile == null
                                ? const Icon(
                                    Icons.camera_alt_outlined,
                                    size: 44,
                                    color: AppColors.white,
                                  )
                                : null,
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.telegramBlue,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 16,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tap to set a profile photo',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Name field
                    AppTextField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      autofocus: true,
                      variant: AppTextFieldVariant.underline,
                      hintText: 'First Name (required)',
                      textStyle: const TextStyle(fontSize: 16, color: AppColors.primaryText),
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: AppColors.telegramBlue,
                        size: 20,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    // Username field
                    AppTextField(
                      controller: _usernameController,
                      variant: AppTextFieldVariant.underline,
                      hintText: 'Username (optional)',
                      textStyle: const TextStyle(fontSize: 16, color: AppColors.primaryText),
                      prefixIcon: const Icon(
                        Icons.alternate_email,
                        color: AppColors.telegramBlue,
                        size: 20,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Text(
                          'You can choose a username so others can find you.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    // Done button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: isLoading
                          ? const Center(child: AppLoader(size: 22, strokeWidth: 2.5))
                          : AppButton(
                              title: 'Done',
                              width: double.infinity,
                              height: 50,
                              backgroundColor: _nameController.text.trim().isEmpty
                                  ? AppColors.telegramBlue.withValues(alpha: 0.5)
                                  : null,
                              onPressed: _nameController.text.trim().isEmpty
                                  ? null
                                  : () {
                                      final username = _usernameController.text.trim();
                                      context.read<AuthCubit>().updateProfile(
                                        displayName: _nameController.text.trim(),
                                        username: username.isEmpty ? null : username,
                                        avatarFile: _avatarFile != null
                                            ? File(_avatarFile!.path)
                                            : null,
                                      );
                                    },
                            ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
