import '../config/app_config.dart';
import 'error_handling.dart';
import 'date_utils.dart';

/// Utility class for input validation
class Validation {
  /// Private constructor to prevent instantiation
  Validation._();
  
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
    if (!AppConfig.usernamePattern.hasMatch(value)) {
      return 'Username can only contain letters, numbers, and underscores';
    }
    return null;
  }
  
  /// Validate display name
  static String? validateDisplayName(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Optional
    }
    if (value.length < AppConfig.minDisplayNameLength) {
      return 'Display name must be at least ${AppConfig.minDisplayNameLength} characters';
    }
    if (value.length > AppConfig.maxDisplayNameLength) {
      return 'Display name must be at most ${AppConfig.maxDisplayNameLength} characters';
    }
    if (!AppConfig.usernamePattern.hasMatch(value)) {
      return 'Display name can only contain letters, numbers, and underscores';
    }
    return null;
  }
  
  /// Validate challenge text
  static String? validateChallengeText(String? value) {
    if (value == null || value.isEmpty) {
      return 'Challenge text is required';
    }
    if (value.length < BetConfig.minChallengeLength) {
      return 'Challenge text must be at least ${BetConfig.minChallengeLength} characters';
    }
    if (value.length > BetConfig.maxChallengeLength) {
      return 'Challenge text must be at most ${BetConfig.maxChallengeLength} characters';
    }
    if (value.split('\n').length > BetConfig.maxChallengeLines) {
      return 'Challenge text must be at most ${BetConfig.maxChallengeLines} lines';
    }
    return null;
  }
  
  /// Validate reward title
  static String? validateRewardTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'Reward title is required';
    }
    if (value.length < BetConfig.minRewardTitleLength) {
      return 'Reward title must be at least ${BetConfig.minRewardTitleLength} characters';
    }
    if (value.length > BetConfig.maxRewardTitleLength) {
      return 'Reward title must be at most ${BetConfig.maxRewardTitleLength} characters';
    }
    if (value.split('\n').length > BetConfig.maxRewardTitleLines) {
      return 'Reward title must be at most ${BetConfig.maxRewardTitleLines} lines';
    }
    return null;
  }
  
  /// Validate invite code
  static String? validateInviteCode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Invite code is required';
    }
    if (!AppConfig.inviteCodePattern.hasMatch(value)) {
      return 'Invalid invite code format (e.g. PROUD-FOX-264)';
    }
    final parts = value.split('-');
    if (parts.length != 3) {
      return 'Invalid invite code format';
    }
    if (!RegExp(r'^[A-Z]+$').hasMatch(parts[0])) {
      return 'First part must be uppercase letters';
    }
    if (!RegExp(r'^[A-Z]+$').hasMatch(parts[1])) {
      return 'Second part must be uppercase letters';
    }
    if (!RegExp(r'^\d+$').hasMatch(parts[2])) {
      return 'Last part must be numbers';
    }
    return null;
  }
  
  /// Validate duration in weeks
  static String? validateDuration(int? value) {
    if (value == null) {
      return 'Duration is required';
    }
    if (value < BetConfig.minDurationWeeks) {
      return 'Duration must be at least ${BetConfig.minDurationWeeks} week';
    }
    if (value > BetConfig.maxDurationWeeks) {
      return 'Duration must be at most ${BetConfig.maxDurationWeeks} weeks';
    }
    return null;
  }
  
  /// Validate reward count
  static String? validateRewardCount(int? value) {
    if (value == null) {
      return 'Reward count is required';
    }
    if (value < 0) {
      return 'Reward count cannot be negative';
    }
    if (value > BetConfig.maxRewardsPerBet) {
      return 'Maximum number of rewards (${BetConfig.maxRewardsPerBet}) reached';
    }
    return null;
  }
  
  /// Validate joker count
  static String? validateJokerCount(int? value) {
    if (value == null) {
      return 'Joker count is required';
    }
    if (value < 0) {
      return 'Joker count cannot be negative';
    }
    if (value > BetConfig.maxJokersPerBet) {
      return 'Maximum number of jokers (${BetConfig.maxJokersPerBet}) reached';
    }
    return null;
  }

  /// Validate photo URL
  static String? validatePhotoUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasAbsolutePath) {
      return 'Invalid photo URL';
    }
    return null;
  }

  /// Validate time window
  static String? validateTimeWindow({
    required DateTime windowStart,
    required DateTime windowEnd,
    required DateTime nextWindowStart,
    required Duration expectedDuration,
  }) {
    final now = DateUtils.getCurrentUtcTimestamp();
    final utcWindowStart = windowStart.toUtc();
    final utcWindowEnd = windowEnd.toUtc();
    final utcNextWindowStart = nextWindowStart.toUtc();

    // Validate window start is not in the future
    if (utcWindowStart.isAfter(now)) {
      return 'Window start cannot be in the future';
    }

    // Validate window end is after window start
    if (!utcWindowEnd.isAfter(utcWindowStart)) {
      return 'Window end must be after window start';
    }

    // Validate next window start is after window end
    if (!utcNextWindowStart.isAfter(utcWindowEnd)) {
      return 'Next window start must be after window end';
    }

    // Validate window duration matches expected duration
    final actualDuration = utcWindowEnd.difference(utcWindowStart);
    if (actualDuration != expectedDuration) {
      return 'Window duration does not match expected duration';
    }

    return null;
  }
  
  /// Throw AppError if validation fails
  static void throwIfInvalid(String? error) {
    if (error != null) {
      throw AppError(
        message: error,
        type: ErrorType.validation,
      );
    }
  }
  
  /// Validate all fields in a map
  static void validateAll(Map<String, String?> validations) {
    for (final entry in validations.entries) {
      throwIfInvalid(entry.value);
    }
  }
} 