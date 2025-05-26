class AppConstants {
  // App Info
  static const String appName = 'BetPot';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';

  // API
  static const int apiTimeoutSeconds = 30;
  static const int maxRetryAttempts = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  // Cache
  static const Duration cacheDuration = Duration(days: 7);
  static const int maxCacheSize = 50 * 1024 * 1024; // 50MB

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 32;
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 30;
  static const int maxBetTitleLength = 100;
  static const int maxBetDescriptionLength = 500;
  static const int maxCommentLength = 1000;

  // Bet
  static const int minBetDurationDays = 1;
  static const int maxBetDurationDays = 365;
  static const double minBetAmount = 1.0;
  static const double maxBetAmount = 10000.0;
  static const int maxParticipantsPerBet = 100;
  static const int maxActiveBetsPerUser = 10;

  // Check-in
  static const int maxCheckInWindowMinutes = 60;
  static const int minCheckInWindowMinutes = 5;
  static const int maxCheckInGracePeriodMinutes = 15;

  // Invite Code
  static const int inviteCodeLength = 8;
  static const Duration inviteCodeExpiry = Duration(days: 7);

  // File Upload
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedImageTypes = ['image/jpeg', 'image/png', 'image/gif'];
  static const int maxImageDimension = 2048;

  // Notifications
  static const Duration notificationThrottle = Duration(minutes: 5);
  static const int maxNotificationRetries = 3;

  // Analytics
  static const Duration analyticsBatchInterval = Duration(minutes: 15);
  static const int maxAnalyticsEventsPerBatch = 100;

  // Error Messages
  static const String genericErrorMessage = 'Something went wrong. Please try again.';
  static const String networkErrorMessage = 'Please check your internet connection and try again.';
  static const String unauthorizedErrorMessage = 'You are not authorized to perform this action.';
  static const String notFoundErrorMessage = 'The requested resource was not found.';
  static const String validationErrorMessage = 'Please check your input and try again.';
  static const String serverErrorMessage = 'An unexpected error occurred. Please try again later.';

  // Feature Flags
  static const bool enableSocialFeatures = true;
  static const bool enableAnalytics = true;
  static const bool enablePushNotifications = true;
  static const bool enableDeepLinks = true;
  static const bool enableBiometrics = true;

  // Deep Links
  static const String deepLinkScheme = 'betpot';
  static const String deepLinkHost = 'app.betpot.com';
  static const String deepLinkJoinPath = '/join';
  static const String deepLinkBetPath = '/bet';
  static const String deepLinkProfilePath = '/profile';

  // Shared Preferences Keys
  static const String prefsKeyTheme = 'theme_mode';
  static const String prefsKeyLanguage = 'language_code';
  static const String prefsKeyNotifications = 'notifications_enabled';
  static const String prefsKeyOnboarding = 'onboarding_completed';
  static const String prefsKeyTermsAccepted = 'terms_accepted';
  static const String prefsKeyLastSync = 'last_sync_timestamp';
  static const String prefsKeyUserPreferences = 'user_preferences';
  static const String prefsKeyAuthToken = 'auth_token';
  static const String prefsKeyRefreshToken = 'refresh_token';
  static const String prefsKeyUserId = 'user_id';
  static const String prefsKeyUserEmail = 'user_email';
  static const String prefsKeyUserDisplayName = 'user_display_name';
  static const String prefsKeyUserPhotoUrl = 'user_photo_url';
} 