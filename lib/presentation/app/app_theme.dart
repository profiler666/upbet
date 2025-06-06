import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF4F8CFF); // Blue
  static const Color secondary = Color(0xFFFFC542); // Amber
  static const Color background = Color(0xFFF7F8FA); // Light gray
  static const Color card = Color(0xFFFFFFFF); // White
  static const Color input = Color(0xFFF1F3F6); // Slightly darker gray
  static const Color onBackground = Color(0xFF222B45); // Dark text
  static const Color error = Color(0xFFFF5A5F); // Red
  static const Color onBackgroundMuted = Color(0x99222B45); // Dark text with 60% opacity
}

class AppTheme {
  static MaterialStateProperty<IconThemeData> _getIconTheme() {
    return MaterialStateProperty.resolveWith((states) {
      if (states.contains(MaterialState.selected)) {
        return const IconThemeData(color: AppColors.primary);
      }
      return const IconThemeData(color: AppColors.onBackgroundMuted);
    });
  }

  static final ThemeData theme = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.card,
      error: AppColors.error,
      onSurface: AppColors.onBackground,
    ),
    scaffoldBackgroundColor: AppColors.background,
    cardTheme: const CardThemeData(
      color: AppColors.card,
      elevation: 0,
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.input,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.card,
      elevation: 0,
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      indicatorColor: AppColors.primary.withOpacity(0.12),
      iconTheme: _getIconTheme(),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.card,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: AppColors.onBackground),
      titleTextStyle: TextStyle(
        color: AppColors.onBackground,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
} 