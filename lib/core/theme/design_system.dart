// lib/core/theme/design_system.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ⚠️ CRITICAL: UPBET DESIGN SYSTEM ⚠️
/// 
/// This is the ONLY source of truth for all UI styling in the Upbet app.
/// Based on the vibrant, modern Upbet brand with blue-to-yellow gradients.
/// Designed to create UI as beautiful as the reference image.
/// 
/// 🚨 CRITICAL BRAND REQUIREMENTS:
/// 1. NUNITO SANS FONT IS NON-NEGOTIABLE - Never change without brand approval
/// 2. Blue-to-yellow gradient theme must be maintained
/// 3. Pill-shaped buttons are required for modern aesthetic
/// 
/// 🚨 MANDATORY RULES:
/// 1. NEVER use hardcoded colors, fonts, or spacing in UI code
/// 2. ALWAYS import and use tokens from this file
/// 3. NEVER create custom styles outside of this file
/// 4. ALL UI components MUST use these design tokens
/// 5. Violating these rules will break app consistency
/// 
/// 🔧 USAGE:
/// - Colors: UpColors.primary, UpColors.surface, etc.
/// - Typography: UpTypography.headline1, UpTypography.body, etc.
/// - Spacing: UpSpacing.sm, UpSpacing.md, UpSpacing.lg, etc.
/// - Radii: UpRadius.small, UpRadius.medium, UpRadius.large
/// - Components: UpbetComponentStyles.primaryButton, etc.
/// 
/// 📱 SCALE: This system supports millions of users with consistent UI

/// Upbet's official color palette - NEVER use hardcoded colors elsewhere
abstract class UpColors {
  // Brand & Accent Colors (Based on reference image - more vibrant)
  static const Color primary = Color(0xFF1E40AF); // Deeper, richer blue for actions and buttons
  static const Color primaryLight = Color(0xFF3B82F6); // Lighter blue for backgrounds
  static const Color primaryDark = Color(0xFF1E3A8A); // Darker blue for hover states
  static const Color primaryVariant = Color(0xFF2563EB); // Variant for gradients
  
  // Vibrant Accent Colors (From reference image - enhanced)
  static const Color accentYellow = Color(0xFFF59E0B); // Warmer, more vibrant yellow
  static const Color accentYellowLight = Color(0xFFFCD34D); // Lighter yellow
  static const Color accentOrange = Color(0xFFEA580C); // Richer orange for streaks
  static const Color accentOrangeLight = Color(0xFFFED7AA); // Lighter orange
  static const Color accentBlue = Color(0xFF93C5FD); // Enhanced light blue accent
  static const Color accentBlueLight = Color(0xFFDBEAFE); // Lighter blue
  
  // Semantic Colors
  static const Color success = Color(0xFF10B981); // Enhanced green for success states
  static const Color successLight = Color(0xFFD1FAE5); // Light success
  static const Color warning = Color(0xFFF59E0B); // Enhanced yellow for warnings
  static const Color warningLight = Color(0xFFFEF3C7); // Light warning
  static const Color error = Color(0xFFEF4444); // Enhanced red for errors
  static const Color errorLight = Color(0xFFFEE2E2); // Light error
  static const Color info = Color(0xFF3B82F6); // Blue for info

  // Neutral & Surface Colors
  static const Color background = Color(0xFF1E40AF); // Main background color (from reference)
  static const Color surface = Color(0xFFFFFFFF); // White for cards and elevated elements
  static const Color surfaceVariant = Color(0xFFF8FAFC); // Light surface variant
  static const Color surfaceDark = Color(0xFFF1F5F9); // Darker surface variant
  static const Color surfaceElevated = Color(0xFFFFFFFF); // Elevated surface with shadow

  // Text & Icon Colors
  static const Color onPrimary = Color(0xFFFFFFFF); // White text on primary color
  static const Color onSurface = Color(0xFF111827); // Darker text for better contrast
  static const Color onSurfaceSecondary = Color(0xFF6B7280); // Subdued text on surface
  static const Color onSurfaceDisabled = Color(0xFF9CA3AF); // Disabled text on surface
  static const Color onBackground = Color(0xFFFFFFFF); // White text on background

  // Gradient Colors (Based on reference image - more vibrant and beautiful)
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E40AF), Color(0xFFF59E0B)],
    stops: [0.0, 1.0],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [surface, surfaceVariant],
    stops: [0.0, 1.0],
  );

  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFF3B82F6)],
    stops: [0.0, 1.0],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentYellow, accentOrange],
    stops: [0.0, 1.0],
  );

  // Enhanced gradients for beautiful UI (from reference image)
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E40AF), Color(0xFF3B82F6), Color(0xFFF59E0B)],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient buttonHoverGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E3A8A), Color(0xFF1E40AF)],
    stops: [0.0, 1.0],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF10B981), Color(0xFF34D399)],
    stops: [0.0, 1.0],
  );

  static const LinearGradient warningGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF59E0B), Color(0xFFFCD34D)],
    stops: [0.0, 1.0],
  );

  // Status Colors (From reference image - enhanced)
  static const Color streakActive = Color(0xFFEA580C); // Richer orange for active streaks
  static const Color streakCompleted = Color(0xFF10B981); // Enhanced green for completed streaks
  static const Color karmaPositive = Color(0xFF10B981); // Enhanced green for positive karma
  static const Color karmaNegative = Color(0xFFEF4444); // Enhanced red for negative karma
  
  // Social & Interactive Colors
  static const Color like = Color(0xFFEC4899); // Enhanced pink for likes
  static const Color share = Color(0xFF8B5CF6); // Enhanced purple for shares
  static const Color bookmark = Color(0xFFF59E0B); // Enhanced orange for bookmarks
  
  // Glassmorphism & Modern Effects
  static const Color glassSurface = Color(0x80FFFFFF); // Semi-transparent white
  static const Color glassBorder = Color(0x1AFFFFFF); // Subtle white border
}

