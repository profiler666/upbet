import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Comprehensive design system for BetPot
/// All visual components should reference these values for consistency
class BetPotDesignSystem {
  // ===== COLORS =====
  // Modern, vibrant colors inspired by the new challenge categories
  
  // Primary Brand Colors
  static const Color primary = Color(0xFF2DB3FE); // New brand blue
  static const Color accent = Color(0xFFFEDB72); // Money yellow (accent)
  static const Color secondary = Color(0xFF36CF6B); // Body green (secondary accent)
  
  // Surface Colors
  static const Color background = Color(0xFFF0F9FF); // Very light blue background
  static const Color surface = Color(0xFFFFFFFF); // White
  static const Color surfaceVariant = Color(0xFFF2F4F8); // Light gray variant
  
  // Semantic Colors
  static const Color error = Color(0xFFE7715F); // New red for errors/warnings
  static const Color warning = Color(0xFFE7715F); // Same as error for consistency
  static const Color success = Color(0xFF36CF6B); // New green for success
  
  // Text Colors
  static const Color onBackground = Color(0xFF1A1A1A); // Very dark for headers
  static const Color onSurface = Color(0xFF23272F); // Dark gray for text (not black)
  static const Color onSurfaceVariant = Color(0xFF6B7280); // Muted gray text
  static const Color shadow = Color(0x1A000000); // Soft shadow

  // ===== CHALLENGE CATEGORY COLORS =====
  // Individual color constants for easy access
  // These are distinct from semantic colors to avoid confusion
  static const Color routineBlue = Color(0xFF2DB3FE); // Brand blue for routine
  static const Color bodyGreen = Color(0xFF36CF6B); // New green for body
  static const Color mindLavender = Color(0xFFAAA4E0); // New lavender for mind
  static const Color moneyYellow = Color(0xFFFEDB72); // New yellow for money
  static const Color workBrown = Color(0xFFC09672); // New brown for work
  static const Color socialPink = Color(0xFFFFB8B4); // New pink for social

  // Dark variations for backgrounds with white text
  static const Color routineBlueDark = Color(0xFF1A8FD8);
  static const Color bodyGreenDark = Color(0xFF2BA855);
  static const Color mindLavenderDark = Color(0xFF8B85C7);
  static const Color moneyYellowDark = Color(0xFFE6C55F);
  static const Color workBrownDark = Color(0xFFA67E5F);
  static const Color socialPinkDark = Color(0xFFE69A96);

  // Light variations for subtle backgrounds
  static const Color routineBlueLight = Color(0xFFE6F4FD);
  static const Color bodyGreenLight = Color(0xFFE8F8ED);
  static const Color mindLavenderLight = Color(0xFFF4F2FA);
  static const Color moneyYellowLight = Color(0xFFFEF9E6);
  static const Color workBrownLight = Color(0xFFF7F2ED);
  static const Color socialPinkLight = Color(0xFFFFF2F1);

  // Category Colors (updated with new colors)
  static const Map<String, Color> categoryColors = {
    'routine': routineBlue,
    'body': bodyGreen,
    'mind': mindLavender,
    'money': moneyYellow,
    'work': workBrown,
    'social': socialPink,
  };

  // Dark variations for backgrounds with white text
  static const Map<String, Color> categoryDarkColors = {
    'routine': routineBlueDark,
    'body': bodyGreenDark,
    'mind': mindLavenderDark,
    'money': moneyYellowDark,
    'work': workBrownDark,
    'social': socialPinkDark,
  };

  static const Map<String, Color> categoryLightColors = {
    'routine': routineBlueLight,
    'body': bodyGreenLight,
    'mind': mindLavenderLight,
    'money': moneyYellowLight,
    'work': workBrownLight,
    'social': socialPinkLight,
  };

  // ===== TYPOGRAPHY =====
  static const String fontFamily = 'Roboto Condensed';
  
  static TextStyle get headlineLarge => GoogleFonts.robotoCondensed(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
    height: 1.2,
    color: onSurface,
  );

  static TextStyle get headlineMedium => GoogleFonts.robotoCondensed(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.25,
    height: 1.2,
    color: onSurface,
  );

  static TextStyle get headlineSmall => GoogleFonts.robotoCondensed(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    letterSpacing: 0,
    height: 1.2,
    color: onSurface,
  );

  static TextStyle get titleLarge => GoogleFonts.robotoCondensed(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.3,
    color: onSurface,
  );

  static TextStyle get titleMedium => GoogleFonts.robotoCondensed(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.15,
    height: 1.3,
    color: onSurface,
  );

  static TextStyle get titleSmall => GoogleFonts.robotoCondensed(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.4,
    color: onSurface,
  );

  static TextStyle get bodyLarge => GoogleFonts.robotoCondensed(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.5,
    height: 1.5,
    color: onSurface,
  );

  static TextStyle get bodyMedium => GoogleFonts.robotoCondensed(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.25,
    height: 1.4,
    color: onSurface,
  );

  static TextStyle get bodySmall => GoogleFonts.robotoCondensed(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.4,
    height: 1.3,
    color: onSurfaceVariant,
  );

  static TextStyle get labelLarge => GoogleFonts.robotoCondensed(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.2,
    color: onSurface,
  );

  static TextStyle get labelMedium => GoogleFonts.robotoCondensed(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.2,
    color: onSurface,
  );

  static TextStyle get labelSmall => GoogleFonts.robotoCondensed(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.2,
    color: onSurfaceVariant,
  );

  // ===== SPACING =====
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing20 = 20.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
  static const double spacing48 = 48.0;

