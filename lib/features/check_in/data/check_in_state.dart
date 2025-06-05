import 'dart:math' show min;
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/models/check_in.dart';

/// State for the check-in feature
class CheckInState {
  final Bet bet;
  final bool isLoading;
  final String? error;
  final bool isWindowExpired;
  final bool isWithinWindow;
  final DateTime windowStart;
  final DateTime windowEnd;
  final DateTime nextWindowStart;
  final BetStatus status;
  final int streakCount;
  final int jokerCount;
  final int completionCount;
  final DateTime? completedAt;
  final DateTime? failedAt;

  CheckInState({
    required this.bet,
    this.isLoading = false,
    this.error,
    required this.isWindowExpired,
    required this.isWithinWindow,
    required this.windowStart,
    required this.windowEnd,
    required this.nextWindowStart,
    required this.status,
    required this.streakCount,
    required this.jokerCount,
    required this.completionCount,
    this.completedAt,
    this.failedAt,
  });

  /// Create a copy of this state with updated fields
  CheckInState copyWith({
    Bet? bet,
    bool? isLoading,
    String? error,
    bool? isWindowExpired,
    bool? isWithinWindow,
    DateTime? windowStart,
    DateTime? windowEnd,
    DateTime? nextWindowStart,
    BetStatus? status,
    int? streakCount,
    int? jokerCount,
    int? completionCount,
    DateTime? completedAt,
    DateTime? failedAt,
  }) {
    return CheckInState(
      bet: bet ?? this.bet,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isWindowExpired: isWindowExpired ?? this.isWindowExpired,
      isWithinWindow: isWithinWindow ?? this.isWithinWindow,
      windowStart: windowStart ?? this.windowStart,
      windowEnd: windowEnd ?? this.windowEnd,
      nextWindowStart: nextWindowStart ?? this.nextWindowStart,
      status: status ?? this.status,
      streakCount: streakCount ?? this.streakCount,
      jokerCount: jokerCount ?? this.jokerCount,
      completionCount: completionCount ?? this.completionCount,
      completedAt: completedAt ?? this.completedAt,
      failedAt: failedAt ?? this.failedAt,
    );
  }

  /// Create a new state with immediate window expiry
  CheckInState withExpiredWindow() {
    final now = DateTime.now().toUtc();
    return copyWith(
      isWindowExpired: true,
      isWithinWindow: false,
      status: jokerCount > 0 ? status : BetStatus.failed,
      jokerCount: jokerCount > 0 ? jokerCount - 1 : 0,
      streakCount: 0, // Reset streak when window expires
      failedAt: jokerCount > 0 ? null : now,
    );
  }

  /// Create a new state with immediate check-in
  CheckInState withCheckIn(bool isSuccessful) {
    return copyWith(
      streakCount: isSuccessful ? streakCount + 1 : 0,
      completionCount: isSuccessful ? completionCount + 1 : completionCount,
      jokerCount: isSuccessful ? min(3, jokerCount + (streakCount + 1) % 7 == 0 ? 1 : 0) : jokerCount,
    );
  }

  /// Create a new state with immediate bet completion
  CheckInState withCompleted() {
    return copyWith(
      status: BetStatus.completed,
      completedAt: DateTime.now().toUtc(),
    );
  }

  /// Create a new state with immediate bet failure
  CheckInState withFailed() {
    return copyWith(
      status: BetStatus.failed,
      failedAt: DateTime.now().toUtc(),
    );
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
        return 'Check-in available until midnight ($hoursLeft hours left)';
      } else {
        final minutesLeft = timeRemaining.inMinutes;
        return 'Check-in available until midnight ($minutesLeft minutes left)';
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