/// Upbet's official typography - NEVER use hardcoded text styles elsewhere
/// 
/// 🚨 CRITICAL: NUNITO SANS IS NON-NEGOTIABLE 🚨
/// 
/// Nunito Sans is the official Upbet brand font and MUST be used for all typography.
/// This font choice is critical for brand identity and user recognition.
/// NEVER change this font family without explicit brand team approval.
/// 
abstract class UpTypography {
  // Use Nunito Sans - CRITICAL for Upbet brand identity
  static const String fontFamily = 'Nunito Sans'; // Non-negotiable brand font

  // Headlines
  static TextStyle get headline1 => GoogleFonts.nunitoSans(
    fontSize: 36.0, // Larger for more impact
    fontWeight: FontWeight.w900, // Extra bold for titles
    color: UpColors.onPrimary, // White for the main logo
    letterSpacing: -1.0, // Tighter letter spacing for modern look
    height: 1.1, // Tighter line height
    shadows: [
      Shadow(
        color: Color(0x60000000), // Stronger shadow
        offset: Offset(0, 3),
        blurRadius: 8,
      ),
    ],
  );

  static TextStyle get headline2 => GoogleFonts.nunitoSans(
    fontSize: 28.0, // Larger for better hierarchy
    fontWeight: FontWeight.w800, // Bolder for impact
    color: UpColors.onSurface,
    letterSpacing: -0.5, // Tighter letter spacing
    height: 1.2, // Better line height
  );

  static TextStyle get headline3 => GoogleFonts.nunitoSans(
    fontSize: 22.0, // Larger for better readability
    fontWeight: FontWeight.w700,
    color: UpColors.onSurface,
    letterSpacing: -0.3, // Tighter letter spacing
    height: 1.3, // Better line height
  );

  static TextStyle get headline4 => GoogleFonts.nunitoSans(
    fontSize: 20.0, // Consistent sizing
    fontWeight: FontWeight.w600,
    color: UpColors.onSurface,
    letterSpacing: -0.2, // Tighter letter spacing
    height: 1.3, // Better line height
  );

  // Body Text
  static TextStyle get bodyLarge => GoogleFonts.nunitoSans(
    fontSize: 18.0,
    fontWeight: FontWeight.w500, // Medium weight for better readability
    color: UpColors.onSurface,
    height: 1.5,
    letterSpacing: 0.0, // No letter spacing for body text
  );

  static TextStyle get body => GoogleFonts.nunitoSans(
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    color: UpColors.onSurface,
    height: 1.5,
    letterSpacing: 0.0, // No letter spacing for body text
  );

  static TextStyle get bodySmall => GoogleFonts.nunitoSans(
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    color: UpColors.onSurfaceSecondary,
    height: 1.4,
    letterSpacing: 0.0, // No letter spacing for body text
  );

  // Button Text
  static TextStyle get button => GoogleFonts.nunitoSans(
    fontSize: 16.0,
    fontWeight: FontWeight.w600, // Medium weight for buttons
    color: UpColors.onPrimary,
    letterSpacing: 0.2, // Slight letter spacing for buttons
    height: 1.2,
  );

  static TextStyle get buttonSmall => GoogleFonts.nunitoSans(
    fontSize: 14.0,
    fontWeight: FontWeight.w600, // Medium weight for buttons
    color: UpColors.onPrimary,
    letterSpacing: 0.1, // Slight letter spacing for buttons
    height: 1.2,
  );

  static TextStyle get buttonLarge => GoogleFonts.nunitoSans(
    fontSize: 18.0,
    fontWeight: FontWeight.w600, // Medium weight for buttons
    color: UpColors.onPrimary,
    letterSpacing: 0.3, // Slight letter spacing for buttons
    height: 1.2,
  );

  // Caption Text
  static TextStyle get caption => GoogleFonts.nunitoSans(
    fontSize: 12.0,
    fontWeight: FontWeight.w500, // Medium weight for better readability
    color: UpColors.onSurfaceSecondary,
    height: 1.3,
    letterSpacing: 0.1, // Slight letter spacing for captions
  );

  // Label Text
  static TextStyle get label => GoogleFonts.nunitoSans(
    fontSize: 14.0,
    fontWeight: FontWeight.w600, // Medium weight for labels
    color: UpColors.onSurface,
    letterSpacing: 0.1, // Slight letter spacing for labels
    height: 1.3,
  );

  // Overline Text
  static TextStyle get overline => GoogleFonts.nunitoSans(
    fontSize: 10.0,
    fontWeight: FontWeight.w600, // Medium weight for overlines
    color: UpColors.onSurfaceSecondary,
    letterSpacing: 1.2, // Tighter letter spacing
    height: 1.2,
  );
}

