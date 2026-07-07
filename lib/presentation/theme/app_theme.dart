import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:telegram_clone/presentation/theme/app_colors.dart';
import 'package:telegram_clone/presentation/theme/app_theme_extension.dart';

class AppTheme {
  static const _pageTransitionsTheme = PageTransitionsTheme(
    builders: {
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
    },
  );

  static const _dialogShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );

  static final lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: AppColors.telegramBlue,
      secondary: AppColors.telegramBlue,
      surface: AppColors.lightBackground,
      error: AppColors.error,
    ),
    scaffoldBackgroundColor: AppColors.lightBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.telegramBlue,
      foregroundColor: AppColors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      iconTheme: IconThemeData(color: AppColors.white),
      actionsIconTheme: IconThemeData(color: AppColors.white),
      titleTextStyle: TextStyle(
        color: AppColors.white,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.lightBackground,
      selectedItemColor: AppColors.telegramBlue,
      unselectedItemColor: AppColors.secondaryText,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      selectedLabelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
      unselectedLabelStyle: TextStyle(fontSize: 10),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.lightDivider,
      thickness: 0.5,
      space: 0,
    ),
    listTileTheme: const ListTileThemeData(
      minLeadingWidth: 0,
      contentPadding: EdgeInsets.symmetric(horizontal: 16),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.lightSecondaryBackground,
      hintStyle: const TextStyle(color: AppColors.secondaryText),
      labelStyle: const TextStyle(color: AppColors.secondaryText),
      floatingLabelStyle: const TextStyle(color: AppColors.telegramBlue),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.telegramBlue, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    pageTransitionsTheme: _pageTransitionsTheme,
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.lightBackground,
      shape: _dialogShape,
      elevation: 0,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.lightBackground,
      modalBackgroundColor: AppColors.lightBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      elevation: 0,
      modalElevation: 0,
    ),
    extensions: [_lightThemeExtension],
  );

  static final _lightThemeExtension = AppThemeExtension(
    colors: {
      Palette.primaryTextColor: AppColors.primaryText,
      Palette.primaryBackground: AppColors.lightBackground,
      Palette.secondaryBackground: AppColors.lightSecondaryBackground,
      Palette.errorColor: AppColors.error,
      Palette.primaryTextFieldBackground: AppColors.lightSecondaryBackground,
      Palette.primaryButtonBackground: AppColors.telegramBlue,
      Palette.primaryButtonText: AppColors.white,
    },
  );

  static final darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.telegramBlue,
      secondary: AppColors.telegramBlue,
      surface: AppColors.darkBackground,
      error: AppColors.error,
    ),
    scaffoldBackgroundColor: AppColors.darkBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.darkSecondaryBackground,
      foregroundColor: AppColors.primaryTextDark,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      iconTheme: IconThemeData(color: AppColors.primaryTextDark),
      actionsIconTheme: IconThemeData(color: AppColors.primaryTextDark),
      titleTextStyle: TextStyle(
        color: AppColors.primaryTextDark,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.darkSecondaryBackground,
      selectedItemColor: AppColors.telegramBlue,
      unselectedItemColor: AppColors.secondaryTextDark,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      selectedLabelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
      unselectedLabelStyle: TextStyle(fontSize: 10),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.darkDivider,
      thickness: 0.5,
      space: 0,
    ),
    listTileTheme: const ListTileThemeData(
      minLeadingWidth: 0,
      contentPadding: EdgeInsets.symmetric(horizontal: 16),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkSurface,
      hintStyle: const TextStyle(color: AppColors.secondaryTextDark),
      labelStyle: const TextStyle(color: AppColors.secondaryTextDark),
      floatingLabelStyle: const TextStyle(color: AppColors.telegramBlue),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.telegramBlue, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    pageTransitionsTheme: _pageTransitionsTheme,
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.darkSecondaryBackground,
      shape: _dialogShape,
      elevation: 0,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.darkSecondaryBackground,
      modalBackgroundColor: AppColors.darkSecondaryBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      elevation: 0,
      modalElevation: 0,
    ),
    extensions: [_darkThemeExtension],
  );

  static final _darkThemeExtension = AppThemeExtension(
    colors: {
      Palette.primaryTextColor: AppColors.primaryTextDark,
      Palette.primaryBackground: AppColors.darkBackground,
      Palette.secondaryBackground: AppColors.darkSecondaryBackground,
      Palette.errorColor: AppColors.error,
      Palette.primaryTextFieldBackground: AppColors.darkSurface,
      Palette.primaryButtonBackground: AppColors.telegramBlue,
      Palette.primaryButtonText: AppColors.white,
    },
  );
}
