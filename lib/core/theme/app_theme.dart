import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/app_config.dart';

class AppTheme {
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: const Color(0xFF4285F4), // Pokémon GO blue
      onPrimary: Colors.white,
      secondary: const Color(0xFFFFD600), // yellow accent
      onSecondary: Colors.black,
      error: const Color(0xFFFF5252), // bright red/pink
      onError: Colors.white,
      background: const Color(0xFFE3F2FD), // soft blue
      onBackground: Color(0xFF222222),
      surface: Colors.white,
      onSurface: Color(0xFF222222),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFE3F2FD),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.montserrat(
          fontSize: 32, fontWeight: FontWeight.bold, color: colorScheme.onBackground),
        displayMedium: GoogleFonts.montserrat(
          fontSize: 24, fontWeight: FontWeight.bold, color: colorScheme.onBackground),
        displaySmall: GoogleFonts.montserrat(
          fontSize: 20, fontWeight: FontWeight.w600, color: colorScheme.onBackground),
        headlineMedium: GoogleFonts.montserrat(
          fontSize: 18, fontWeight: FontWeight.w600, color: colorScheme.onBackground),
        headlineSmall: GoogleFonts.montserrat(
          fontSize: 16, fontWeight: FontWeight.w600, color: colorScheme.onBackground),
        titleLarge: GoogleFonts.nunito(
          fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.onBackground),
        bodyLarge: GoogleFonts.nunito(
          fontSize: 16, fontWeight: FontWeight.normal, color: colorScheme.onBackground),
        bodyMedium: GoogleFonts.nunito(
          fontSize: 14, fontWeight: FontWeight.normal, color: colorScheme.onBackground),
        labelLarge: GoogleFonts.nunito(
          fontSize: 14, fontWeight: FontWeight.w600, color: colorScheme.secondary),
      ),
      iconTheme: const IconThemeData(
        color: Color(0xFF00C853),
        size: 28,
        fill: 1,
        weight: 700,
        opticalSize: 48,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.primary,
        titleTextStyle: GoogleFonts.montserrat(
          fontSize: 20, fontWeight: FontWeight.bold, color: colorScheme.primary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 2,
          backgroundColor: colorScheme.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: colorScheme.primary, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.all(18),
      ),
      cardTheme: CardThemeData(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        color: Colors.white,
        shadowColor: Colors.black12,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.secondary.withOpacity(0.1),
        labelStyle: GoogleFonts.nunito(
          fontSize: 14, fontWeight: FontWeight.w600, color: colorScheme.secondary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        selectedColor: colorScheme.secondary,
        secondaryLabelStyle: GoogleFonts.nunito(
          fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
        disabledColor: colorScheme.surface,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      dividerColor: const Color(0xFFE0E0E0),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        linearTrackColor: colorScheme.secondary.withOpacity(0.2),
        circularTrackColor: colorScheme.secondary.withOpacity(0.2),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme(
        brightness: Brightness.dark,
        primary: const Color(0xFF0ED2F7),
        onPrimary: Colors.black,
        secondary: const Color(0xFFFFD600),
        onSecondary: Colors.black,
        error: const Color(0xFFFF7043),
        onError: Colors.white,
        background: const Color(0xFF232526),
        onBackground: Colors.white,
        surface: const Color(0xFF232526),
        onSurface: Colors.white,
      ),
      textTheme: GoogleFonts.nunitoTextTheme(ThemeData.dark().textTheme),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Color(0xFF0ED2F7),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 2,
          backgroundColor: const Color(0xFF0ED2F7),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF232526),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.all(18),
      ),
      cardTheme: CardThemeData(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        color: const Color(0xFF232526),
        shadowColor: Colors.black26,
      ),
    );
  }
} 