/// Upbet's official corner radii - NEVER use hardcoded radii elsewhere
abstract class UpRadius {
  static const Radius none = Radius.circular(0.0);
  static const Radius small = Radius.circular(8.0);
  static const Radius medium = Radius.circular(16.0); // Increased for modern look
  static const Radius large = Radius.circular(24.0); // Increased for modern look
  static const Radius xl = Radius.circular(32.0); // Increased for modern look
  static const Radius xxl = Radius.circular(40.0); // Increased for modern look
  static const Radius full = Radius.circular(999.0); // For pills and avatars
}

/// Upbet's official spacing units - NEVER use hardcoded spacing elsewhere
abstract class UpSpacing {
  static const double unit = 8.0; // Base unit for 8-point grid system
  
  // Specific spacing values
  static const double xxs = unit * 0.5; // 4.0
  static const double xs = unit * 1; // 8.0
  static const double sm = unit * 2; // 16.0
  static const double md = unit * 3; // 24.0
  static const double lg = unit * 4; // 32.0
  static const double xl = unit * 5; // 40.0
  static const double xxl = unit * 6; // 48.0
  static const double xxxl = unit * 8; // 64.0
}

/// Upbet's official shadows - NEVER use hardcoded shadows elsewhere
abstract class UpShadows {
  static const List<BoxShadow> none = [];

  static const List<BoxShadow> small = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 4,
      offset: Offset(0, 2),
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> medium = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 12, // Increased for modern look
      offset: Offset(0, 6), // Increased offset
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> large = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 24, // Increased for modern look
      offset: Offset(0, 12), // Increased offset
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x08000000),
      blurRadius: 24, // Increased for modern look
      offset: Offset(0, 12), // Increased offset
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> button = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 12, // Increased for modern look
      offset: Offset(0, 6), // Increased offset
      spreadRadius: 0,
    ),
  ];

  // Enhanced shadows for modern UI
  static const List<BoxShadow> elevated = [
    BoxShadow(
      color: Color(0x0F000000),
      blurRadius: 16, // Increased for modern look
      offset: Offset(0, 8), // Increased offset
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> floating = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 20, // Increased for modern look
      offset: Offset(0, 10), // Increased offset
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 40, // Increased for modern look
      offset: Offset(0, 20), // Increased offset
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> glass = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 12, // Increased for modern look
      offset: Offset(0, 6), // Increased offset
      spreadRadius: 0,
    ),
  ];
}

/// Upbet's official component styles - NEVER create custom styles elsewhere
abstract class UpbetComponentStyles {
  
  // ===== BUTTON STYLES =====
  
  // Primary Button (Pill-shaped - from reference image)
  static ButtonStyle get primaryButton => ElevatedButton.styleFrom(
    backgroundColor: UpColors.primary,
    foregroundColor: UpColors.onPrimary,
    textStyle: UpTypography.button,
    padding: const EdgeInsets.symmetric(
      vertical: UpSpacing.sm,
      horizontal: UpSpacing.lg, // Increased horizontal padding for pill shape
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(UpRadius.full), // Pill shape
    ),
    elevation: 6.0, // Increased elevation
    shadowColor: UpColors.primary.withOpacity(0.4), // Enhanced shadow
    minimumSize: const Size(120, 48),
  );

  // Primary Button with Gradient (More beautiful)
  static ButtonStyle get primaryGradientButton => ElevatedButton.styleFrom(
    backgroundColor: UpColors.primary,
    foregroundColor: UpColors.onPrimary,
    textStyle: UpTypography.button,
    padding: const EdgeInsets.symmetric(
      vertical: UpSpacing.sm,
      horizontal: UpSpacing.lg, // Increased horizontal padding for pill shape
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(UpRadius.full), // Pill shape
    ),
    elevation: 8.0, // Increased elevation
    shadowColor: UpColors.primary.withOpacity(0.5), // Enhanced shadow
    minimumSize: const Size(120, 48),
  );

  // Beautiful Gradient Button (from reference image)
  static ButtonStyle get beautifulGradientButton => ElevatedButton.styleFrom(
    backgroundColor: UpColors.primary,
    foregroundColor: UpColors.onPrimary,
    textStyle: UpTypography.button,
    padding: const EdgeInsets.symmetric(
      vertical: UpSpacing.sm,
      horizontal: UpSpacing.lg,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(UpRadius.full), // Pill shape
    ),
    elevation: 10.0, // High elevation for impact
    shadowColor: UpColors.primary.withOpacity(0.6), // Strong shadow
    minimumSize: const Size(120, 48),
  );

  // Success Gradient Button
  static ButtonStyle get successGradientButton => ElevatedButton.styleFrom(
    backgroundColor: UpColors.success,
    foregroundColor: UpColors.onPrimary,
    textStyle: UpTypography.button,
    padding: const EdgeInsets.symmetric(
      vertical: UpSpacing.sm,
      horizontal: UpSpacing.lg,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(UpRadius.full), // Pill shape
    ),
    elevation: 8.0,
    shadowColor: UpColors.success.withOpacity(0.5),
    minimumSize: const Size(120, 48),
  );

  // Warning Gradient Button
  static ButtonStyle get warningGradientButton => ElevatedButton.styleFrom(
    backgroundColor: UpColors.warning,
    foregroundColor: UpColors.onPrimary,
    textStyle: UpTypography.button,
    padding: const EdgeInsets.symmetric(
      vertical: UpSpacing.sm,
      horizontal: UpSpacing.lg,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(UpRadius.full), // Pill shape
    ),
    elevation: 8.0,
    shadowColor: UpColors.warning.withOpacity(0.5),
    minimumSize: const Size(120, 48),
  );

