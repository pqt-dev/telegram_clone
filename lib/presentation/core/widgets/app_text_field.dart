import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:telegram_clone/presentation/extensions/build_context_x.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_theme_extension.dart';

/// `filled` matches Material's default pill input (used sparingly);
/// `underline` and `boxed` are the two Telegram field styles seen across the
/// app's forms (bottom-hairline field on auth screens, rounded container
/// field on profile-editing screens).
enum AppTextFieldVariant { filled, underline, boxed }

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.labelText,
    this.isPassword = false,
    this.prefixIcon,
    this.suffixIcon,
    this.textInputType,
    this.textInputAction,
    this.textAlign = TextAlign.start,
    this.textStyle,
    this.inputFormatters,
    this.onChanged,
    this.validator,
    this.onSubmitted,
    this.variant = AppTextFieldVariant.filled,
    this.autofocus = false,
    this.maxLines = 1,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.prefixText,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? labelText;
  final String? prefixText;
  final bool isPassword;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? textInputType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextAlign textAlign;
  final TextStyle? textStyle;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final AppTextFieldVariant variant;
  final bool autofocus;
  final int? maxLines;
  final int? maxLength;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      controller: controller,
      focusNode: focusNode,
      obscureText: isPassword,
      obscuringCharacter: '●',
      style: textStyle,
      textInputAction: textInputAction,
      keyboardType: textInputType,
      textAlign: textAlign,
      inputFormatters: inputFormatters,
      autofocus: autofocus,
      maxLines: maxLines,
      maxLength: maxLength,
      textCapitalization: textCapitalization,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      decoration: _decoration(context),
      validator: validator,
    );

    if (variant != AppTextFieldVariant.boxed) return field;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.glassTintDark : AppColors.glassTintLight,
        borderRadius: BorderRadius.circular(12),
        border: const Border.fromBorderSide(
          BorderSide(color: AppColors.glassHighlight, width: 0.8),
        ),
      ),
      child: field,
    );
  }

  InputDecoration _decoration(BuildContext context) {
    final prefix = prefixIcon != null
        ? Padding(padding: const EdgeInsets.only(right: 4), child: prefixIcon)
        : null;

    return switch (variant) {
      AppTextFieldVariant.filled => InputDecoration(
        hintText: hintText,
        prefixIcon: prefixIcon,
        prefixIconColor: context.color(Palette.primaryTextColor),
        suffixIcon: suffixIcon,
        suffixIconColor: context.color(Palette.primaryTextColor),
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(8.0),
        ),
        filled: true,
        fillColor: context.color(Palette.primaryTextFieldBackground),
        errorStyle: TextStyle(color: Colors.red.shade500),
      ),
      AppTextFieldVariant.underline => InputDecoration(
        hintText: hintText,
        prefixIcon: prefix,
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: suffixIcon,
        filled: false,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: UnderlineInputBorder(
          borderSide: BorderSide(color: Theme.of(context).dividerTheme.color!, width: 0.5),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Theme.of(context).dividerTheme.color!, width: 0.5),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1),
        ),
        errorStyle: TextStyle(color: Colors.red.shade500),
      ),
      AppTextFieldVariant.boxed => InputDecoration(
        hintText: hintText,
        prefixText: prefixText,
        labelText: labelText,
        labelStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
        floatingLabelBehavior: labelText != null ? FloatingLabelBehavior.always : null,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        errorStyle: TextStyle(color: Colors.red.shade500),
      ),
    };
  }
}