  // ===== BORDER RADIUS =====
  static const double radius4 = 4.0;
  static const double radius8 = 8.0;
  static const double radius12 = 12.0;
  static const double radius16 = 16.0;
  static const double radius20 = 20.0;
  static const double radius24 = 24.0;

  // ===== ELEVATION =====
  static const double elevation1 = 1.0;
  static const double elevation2 = 2.0;
  static const double elevation4 = 4.0;
  static const double elevation8 = 8.0;

  // ===== SHADOWS =====
  static const List<BoxShadow> shadowSmall = [
    BoxShadow(
      color: shadow,
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> shadowMedium = [
    BoxShadow(
      color: shadow,
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> shadowLarge = [
    BoxShadow(
      color: shadow,
      blurRadius: 16,
      offset: Offset(0, 8),
    ),
  ];
}

/// Legacy AppColors class for backward compatibility
class AppColors {
  static const Color primary = BetPotDesignSystem.primary;
  static const Color secondary = BetPotDesignSystem.secondary;
  static const Color background = BetPotDesignSystem.background;
  static const Color card = BetPotDesignSystem.surface;
  static const Color input = BetPotDesignSystem.surfaceVariant;
  static const Color onBackground = BetPotDesignSystem.onBackground;
  static const Color error = BetPotDesignSystem.error;
  static const Color onBackgroundMuted = BetPotDesignSystem.onSurfaceVariant;
}

class AppTheme {
  static WidgetStateProperty<IconThemeData> _getIconTheme() {
    return WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return const IconThemeData(color: BetPotDesignSystem.primary);
      }
      return const IconThemeData(color: BetPotDesignSystem.onSurfaceVariant);
    });
  }

  static final ThemeData theme = ThemeData(
    useMaterial3: true,
    fontFamily: BetPotDesignSystem.fontFamily,
    
    // Color Scheme
    colorScheme: const ColorScheme.light(
      primary: BetPotDesignSystem.primary,
      secondary: BetPotDesignSystem.accent,
      surface: BetPotDesignSystem.surface,
      surfaceVariant: BetPotDesignSystem.surfaceVariant,
      error: BetPotDesignSystem.error,
      onSurface: BetPotDesignSystem.onSurface,
      onSurfaceVariant: BetPotDesignSystem.onSurfaceVariant,
    ),
    
    // Background
    scaffoldBackgroundColor: BetPotDesignSystem.background,
    
    // Typography
    textTheme: TextTheme(
      headlineLarge: BetPotDesignSystem.headlineLarge,
      headlineMedium: BetPotDesignSystem.headlineMedium,
      headlineSmall: BetPotDesignSystem.headlineSmall,
      titleLarge: BetPotDesignSystem.titleLarge,
      titleMedium: BetPotDesignSystem.titleMedium,
      titleSmall: BetPotDesignSystem.titleSmall,
      bodyLarge: BetPotDesignSystem.bodyLarge,
      bodyMedium: BetPotDesignSystem.bodyMedium,
      bodySmall: BetPotDesignSystem.bodySmall,
      labelLarge: BetPotDesignSystem.labelLarge,
      labelMedium: BetPotDesignSystem.labelMedium,
      labelSmall: BetPotDesignSystem.labelSmall,
    ),
    
    // Cards
    cardTheme: CardThemeData(
      color: BetPotDesignSystem.surface,
      elevation: BetPotDesignSystem.elevation2,
      margin: const EdgeInsets.symmetric(
        horizontal: BetPotDesignSystem.spacing16,
        vertical: BetPotDesignSystem.spacing8,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BetPotDesignSystem.radius16),
      ),
    ),
    
    // Input Fields
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: BetPotDesignSystem.surfaceVariant,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BetPotDesignSystem.radius12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: BetPotDesignSystem.spacing16,
        vertical: BetPotDesignSystem.spacing16,
      ),
    ),
    
    // Navigation Bar
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: BetPotDesignSystem.surface,
      elevation: BetPotDesignSystem.elevation1,
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      indicatorColor: BetPotDesignSystem.primary.withOpacity(0.12),
      iconTheme: _getIconTheme(),
    ),
    
    // App Bar
    appBarTheme: AppBarTheme(
      backgroundColor: BetPotDesignSystem.surface,
      elevation: BetPotDesignSystem.elevation1,
      centerTitle: true,
      iconTheme: const IconThemeData(color: BetPotDesignSystem.onSurface),
      titleTextStyle: BetPotDesignSystem.titleLarge,
    ),
    
    // Buttons
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: BetPotDesignSystem.primary,
        foregroundColor: BetPotDesignSystem.surface,
        elevation: BetPotDesignSystem.elevation2,
        padding: const EdgeInsets.symmetric(
          horizontal: BetPotDesignSystem.spacing24,
          vertical: BetPotDesignSystem.spacing12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BetPotDesignSystem.radius12),
        ),
      ),
    ),
    
    // Filled Buttons
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: BetPotDesignSystem.primary,
        foregroundColor: BetPotDesignSystem.surface,
        padding: const EdgeInsets.symmetric(
          horizontal: BetPotDesignSystem.spacing24,
          vertical: BetPotDesignSystem.spacing12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BetPotDesignSystem.radius12),
        ),
      ),
    ),
    
    // Outlined Buttons
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: BetPotDesignSystem.primary,
        side: const BorderSide(color: BetPotDesignSystem.primary),
        padding: const EdgeInsets.symmetric(
          horizontal: BetPotDesignSystem.spacing24,
          vertical: BetPotDesignSystem.spacing12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BetPotDesignSystem.radius12),
        ),
      ),
    ),
  );
} 