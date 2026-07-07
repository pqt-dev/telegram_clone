import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_loader.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../theme/app_colors.dart';
import '../../../router/app_routes.dart';
import '../auth_cubit.dart';
import '../auth_state.dart';

class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final _phoneController = TextEditingController();
  String _countryCode = '+84';

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String get _fullPhone => '$_countryCode${_phoneController.text.trim()}';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthCubit>(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          switch (state) {
            case AuthOtpSent(:final phone):
              context.push(AppRoutes.otp, extra: phone);
            case AuthAuthenticated():
              context.go(AppRoutes.chats);
            case AuthError(:final message):
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(message),
                  backgroundColor: AppColors.error,
                ),
              );
            default:
              break;
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          return Scaffold(
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(height: 64),
                            // Telegram-style logo circle
                            Container(
                              width: 96,
                              height: 96,
                              decoration: const BoxDecoration(
                                color: AppColors.telegramBlue,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.send_rounded,
                                size: 48,
                                color: AppColors.white,
                              ),
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Your Phone',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Please confirm your country code\nand enter your phone number.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                color: AppColors.secondaryText,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 36),
                            // Country code row
                            Container(
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: AppColors.lightDivider,
                                    width: 0.5,
                                  ),
                                ),
                              ),
                              child: _CountryCodePicker(
                                code: _countryCode,
                                onChanged: (code) =>
                                    setState(() => _countryCode = code),
                              ),
                            ),
                            // Phone number field
                            AppTextField(
                              controller: _phoneController,
                              textInputType: TextInputType.phone,
                              autofocus: true,
                              variant: AppTextFieldVariant.underline,
                              hintText: 'Phone Number',
                              textStyle: const TextStyle(
                                fontSize: 16,
                                color: AppColors.primaryText,
                              ),
                              prefixIcon: const Icon(
                                Icons.phone_outlined,
                                color: AppColors.telegramBlue,
                                size: 20,
                              ),
                            ),
                            const Spacer(),
                            // Next button
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: AppButton(
                                title: 'Next',
                                onPressed: isLoading
                                    ? null
                                    : () => context.read<AuthCubit>().sendOtp(
                                        _fullPhone,
                                      ),
                                width: double.infinity,
                                height: 50,
                                titleColor: isLoading ? AppColors.transparent : null,
                                backgroundColor: isLoading
                                    ? AppColors.telegramBlue.withValues(alpha: 0.5)
                                    : null,
                              ),
                            ),
                            if (isLoading)
                              const Padding(
                                padding: EdgeInsets.only(top: 12),
                                child: AppLoader(size: 20, strokeWidth: 2.5),
                              ),
                            const SizedBox(height: 8),
                            AppButton(
                              title: '[Dev] Skip SMS → Login anonymously',
                              variant: AppButtonVariant.text,
                              titleColor: AppColors.secondaryText,
                              onPressed: isLoading
                                  ? null
                                  : () => context.read<AuthCubit>().devLogin(),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CountryCodePicker extends StatelessWidget {
  final String code;
  final ValueChanged<String> onChanged;

  const _CountryCodePicker({required this.code, required this.onChanged});

  static const _codes = [
    ('+84', '🇻🇳 Vietnam'),
    ('+1', '🇺🇸 United States'),
    ('+44', '🇬🇧 United Kingdom'),
    ('+81', '🇯🇵 Japan'),
    ('+82', '🇰🇷 South Korea'),
    ('+65', '🇸🇬 Singapore'),
    ('+66', '🇹🇭 Thailand'),
    ('+60', '🇲🇾 Malaysia'),
    ('+62', '🇮🇩 Indonesia'),
    ('+63', '🇵🇭 Philippines'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DropdownButtonFormField<String>(
      initialValue: code,
      decoration: const InputDecoration(
        hintText: 'Country Code',
        hintStyle: TextStyle(color: AppColors.secondaryText),
        prefixIcon: Icon(
          Icons.flag_outlined,
          color: AppColors.telegramBlue,
          size: 20,
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: EdgeInsets.symmetric(vertical: 14),
      ),
      items: _codes
          .map(
            (c) => DropdownMenuItem(
              value: c.$1,
              child: Text(
                '${c.$2} (${c.$1})',
                style: TextStyle(
                  fontSize: 15,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          )
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: AppColors.secondaryText,
      ),
      dropdownColor: AppColors.lightBackground,
    );
  }
}
