import 'package:upbet/core/config/app_config.dart';

/// Validation utilities for Upbet app
class ValidationUtils {
  /// Validate username
  static String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'Username is required';
    }
    
    if (value.length < AppConfig.minUsernameLength) {
      return 'Username must be at least ${AppConfig.minUsernameLength} characters';
    }
    
    if (value.length > AppConfig.maxUsernameLength) {
      return 'Username must be at most ${AppConfig.maxUsernameLength} characters';
    }
    
    return null;
  }

  /// Validate challenge title
  static String? validateChallengeTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'Challenge title is required';
    }
    
    if (value.length < AppConfig.minChallengeTitleLength) {
      return 'Challenge title must be at least ${AppConfig.minChallengeTitleLength} characters';
    }
    
    if (value.length > AppConfig.maxChallengeTitleLength) {
      return 'Challenge title must be at most ${AppConfig.maxChallengeTitleLength} characters';
    }
    
    return null;
  }

  /// Validate challenge description
  static String? validateChallengeDescription(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Description is optional
    }
    
    if (value.length > AppConfig.maxChallengeDescriptionLength) {
      return 'Description must be at most ${AppConfig.maxChallengeDescriptionLength} characters';
    }
    
    return null;
  }

  /// Validate stake title
  static String? validateStakeTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'Stake title is required';
    }
    
    if (value.length < AppConfig.minStakeTitleLength) {
      return 'Stake title must be at least ${AppConfig.minStakeTitleLength} characters';
    }
    
    if (value.length > AppConfig.maxStakeTitleLength) {
      return 'Stake title must be at most ${AppConfig.maxStakeTitleLength} characters';
    }
    
    return null;
  }

  /// Validate stake description
  static String? validateStakeDescription(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Description is optional
    }
    
    if (value.length > AppConfig.maxStakeDescriptionLength) {
      return 'Description must be at most ${AppConfig.maxStakeDescriptionLength} characters';
    }
    
    return null;
  }

  /// Validate email format
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Email is optional for anonymous users
    }
    
    if (!value.contains('@') || !value.contains('.')) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }

  /// Validate target streak for bets
  static String? validateTargetStreak(int? value, int currentStreak) {
    if (value == null) {
      return 'Target streak is required';
    }
    
    if (value <= currentStreak) {
      return 'Target streak must be greater than current streak ($currentStreak)';
    }
    
    if (value <= 0) {
      return 'Target streak must be positive';
    }
    
    return null;
  }

  /// Validate duration in weeks
  static String? validateDurationWeeks(int? value) {
    if (value == null) {
      return 'Duration is required';
    }
    
    if (value < 1 || value > 52) {
      return 'Duration must be between 1 and 52 weeks';
    }
    
    return null;
  }

  /// Generate slug from title
  static String generateSlug(String title) {
    return title
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^a-z0-9\s-]'), '')
        .replaceAll(RegExp(r'\s+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
  }
} 