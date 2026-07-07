import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';

import '../../../../core/di/injection.dart';
import '../../../core/widgets/app_bar_view.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_loader.dart';
import '../../../theme/app_colors.dart';
import '../../../router/app_routes.dart';
import '../auth_cubit.dart';
import '../auth_state.dart';

class OtpScreen extends StatefulWidget {
  final String phone;
  const OtpScreen({super.key, required this.phone});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _pinController = TextEditingController();

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthCubit>(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          switch (state) {
            case AuthAuthenticated(:final user):
              // New users (display_name == 'User') go to profile setup first
              if (user.displayName == 'User') {
                context.go(AppRoutes.setupProfile);
              } else {
                context.go(AppRoutes.chats);
              }
            case AuthError(:final message):
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(message),
                  backgroundColor: AppColors.error,
                ),
              );
              _pinController.clear();
            default:
              break;
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          // Underline-style pin theme (Telegram-style)
          final defaultPinTheme = PinTheme(
            width: 48,
            height: 56,
            textStyle: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.lightDivider,
                  width: 2,
                ),
              ),
            ),
          );

          final focusedPinTheme = defaultPinTheme.copyWith(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.telegramBlue,
                  width: 2,
                ),
              ),
            ),
          );

          final submittedPinTheme = defaultPinTheme.copyWith(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.telegramBlue,
                  width: 2,
                ),
              ),
            ),
          );

          return Scaffold(
            appBar: const AppBarView(),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 48),
                    // Message icon in blue circle
                    Container(
                      width: 96,
                      height: 96,
                      decoration: const BoxDecoration(
                        color: AppColors.telegramBlue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.message_rounded,
                        size: 48,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      widget.phone,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'We have sent you an SMS with a code.\nPlease enter it below.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.secondaryText,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 40),
                    // PIN input with underline style
                    Pinput(
                      controller: _pinController,
                      length: 6,
                      autofocus: true,
                      defaultPinTheme: defaultPinTheme,
                      focusedPinTheme: focusedPinTheme,
                      submittedPinTheme: submittedPinTheme,
                      separatorBuilder: (index) =>
                          const SizedBox(width: 8),
                      onCompleted: (token) {
                        context.read<AuthCubit>().verifyOtp(
                          phone: widget.phone,
                          token: token,
                        );
                      },
                    ),
                    const SizedBox(height: 36),
                    // Loading indicator
                    if (isLoading)
                      const AppLoader(size: 24, strokeWidth: 2.5, color: AppColors.telegramBlue),
                    const Spacer(),
                    AppButton(
                      title: 'Wrong number?',
                      variant: AppButtonVariant.text,
                      onPressed: isLoading ? null : () => context.pop(),
                    ),
                    const SizedBox(height: 16),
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
