import 'package:flutter/foundation.dart';

/// App-wide configuration and constants
class AppConfig {
  // Private constructor to prevent instantiation
  const AppConfig._();

  // Environment
  static const bool isDevelopment = kDebugMode;
  static const bool isProduction = !kDebugMode;

  // Debug configuration - only active in debug mode
  static const debug = DebugConfig._();

  // Firebase configuration
  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'betpot-dev',
  );

  // Cache configuration
  static const Duration cacheDuration = Duration(hours: 24);
  static const int maxOfflineQueueSize = 100;
  static const int maxCachedBets = 50;
  static const Duration offlineQueueSyncInterval = Duration(minutes: 15);

  // User validation constants
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 20;
  static const int minDisplayNameLength = 3;
  static const int maxDisplayNameLength = 20;

  // Reward configuration
  static const int maxDisplayedRewards = 5;

  // Time window configuration
  static const Duration dailyWindowDuration = Duration(hours: 24);
  static const Duration weeklyWindowDuration = Duration(days: 7);
  static const Duration dailyCheckInWindow = Duration(hours: 24);
  static const Duration weeklyCheckInWindow = Duration(days: 7);

  // Validation patterns
  static final RegExp usernamePattern = RegExp(r'^[a-zA-Z0-9_]+$');
  static final RegExp inviteCodePattern = RegExp(r'^[A-Z]+-[A-Z]+-\d+$');

  // Error messages
  static const String errorNetwork = 'Network error occurred. Please check your connection.';
  static const String errorAuth = 'Authentication error. Please sign in again.';
  static const String errorValidation = 'Invalid input. Please check your data.';
  static const String errorNotFound = 'Resource not found.';
  static const String errorRateLimit = 'Too many requests. Please try again later.';
  static const String errorServer = 'Server error occurred. Please try again later.';
  static const String errorUnknown = 'An unexpected error occurred. Please try again.';

  // Error handling
  static const Duration networkRetryDelay = Duration(seconds: 2);
  static const int maxNetworkRetries = 3;

  // Feature flags
  static const bool enableOfflineSupport = true;
  static const bool enableAnalytics = true;
  static const bool enableCrashReporting = true;
  static const bool enablePerformanceMonitoring = !kDebugMode;

  // API configuration
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.betpot.app',
  );
  static const Duration apiTimeout = Duration(seconds: 30);
  static const int maxRetries = 3;

  // Web invitation configuration
  static const String webInviteBaseUrl = String.fromEnvironment(
    'WEB_INVITE_BASE_URL',
    defaultValue: 'https://profiler666.github.io/betpot-web-invite',
  );
  static const String appScheme = 'betpot';
  static const String appJoinPath = '/join';

  // Storage keys
  static const String keyAuthToken = 'auth_token';
  static const String keyUserId = 'user_id';
  static const String keyLastSync = 'last_sync';
  static const String keyOfflineQueue = 'offline_queue';
  static const String keyAppSettings = 'app_settings';

  // Analytics events
  static const String eventBetCreated = 'bet_created';
  static const String eventBetJoined = 'bet_joined';
  static const String eventCheckIn = 'check_in';
  static const String eventRewardAdded = 'reward_added';
  static const String eventBetCompleted = 'bet_completed';
  static const String eventBetFailed = 'bet_failed';
  static const String eventRewardClaimed = 'reward_claimed';
  static const String eventFriendAdded = 'friend_added';
  static const String eventUserRegistered = 'user_registered';
  static const String eventUserLoggedIn = 'user_logged_in';
  static const String eventUserLoggedOut = 'user_logged_out';
  static const String eventError = 'error';

  // Performance traces
  static const String traceBetCreation = 'bet_creation';
  static const String traceBetCompletion = 'bet_completion';
  static const String traceCheckIn = 'check_in';
  static const String traceRewardClaim = 'reward_claim';
  static const String traceFriendAdd = 'friend_add';
  static const String traceUserRegistration = 'user_registration';
  static const String traceUserLogin = 'user_login';
  static const String traceAppStartup = 'app_startup';
  static const String traceScreenLoad = 'screen_load';
  static const String traceDataFetch = 'data_fetch';
  static const String traceDataSync = 'data_sync';
  static const String traceOfflineOperation = 'offline_operation';
  static const String traceErrorHandling = 'error_handling';

  // UI Constants
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration toastDuration = Duration(seconds: 3);
  static const int maxDisplayedCheckIns = 10;

  /// App version constants
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';

  /// Invite code expiry duration
  static const Duration inviteCodeExpiry = Duration(hours: 48);

  /// Bet configuration
  static const bet = BetConfig._();
}

/// Configuration for bets
class BetConfig {
  const BetConfig._();

  /// Minimum duration in weeks
  static const int minDurationWeeks = 1;

  /// Maximum duration in weeks
  static const int maxDurationWeeks = 7;

  /// Initial number of jokers
  static const int initialJokerCount = 0;

  /// Maximum number of jokers per bet
  static const int maxJokersPerBet = 3;

  /// Maximum number of rewards per bet
  static const int maxRewardsPerBet = 99;

  /// Minimum length of challenge text
  static const int minChallengeLength = 3;

  /// Maximum length of challenge text
  static const int maxChallengeLength = 100;

  /// Maximum number of lines in challenge text
  static const int maxChallengeLines = 2;

  /// Minimum length of reward title
  static const int minRewardTitleLength = 3;

  /// Maximum length of reward title
  static const int maxRewardTitleLength = 100;

  /// Maximum number of lines in reward title
  static const int maxRewardTitleLines = 2;

  /// Duration for invite codes
  static const Duration inviteCodeDuration = Duration(days: 7);

  /// Length of invite codes
  static const int inviteCodeLength = 6;
}

/// Debug-only configuration
/// This class and all its members are completely removed in release builds
/// due to the use of kDebugMode
class DebugConfig {
  const DebugConfig._();

  /// Whether to use test mode (1-minute windows)
  /// Only active in debug builds
  /// Disabled by default, can be enabled by setting ENABLE_TEST_MODE environment variable
  bool get useTestMode {
    if (!kDebugMode) return false;
    
    // Check if test mode is explicitly enabled
    const enableTestMode = bool.fromEnvironment('ENABLE_TEST_MODE', defaultValue: false);
    if (enableTestMode) {
      debugPrint('🧪 Test mode enabled via ENABLE_TEST_MODE environment variable');
      return true;
    }
    
    return false;
  }

  /// Get window duration for a frequency in test mode
  /// Returns 1 minute for any frequency in test mode
  /// Returns normal duration in release mode
  Duration getWindowDuration(bool isDaily) => kDebugMode && useTestMode
    ? const Duration(minutes: 1)
    : (isDaily ? const Duration(hours: 24) : const Duration(days: 7));

  /// Get total windows for a bet in test mode
  /// Returns days (as minutes) in test mode
  /// Returns normal calculation in release mode
  int getTotalWindows(int weeks, bool isDaily) => kDebugMode && useTestMode
    ? weeks * 7  // Convert weeks to days (minutes)
    : (isDaily ? weeks * 7 : weeks);
} 