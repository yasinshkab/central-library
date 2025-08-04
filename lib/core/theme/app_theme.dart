import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF2563FF);
  static const Color primaryLight = Color(0x1F2563FF); // 12% opacity
  static const Color background = Color(0xFFF5F7FA);
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF4F5B67);
  static const Color unselected = Color(0xFFB0B8C1);
  static const Color divider = Color(0xFFE5EAF2);
  static const Color cardBackground = Color(0xFFF5F7FA);
  static const Color success = Color(0xFF43A047);
  static const Color warning = Color(0xFFFFA000);
  static const Color lightGray = Color(0xFF888888);
  static const Color borderGray = Color(0xFFe0e0e0);
  static const Color darkBlue = Color(0xFF2C4366);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'Cairo',
      textTheme: const TextTheme(
        bodyLarge: TextStyle(fontSize: 16, color: AppColors.textPrimary),
        bodyMedium: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        titleLarge: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 28,
          color: AppColors.textPrimary,
        ),
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        shadowColor: Colors.black12,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.primary),
        titleTextStyle: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
          fontSize: 22,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.unselected,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      iconTheme: const IconThemeData(color: AppColors.primary),
      dividerColor: AppColors.divider,
    );
  }
}