import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF244638);
  static const Color secondary = Color(0xFF477B61);
  static const Color background = Color(0xFFF7F7F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color accent = Color(0xFFD6A344);

  static const Color textPrimary = Color(0xFF26352D);
  static const Color textSecondary = Color(0xFF87918A);

  static const Color lightGreen = Color(0xFFE8EDE8);
  static const Color lightYellow = Color(0xFFF8EEDB);
  static const Color divider = Color(0xFFE9EDE8);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,

      colorScheme:
          ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            brightness: Brightness.light,
          ).copyWith(
            primary: AppColors.primary,
            secondary: AppColors.secondary,
            surface: AppColors.surface,
          ),

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: false,
      ),

      cardTheme: const CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),

      dividerColor: AppColors.divider,
    );
  }
}
