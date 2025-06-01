import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/models/check_in.dart';
import 'package:betpot/core/utils/date_utils.dart' as app_date_utils;

/// State for the check-in feature
class CheckInState {
  final bool isLoading;
  final String? error;
  final CheckIn? lastCheckIn;
  final int streakCount;
  final int jokerCount;
  final DateTime windowStart;
  final DateTime windowEnd;
  final BetStatus status;

  const CheckInState({
    this.isLoading = false,
    this.error,
    this.lastCheckIn,
    required this.streakCount,
    required this.jokerCount,
    required this.windowStart,
    required this.windowEnd,
    this.status = BetStatus.active,
  });

  /// Create a copy of this state with some fields replaced
  CheckInState copyWith({
    bool? isLoading,
    String? error,
    CheckIn? lastCheckIn,
    int? streakCount,
    int? jokerCount,
    DateTime? windowStart,
    DateTime? windowEnd,
    BetStatus? status,
  }) {
    return CheckInState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      lastCheckIn: lastCheckIn ?? this.lastCheckIn,
      streakCount: streakCount ?? this.streakCount,
      jokerCount: jokerCount ?? this.jokerCount,
      windowStart: windowStart ?? this.windowStart,
      windowEnd: windowEnd ?? this.windowEnd,
      status: status ?? this.status,
    );
  }

  /// Check if the current time is within the check-in window
  /// For daily bets, this is from midnight to midnight of the current day
  bool get isWithinWindow {
    if (status != BetStatus.active) return false;
    final now = DateTime.now();
    // For daily bets, check if we're within today's window (midnight to midnight)
    return now.isAfter(windowStart) && now.isBefore(windowEnd);
  }

  /// Check if the check-in window has expired
  /// For daily bets, this means we're past midnight
  bool get isWindowExpired {
    if (status != BetStatus.active) return false;
    final now = DateTime.now();
    return now.isAfter(windowEnd);
  }

  /// Get the time until the next check-in window
  /// For daily bets, this is until midnight of the current day
  Duration get timeUntilWindow {
    if (status != BetStatus.active) return Duration.zero;
    final now = DateTime.now();
    if (now.isAfter(windowStart)) {
      return Duration.zero;
    }
    return windowStart.difference(now);
  }

  /// Get the time remaining in the current check-in window
  /// For daily bets, this is until midnight of the current day
  Duration get timeRemaining {
    if (status != BetStatus.active) return Duration.zero;
    final now = DateTime.now();
    if (!isWithinWindow) {
      return Duration.zero;
    }
    return windowEnd.difference(now);
  }

  /// Get a human-readable description of the current window
  String get windowDescription {
    if (status != BetStatus.active) return 'Bet is not active';
    final now = DateTime.now();
    
    if (now.isBefore(windowStart)) {
      return 'Check-in opens at midnight';
    } else if (now.isAfter(windowEnd)) {
      return 'Check-in window has closed';
    } else {
      final hoursLeft = timeRemaining.inHours;
      if (hoursLeft > 0) {
        return 'Check-in available until midnight (${hoursLeft} hours left)';
      } else {
        final minutesLeft = timeRemaining.inMinutes;
        return 'Check-in available until midnight (${minutesLeft} minutes left)';
      }
    }
  }

  /// Check if the bet is completed
  bool get isCompleted => status == BetStatus.completed;

  /// Check if the bet has failed
  bool get hasFailed => status == BetStatus.failed;

  /// Check if the bet is active
  bool get isActive => status == BetStatus.active;
} 