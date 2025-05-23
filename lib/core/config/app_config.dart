import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

@singleton
class AppConfig {
  static const String appName = 'BetPot';
  static const String appVersion = '1.0.0';
  
  // API Configuration
  static const int apiTimeout = 30000; // 30 seconds
  static const int maxRetries = 3;
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String betsCollection = 'bets';
  static const String rewardsCollection = 'rewards';
  
  // Cache Configuration
  static const int cacheDuration = 7; // days
  
  // UI Configuration
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 8.0;
  static const Duration animationDuration = Duration(milliseconds: 300);
  
  // Bet Configuration
  static const int minBetDuration = 1; // days
  static const int maxBetDuration = 365; // days
  static const double minMonetaryContribution = 0.25;
  static const double maxMonetaryContribution = 100.0;
  
  // Theme Colors
  static const Color primaryColor = Color(0xFF6200EE);
  static const Color secondaryColor = Color(0xFF03DAC6);
  static const Color errorColor = Color(0xFFB00020);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  
  // Cache keys
  static const String userCacheKey = 'user_cache';
  static const String themeCacheKey = 'theme_cache';
  
  // API endpoints and timeouts
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
  
  // App settings
  static const int maxJokers = 3; // Maximum number of jokers per bet
  static const int defaultBetDuration = 28; // Default bet duration in days
  
  // Feature flags
  static const bool enableGuestMode = true;
  static const bool enableSocialFeatures = true;
  static const bool enableNotifications = true;
  
  // Private constructor
  const AppConfig._();
  
  // Factory constructor
  factory AppConfig() => const AppConfig._();
} 