  // Secondary Button (Outlined - Pill-shaped)
  static ButtonStyle get secondaryButton => ElevatedButton.styleFrom(
    backgroundColor: UpColors.surface,
    foregroundColor: UpColors.primary,
    textStyle: UpTypography.button.copyWith(color: UpColors.primary),
    padding: const EdgeInsets.symmetric(
      vertical: UpSpacing.sm,
      horizontal: UpSpacing.lg, // Increased horizontal padding for pill shape
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(UpRadius.full), // Pill shape
      side: BorderSide(color: UpColors.primary, width: 2),
    ),
    elevation: 0,
    minimumSize: const Size(120, 48),
  );

  // Tertiary Button (Discrete - Pill-shaped)
  static ButtonStyle get tertiaryButton => TextButton.styleFrom(
    foregroundColor: UpColors.primary,
    textStyle: UpTypography.button.copyWith(color: UpColors.primary),
    padding: const EdgeInsets.symmetric(
      vertical: UpSpacing.xs,
      horizontal: UpSpacing.md, // Increased horizontal padding for pill shape
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(UpRadius.full), // Pill shape
    ),
    minimumSize: const Size(100, 40),
  );

  // Circular Icon Button
  static ButtonStyle get circularIconButton => ElevatedButton.styleFrom(
    backgroundColor: UpColors.primary,
    foregroundColor: UpColors.onPrimary,
    shape: const CircleBorder(),
    padding: const EdgeInsets.all(UpSpacing.sm),
    minimumSize: const Size(48, 48),
    elevation: 6, // Increased elevation
    shadowColor: UpColors.primary.withOpacity(0.4), // Enhanced shadow
  );

  // Circular Icon Button (Secondary)
  static ButtonStyle get circularIconButtonSecondary => ElevatedButton.styleFrom(
    backgroundColor: UpColors.surface,
    foregroundColor: UpColors.primary,
    shape: const CircleBorder(
      side: BorderSide(color: UpColors.primary, width: 2),
    ),
    padding: const EdgeInsets.all(UpSpacing.sm),
    minimumSize: const Size(48, 48),
    elevation: 4, // Increased elevation
  );

  // Large Primary Button (for CTAs like "Bet Now" from reference - Pill-shaped)
  static ButtonStyle get largePrimaryButton => ElevatedButton.styleFrom(
    backgroundColor: UpColors.primary,
    foregroundColor: UpColors.onPrimary,
    textStyle: UpTypography.buttonLarge,
    padding: const EdgeInsets.symmetric(
      vertical: UpSpacing.md,
      horizontal: UpSpacing.xl, // Increased horizontal padding for pill shape
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(UpRadius.full), // Pill shape
    ),
    elevation: 12.0, // Increased elevation for impact
    shadowColor: UpColors.primary.withOpacity(0.5), // Enhanced shadow
    minimumSize: const Size(160, 56),
  );

  // Floating Action Button Style
  static ButtonStyle get floatingActionButton => ElevatedButton.styleFrom(
    backgroundColor: UpColors.primary,
    foregroundColor: UpColors.onPrimary,
    shape: const CircleBorder(),
    padding: const EdgeInsets.all(UpSpacing.md),
    minimumSize: const Size(56, 56),
    elevation: 12.0, // Increased elevation for impact
    shadowColor: UpColors.primary.withOpacity(0.5), // Enhanced shadow
  );

  // ===== INPUT STYLES =====
  
