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

  // Dark palette
  static const Color darkBackground = Color(0xFF121815);
  static const Color darkSurface = Color(0xFF1B2420);
  static const Color darkDivider = Color(0xFF2B3832);
  static const Color darkTextPrimary = Color(0xFFE8EFEA);
  static const Color darkTextSecondary = Color(0xFFA0AEA6);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Poppins',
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

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: AppColors.darkBackground,

      colorScheme:
          ColorScheme.fromSeed(
            seedColor: AppColors.secondary,
            brightness: Brightness.dark,
          ).copyWith(
            primary: AppColors.secondary,
            secondary: AppColors.accent,
            surface: AppColors.darkSurface,
          ),

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        foregroundColor: AppColors.darkTextPrimary,
        elevation: 0,
        centerTitle: false,
      ),

      cardTheme: const CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),

      dividerColor: AppColors.darkDivider,
    );
  }
}
