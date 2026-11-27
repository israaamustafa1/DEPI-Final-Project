import 'package:depi_final_project/core/constant/app_fonts.dart';
import 'package:depi_final_project/utils/app_colors.dart';
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get darkTheme => ThemeData(
    scaffoldBackgroundColor: AppColors.surfaceColor,

    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.surfaceColor,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        fontFamily: AppFonts.fontFamily,
        color: Colors.white,
      ),
    ),

    fontFamily: AppFonts.fontFamily,

    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primaryColor,
      brightness: Brightness.dark,
      primary: AppColors.primaryColor,
      secondary: AppColors.secondaryColor,
      tertiary: AppColors.tertiaryColor,
      surface: AppColors.surfaceColor,
      onSurface: Colors.white,
      error: AppColors.errorColor,
    ),

    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.surfaceContainerColor,
      selectedItemColor: AppColors.primaryColor,
      unselectedItemColor: AppColors.outlineColor,
      showUnselectedLabels: false,
      showSelectedLabels: false,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceContainerColor,

      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(16),
      ),

      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: AppColors.primaryColor,
        ),
        borderRadius: BorderRadius.circular(16),
      ),

      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: AppColors.errorColor,
        ),
        borderRadius: BorderRadius.circular(16),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: AppColors.errorColor,
        ),
        borderRadius: BorderRadius.circular(16),
      ),

      errorStyle: TextStyle(
        color: AppColors.errorColor,
        fontSize: 12,
      ),
    ),
  );
}