  // Standard Input Field
  static InputDecoration get inputDecoration => InputDecoration(
    filled: true,
    fillColor: UpColors.surface,
    contentPadding: const EdgeInsets.all(UpSpacing.sm),
    hintStyle: UpTypography.bodySmall.copyWith(color: UpColors.onSurfaceSecondary),
    border: const OutlineInputBorder(
      borderRadius: BorderRadius.all(UpRadius.medium), // Increased radius
      borderSide: BorderSide(color: UpColors.surfaceVariant, width: 1),
    ),
    focusedBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(UpRadius.medium), // Increased radius
      borderSide: BorderSide(color: UpColors.primary, width: 2),
    ),
    errorBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(UpRadius.medium), // Increased radius
      borderSide: BorderSide(color: UpColors.error, width: 2),
    ),
    enabledBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(UpRadius.medium), // Increased radius
      borderSide: BorderSide(color: UpColors.surfaceVariant, width: 1),
    ),
  );

  // Search Input Field
  static InputDecoration get searchInputDecoration => InputDecoration(
    filled: true,
    fillColor: UpColors.surfaceVariant,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: UpSpacing.md,
      vertical: UpSpacing.sm,
    ),
    hintStyle: UpTypography.bodySmall.copyWith(color: UpColors.onSurfaceSecondary),
    prefixIcon: Icon(Icons.search, color: UpColors.onSurfaceSecondary),
    border: const OutlineInputBorder(
      borderRadius: BorderRadius.all(UpRadius.full), // Full radius for search
      borderSide: BorderSide.none,
    ),
    focusedBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(UpRadius.full), // Full radius for search
      borderSide: BorderSide(color: UpColors.primary, width: 2),
    ),
  );

  // ===== CARD STYLES =====
  
  // Standard Card
  static BoxDecoration get cardDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.all(UpRadius.large), // Increased radius
    boxShadow: UpShadows.card,
  );

  // Elevated Card
  static BoxDecoration get elevatedCardDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.all(UpRadius.large), // Increased radius
    boxShadow: UpShadows.elevated,
  );

  // Gradient Card
  static BoxDecoration get gradientCardDecoration => BoxDecoration(
    gradient: UpColors.cardGradient,
    borderRadius: const BorderRadius.all(UpRadius.large), // Increased radius
    boxShadow: UpShadows.medium,
  );

  // Glass Card (Modern effect)
  static BoxDecoration get glassCardDecoration => BoxDecoration(
    color: UpColors.glassSurface,
    borderRadius: const BorderRadius.all(UpRadius.large), // Increased radius
    border: Border.all(color: UpColors.glassBorder, width: 1),
    boxShadow: UpShadows.glass,
  );

  // Floating Card
  static BoxDecoration get floatingCardDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.all(UpRadius.large), // Increased radius
    boxShadow: UpShadows.floating,
  );

  // Beautiful Gradient Card (from reference image)
  static BoxDecoration get beautifulGradientCardDecoration => BoxDecoration(
    gradient: UpColors.heroGradient,
    borderRadius: const BorderRadius.all(UpRadius.large),
    boxShadow: UpShadows.floating,
  );

  // Accent Gradient Card
  static BoxDecoration get accentGradientCardDecoration => BoxDecoration(
    gradient: UpColors.accentGradient,
    borderRadius: const BorderRadius.all(UpRadius.large),
    boxShadow: UpShadows.medium,
  );

  // Success Gradient Card
  static BoxDecoration get successGradientCardDecoration => BoxDecoration(
    gradient: UpColors.successGradient,
    borderRadius: const BorderRadius.all(UpRadius.large),
    boxShadow: UpShadows.medium,
  );

  // Warning Gradient Card
  static BoxDecoration get warningGradientCardDecoration => BoxDecoration(
    gradient: UpColors.warningGradient,
    borderRadius: const BorderRadius.all(UpRadius.large),
    boxShadow: UpShadows.medium,
  );

  // Enhanced Glass Card (Modern effect)
  static BoxDecoration get enhancedGlassCardDecoration => BoxDecoration(
    color: UpColors.glassSurface,
    borderRadius: const BorderRadius.all(UpRadius.large),
    border: Border.all(color: UpColors.glassBorder, width: 1.5),
    boxShadow: [
      ...UpShadows.glass,
      BoxShadow(
        color: UpColors.primary.withOpacity(0.1),
        blurRadius: 20,
        offset: const Offset(0, 10),
        spreadRadius: 0,
      ),
    ],
  );

  // ===== CHIP STYLES =====
  
  // Standard Chip
  static ChipThemeData get chipTheme => ChipThemeData(
    backgroundColor: UpColors.surfaceVariant,
    selectedColor: UpColors.primary,
    labelStyle: UpTypography.label,
    padding: const EdgeInsets.symmetric(horizontal: UpSpacing.sm),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(UpRadius.full), // Full radius for chips
    ),
  );

  // Category Chip (for Fitness, Health, etc.)
  static ChipThemeData get categoryChipTheme => ChipThemeData(
    backgroundColor: UpColors.primary.withOpacity(0.1),
    selectedColor: UpColors.primary,
    labelStyle: UpTypography.label.copyWith(color: UpColors.primary),
    padding: const EdgeInsets.symmetric(horizontal: UpSpacing.md, vertical: UpSpacing.xs),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(UpRadius.full), // Full radius for chips
    ),
  );

  // ===== TOGGLE STYLES =====
  
  // Switch Theme
  static SwitchThemeData get switchTheme => SwitchThemeData(
    thumbColor: MaterialStateProperty.resolveWith((states) {
      if (states.contains(MaterialState.selected)) {
        return UpColors.primary;
      }
      return UpColors.onSurfaceSecondary;
    }),
    trackColor: MaterialStateProperty.resolveWith((states) {
      if (states.contains(MaterialState.selected)) {
        return UpColors.primary.withOpacity(0.5);
      }
      return UpColors.surfaceVariant;
    }),
  );

  // Checkbox Theme
  static CheckboxThemeData get checkboxTheme => CheckboxThemeData(
    fillColor: MaterialStateProperty.resolveWith((states) {
      if (states.contains(MaterialState.selected)) {
        return UpColors.primary;
      }
      return UpColors.surface;
    }),
    checkColor: MaterialStateProperty.resolveWith((states) {
      if (states.contains(MaterialState.selected)) {
        return UpColors.onPrimary;
      }
      return UpColors.onSurface;
    }),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(UpRadius.small),
    ),
  );

  // ===== TOGGLE BUTTON STYLES =====
  
  // Toggle Button (for Daily/Weekly, Public/Private)
  static ButtonStyle get toggleButton => ElevatedButton.styleFrom(
    backgroundColor: UpColors.surface,
    foregroundColor: UpColors.onSurfaceSecondary,
    textStyle: UpTypography.button.copyWith(color: UpColors.onSurfaceSecondary),
    padding: const EdgeInsets.symmetric(
      vertical: UpSpacing.sm,
      horizontal: UpSpacing.md,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(UpRadius.medium),
      side: BorderSide(color: UpColors.surfaceVariant, width: 1),
    ),
    elevation: 0,
    minimumSize: const Size(80, 40),
  );

  // Toggle Button (Selected State)
  static ButtonStyle get toggleButtonSelected => ElevatedButton.styleFrom(
    backgroundColor: UpColors.primary,
    foregroundColor: UpColors.onPrimary,
    textStyle: UpTypography.button,
    padding: const EdgeInsets.symmetric(
      vertical: UpSpacing.sm,
      horizontal: UpSpacing.md,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(UpRadius.medium),
    ),
    elevation: 2,
    minimumSize: const Size(80, 40),
  );

  // Toggle Button Group Container
  static BoxDecoration get toggleButtonGroupDecoration => BoxDecoration(
    color: UpColors.surfaceVariant,
    borderRadius: const BorderRadius.all(UpRadius.medium),
    border: Border.all(color: UpColors.surfaceVariant, width: 1),
  );

  // ===== PROGRESS INDICATOR STYLES =====
  
  // Linear Progress Bar
  static ProgressIndicatorThemeData get progressIndicatorTheme => ProgressIndicatorThemeData(
    linearTrackColor: UpColors.surfaceVariant,
    color: UpColors.primary,
  );

  // Streak Progress Bar (for bet completion)
  static BoxDecoration get streakProgressBarDecoration => BoxDecoration(
    color: UpColors.surfaceVariant,
    borderRadius: const BorderRadius.all(UpRadius.full),
    border: Border.all(color: UpColors.surfaceVariant, width: 1),
  );

  // Streak Progress Fill
  static BoxDecoration get streakProgressFillDecoration => BoxDecoration(
    gradient: UpColors.successGradient,
    borderRadius: const BorderRadius.all(UpRadius.full),
  );

  // ===== SLIDER STYLES =====
  
  // Check-in Slider Theme
  static SliderThemeData get sliderTheme => SliderThemeData(
    activeTrackColor: UpColors.primary,
    inactiveTrackColor: UpColors.surfaceVariant,
    thumbColor: UpColors.primary,
    overlayColor: UpColors.primary.withOpacity(0.2),
    valueIndicatorColor: UpColors.primary,
    valueIndicatorTextStyle: UpTypography.caption.copyWith(color: UpColors.onPrimary),
  );

  // ===== MODAL & DIALOG STYLES =====
  
  // Modal Container
  static BoxDecoration get modalContainerDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.only(
      topLeft: UpRadius.large,
      topRight: UpRadius.large,
    ),
    boxShadow: UpShadows.floating,
  );

  // Dialog Container
  static BoxDecoration get dialogContainerDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.all(UpRadius.large),
    boxShadow: UpShadows.floating,
  );

  // Confirmation Dialog
  static BoxDecoration get confirmationDialogDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.all(UpRadius.large),
    boxShadow: UpShadows.floating,
  );

  // ===== DRAWER STYLES =====
  
  // Settings Drawer
  static BoxDecoration get settingsDrawerDecoration => BoxDecoration(
    color: UpColors.surface,
    boxShadow: UpShadows.floating,
  );

  // Notifications Drawer
  static BoxDecoration get notificationsDrawerDecoration => BoxDecoration(
    color: UpColors.surface,
    boxShadow: UpShadows.floating,
  );

  // ===== BOTTOM SHEET STYLES =====
  
  // Bottom Sheet Container
  static BoxDecoration get bottomSheetDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.only(
      topLeft: UpRadius.large,
      topRight: UpRadius.large,
    ),
    boxShadow: UpShadows.floating,
  );

  // ===== ACCORDION STYLES =====
  
  // Accordion Header
  static BoxDecoration get accordionHeaderDecoration => BoxDecoration(
    color: UpColors.surfaceVariant,
    borderRadius: const BorderRadius.all(UpRadius.medium),
    border: Border.all(color: UpColors.surfaceVariant, width: 1),
  );

  // Accordion Content
  static BoxDecoration get accordionContentDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.only(
      bottomLeft: UpRadius.medium,
      bottomRight: UpRadius.medium,
    ),
    border: Border.all(color: UpColors.surfaceVariant, width: 1),
  );

  // ===== CALENDAR STYLES =====
  
  // Calendar Day (Normal)
  static BoxDecoration get calendarDayDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.all(UpRadius.small),
    border: Border.all(color: UpColors.surfaceVariant, width: 1),
  );

  // Calendar Day (Checked In)
  static BoxDecoration get calendarDayCheckedInDecoration => BoxDecoration(
    color: UpColors.success,
    borderRadius: const BorderRadius.all(UpRadius.small),
    border: Border.all(color: UpColors.success, width: 1),
  );

  // Calendar Day (Missed)
  static BoxDecoration get calendarDayMissedDecoration => BoxDecoration(
    color: UpColors.error,
    borderRadius: const BorderRadius.all(UpRadius.small),
    border: Border.all(color: UpColors.error, width: 1),
  );

  // ===== TAB STYLES =====
  
  // Tab Bar Theme
  static TabBarThemeData get tabBarTheme => TabBarThemeData(
    labelColor: UpColors.primary,
    unselectedLabelColor: UpColors.onSurfaceSecondary,
    indicatorColor: UpColors.primary,
    indicatorSize: TabBarIndicatorSize.tab,
    labelStyle: UpTypography.label,
    unselectedLabelStyle: UpTypography.label,
  );

  // ===== LIST STYLES =====
  
  // List Item
  static BoxDecoration get listItemDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.all(UpRadius.medium),
    border: Border.all(color: UpColors.surfaceVariant, width: 1),
  );

  // List Item (Selected)
  static BoxDecoration get listItemSelectedDecoration => BoxDecoration(
    color: UpColors.primary.withOpacity(0.1),
    borderRadius: const BorderRadius.all(UpRadius.medium),
    border: Border.all(color: UpColors.primary, width: 2),
  );

  // ===== AVATAR STYLES =====
  
  // User Avatar
  static BoxDecoration get userAvatarDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.all(UpRadius.full),
    border: Border.all(color: UpColors.primary, width: 2),
    boxShadow: UpShadows.small,
  );

  // Karma Badge
  static BoxDecoration get karmaBadgeDecoration => BoxDecoration(
    color: UpColors.accentYellow,
    borderRadius: const BorderRadius.all(UpRadius.full),
    border: Border.all(color: UpColors.surface, width: 2),
    boxShadow: UpShadows.small,
  );

  // ===== NOTIFICATION STYLES =====
  
  // Notification Item
  static BoxDecoration get notificationItemDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.all(UpRadius.medium),
    border: Border.all(color: UpColors.surfaceVariant, width: 1),
  );

  // Notification Item (Unread)
  static BoxDecoration get notificationItemUnreadDecoration => BoxDecoration(
    color: UpColors.primary.withOpacity(0.05),
    borderRadius: const BorderRadius.all(UpRadius.medium),
    border: Border.all(color: UpColors.primary.withOpacity(0.2), width: 1),
  );

  // ===== SEARCH & FILTER STYLES =====
  
  // Search Bar
  static BoxDecoration get searchBarDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.all(UpRadius.full),
    border: Border.all(color: UpColors.surfaceVariant, width: 1),
    boxShadow: UpShadows.small,
  );

  // Filter Chip (Active)
  static BoxDecoration get filterChipActiveDecoration => BoxDecoration(
    color: UpColors.primary,
    borderRadius: const BorderRadius.all(UpRadius.full),
    border: Border.all(color: UpColors.primary, width: 1),
  );

  // Filter Chip (Inactive)
  static BoxDecoration get filterChipInactiveDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.all(UpRadius.full),
    border: Border.all(color: UpColors.surfaceVariant, width: 1),
  );

  // ===== FORM STYLES =====
  
  // Form Section
  static BoxDecoration get formSectionDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.all(UpRadius.large),
    border: Border.all(color: UpColors.surfaceVariant, width: 1),
  );

  // Form Field (Focused)
  static BoxDecoration get formFieldFocusedDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.all(UpRadius.medium),
    border: Border.all(color: UpColors.primary, width: 2),
    boxShadow: UpShadows.small,
  );

  // Form Field (Error)
  static BoxDecoration get formFieldErrorDecoration => BoxDecoration(
    color: UpColors.errorLight,
    borderRadius: const BorderRadius.all(UpRadius.medium),
    border: Border.all(color: UpColors.error, width: 2),
  );

  // ===== STATUS INDICATOR STYLES =====
  
  // Status Badge (Active)
  static BoxDecoration get statusBadgeActiveDecoration => BoxDecoration(
    color: UpColors.success,
    borderRadius: const BorderRadius.all(UpRadius.full),
  );

  // Status Badge (Pending)
  static BoxDecoration get statusBadgePendingDecoration => BoxDecoration(
    color: UpColors.warning,
    borderRadius: const BorderRadius.all(UpRadius.full),
  );

  // Status Badge (Completed)
  static BoxDecoration get statusBadgeCompletedDecoration => BoxDecoration(
    color: UpColors.success,
    borderRadius: const BorderRadius.all(UpRadius.full),
  );

  // Status Badge (Failed)
  static BoxDecoration get statusBadgeFailedDecoration => BoxDecoration(
    color: UpColors.error,
    borderRadius: const BorderRadius.all(UpRadius.full),
  );

  // ===== LOADING & EMPTY STATE STYLES =====
  
  // Loading Container
  static BoxDecoration get loadingContainerDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.all(UpRadius.large),
    boxShadow: UpShadows.small,
  );

  // Empty State Container
  static BoxDecoration get emptyStateContainerDecoration => BoxDecoration(
    color: UpColors.surfaceVariant,
    borderRadius: const BorderRadius.all(UpRadius.large),
    border: Border.all(color: UpColors.surfaceVariant, width: 1),
  );

  // ===== TOAST & SNACKBAR STYLES =====
  
  // Success Toast
  static BoxDecoration get successToastDecoration => BoxDecoration(
    color: UpColors.success,
    borderRadius: const BorderRadius.all(UpRadius.medium),
    boxShadow: UpShadows.medium,
  );

  // Error Toast
  static BoxDecoration get errorToastDecoration => BoxDecoration(
    color: UpColors.error,
    borderRadius: const BorderRadius.all(UpRadius.medium),
    boxShadow: UpShadows.medium,
  );

  // Info Toast
  static BoxDecoration get infoToastDecoration => BoxDecoration(
    color: UpColors.info,
    borderRadius: const BorderRadius.all(UpRadius.medium),
    boxShadow: UpShadows.medium,
  );

  // ===== FLOATING ELEMENTS =====
  
  // Floating Label
  static BoxDecoration get floatingLabelDecoration => BoxDecoration(
    color: UpColors.surface,
    borderRadius: const BorderRadius.all(UpRadius.small),
    boxShadow: UpShadows.small,
  );

  // Tooltip Container
  static BoxDecoration get tooltipDecoration => BoxDecoration(
    color: UpColors.onSurface,
    borderRadius: const BorderRadius.all(UpRadius.small),
    boxShadow: UpShadows.medium,
  );

  // ===== THEME GETTERS =====
  
  // App Bar Theme
  static AppBarTheme get appBarTheme => AppBarTheme(
    backgroundColor: UpColors.primary,
    foregroundColor: UpColors.onPrimary,
    elevation: 0,
    centerTitle: true,
    titleTextStyle: UpTypography.headline3.copyWith(color: UpColors.onPrimary),
    iconTheme: const IconThemeData(color: UpColors.onPrimary),
    actionsIconTheme: const IconThemeData(color: UpColors.onPrimary),
  );

  // Bottom Navigation Bar Theme
  static BottomNavigationBarThemeData get bottomNavigationBarTheme => BottomNavigationBarThemeData(
    backgroundColor: UpColors.surface,
    selectedItemColor: UpColors.primary,
    unselectedItemColor: UpColors.onSurfaceSecondary,
    type: BottomNavigationBarType.fixed,
    elevation: 12, // Increased elevation
    selectedLabelStyle: UpTypography.caption.copyWith(fontWeight: FontWeight.w600),
    unselectedLabelStyle: UpTypography.caption,
  );

  // Floating Action Button Theme
  static FloatingActionButtonThemeData get floatingActionButtonTheme => FloatingActionButtonThemeData(
    backgroundColor: UpColors.primary,
    foregroundColor: UpColors.onPrimary,
    elevation: 12, // Increased elevation
    shape: const CircleBorder(),
  );
}

