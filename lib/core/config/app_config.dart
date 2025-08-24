/// App-wide configuration and constants for Upbet
class AppConfig {
  // App Information
  static const String appName = 'Upbet';
  static const String appVersion = '1.0.0';
  
  // Firebase Configuration
  static const String firebaseProjectId = 'upbet-9795a';
  
  // App Limits
  static const int maxOngoingRuns = 20;
  static const int maxChallengesPerDay = 5;
  static const int maxStakesPerDay = 5;
  static const int maxBetsPerDay = 20;
  static const int maxFollows = 20;
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int feedPageSize = 3;
  
  // Timeouts
  static const Duration networkTimeout = Duration(seconds: 30);
  static const Duration cacheTimeout = Duration(minutes: 5);
  
  // Validation Rules
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 20;
  static const int minChallengeTitleLength = 3;
  static const int maxChallengeTitleLength = 50;
  static const int maxChallengeDescriptionLength = 500;
  static const int minStakeTitleLength = 3;
  static const int maxStakeTitleLength = 100;
  static const int maxStakeDescriptionLength = 300;
  
  // Karma System
  static const int maxKarmaPoints = 9999;
  static const int minKarmaPoints = -666;
  
  // Check-in Windows
  static const Duration dailyWindowDuration = Duration(hours: 24);
  static const Duration weeklyWindowDuration = Duration(days: 7);
  
  // Bet Fulfillment
  static const Duration betFulfillmentWindow = Duration(days: 3);
  
  // Debug Mode
  static const bool enableDebugMode = false;
} 