/// Upbet's official theme data - NEVER create custom themes elsewhere
abstract class UpbetTheme {
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    fontFamily: UpTypography.fontFamily,
    
    // Color Scheme
    colorScheme: const ColorScheme.light(
      primary: UpColors.primary,
      secondary: UpColors.accentYellow,
      surface: UpColors.surface,
      background: UpColors.background,
      error: UpColors.error,
      onPrimary: UpColors.onPrimary,
      onSurface: UpColors.onSurface,
      onBackground: UpColors.onBackground,
    ),
    
    // Text Theme
    textTheme: TextTheme(
      headlineLarge: UpTypography.headline1,
      headlineMedium: UpTypography.headline2,
      headlineSmall: UpTypography.headline3,
      titleLarge: UpTypography.headline4,
      titleMedium: UpTypography.headline4,
      titleSmall: UpTypography.headline4,
      bodyLarge: UpTypography.bodyLarge,
      bodyMedium: UpTypography.body,
      bodySmall: UpTypography.bodySmall,
      labelLarge: UpTypography.button,
      labelMedium: UpTypography.buttonSmall,
      labelSmall: UpTypography.caption,
    ),
    
    // Component Themes
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: UpbetComponentStyles.primaryButton,
    ),
    textButtonTheme: TextButtonThemeData(
      style: UpbetComponentStyles.tertiaryButton,
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: UpbetComponentStyles.secondaryButton,
    ),
    chipTheme: UpbetComponentStyles.chipTheme,
    appBarTheme: UpbetComponentStyles.appBarTheme,
    bottomNavigationBarTheme: UpbetComponentStyles.bottomNavigationBarTheme,
    floatingActionButtonTheme: UpbetComponentStyles.floatingActionButtonTheme,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: UpColors.surface,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(UpRadius.medium), // Increased radius
        borderSide: BorderSide(color: UpColors.surfaceVariant, width: 1),
      ),
    ),
    switchTheme: UpbetComponentStyles.switchTheme,
    checkboxTheme: UpbetComponentStyles.checkboxTheme,
    progressIndicatorTheme: UpbetComponentStyles.progressIndicatorTheme,
    sliderTheme: UpbetComponentStyles.sliderTheme,
    tabBarTheme: UpbetComponentStyles.tabBarTheme,
    
    // Card Theme
    cardTheme: CardThemeData(
      color: UpColors.surface,
      elevation: 4, // Increased elevation
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(UpRadius.large), // Increased radius
      ),
    ),
    
    // Icon Theme
    iconTheme: const IconThemeData(
      color: UpColors.onSurface,
      size: 24,
    ),
    
    // Divider Theme
    dividerTheme: const DividerThemeData(
      color: UpColors.surfaceVariant,
      thickness: 1,
      space: UpSpacing.md,
    ),
  );
}

/// 🚨 DESIGN SYSTEM ENFORCEMENT 🚨
/// 
/// To ensure this design system is always used:
/// 
/// 1. Import this file in EVERY UI file: import 'package:upbet/core/theme/design_system.dart';
/// 2. Use ONLY these tokens: UpColors, UpTypography, UpSpacing, UpRadius, UpShadows
/// 3. Use ONLY these component styles: UpbetComponentStyles
/// 4. Use ONLY this theme: UpbetTheme.lightTheme
/// 
/// Example usage:
/// ```dart
/// Container(
///   padding: const EdgeInsets.all(UpSpacing.md),
///   decoration: BoxDecoration(
///     color: UpColors.surface,
///     borderRadius: const BorderRadius.all(UpRadius.medium),
///     boxShadow: UpShadows.medium,
///     gradient: UpColors.cardGradient,
///   ),
///   child: Text(
///     'Hello World',
///     style: UpTypography.headline2,
///   ),
/// )
/// ```
/// 
/// ❌ NEVER DO THIS:
/// - Color(0xFF000000) → Use UpColors.onSurface
/// - TextStyle(fontSize: 16) → Use UpTypography.body
/// - EdgeInsets.all(16) → Use UpSpacing.sm
/// - BorderRadius.circular(8) → Use UpRadius.small