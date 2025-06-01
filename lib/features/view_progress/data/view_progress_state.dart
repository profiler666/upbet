import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/models/check_in.dart';
import 'package:betpot/core/utils/date_utils.dart' as app_date_utils;

/// State for the view progress feature.
/// 
/// This is a pure view feature that:
/// 1. Displays bet progress and statistics
/// 2. Shows check-in history
/// 3. Calculates time windows
/// 
/// The feature does NOT:
/// - Modify bet state
/// - Handle check-ins
/// - Manage rewards
/// 
/// These actions are handled by their respective atomic features
/// and composed together in the presentation layer (e.g., TrackScreen).
class ViewProgressState {
  final bool isLoading;
  final String? error;
  final Bet? bet;
  final List<CheckIn> checkIns;
  final DateTime windowStart;
  final DateTime windowEnd;
  final DateTime nextWindowStart;

  const ViewProgressState({
    this.isLoading = false,
    this.error,
    this.bet,
    this.checkIns = const [],
    required this.windowStart,
    required this.windowEnd,
    required this.nextWindowStart,
  });

  /// Create a copy of this state with some fields replaced
  ViewProgressState copyWith({
    bool? isLoading,
    String? error,
    Bet? bet,
    List<CheckIn>? checkIns,
    DateTime? windowStart,
    DateTime? windowEnd,
    DateTime? nextWindowStart,
  }) {
    return ViewProgressState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      bet: bet ?? this.bet,
      checkIns: checkIns ?? this.checkIns,
      windowStart: windowStart ?? this.windowStart,
      windowEnd: windowEnd ?? this.windowEnd,
      nextWindowStart: nextWindowStart ?? this.nextWindowStart,
    );
  }

  /// Calculate the progress percentage (0-100)
  double get progressPercentage {
    if (bet == null) return 0;
    final totalWindows = bet!.durationInWeeks * 
        (bet!.frequency == BetFrequency.daily ? 7 : 1);
    final completedCheckIns = checkIns.where((c) => c.isSuccessful).length;
    return (completedCheckIns / totalWindows * 100).clamp(0, 100);
  }

  /// Get the current streak count (successful check-ins)
  int get streakCount => checkIns.where((c) => c.isSuccessful).length;

  /// Get the latest check-in, if any
  CheckIn? get lastCheckIn => checkIns.isEmpty 
      ? null 
      : checkIns.reduce((a, b) => a.timestamp.isAfter(b.timestamp) ? a : b);

  /// Check if the current time is within the check-in window
  bool get isWithinWindow => app_date_utils.DateUtils.isWithinWindow(
    timestamp: app_date_utils.DateUtils.getCurrentUtcTimestamp(),
    windowStart: windowStart,
    windowEnd: windowEnd,
  );

  /// Calculate time remaining in current window
  Duration get timeRemaining => !isWithinWindow 
      ? Duration.zero 
      : windowEnd.difference(app_date_utils.DateUtils.getCurrentUtcTimestamp());

  /// Get the number of jokers used
  int get jokersUsed {
    return checkIns.where((c) => c.usedJoker).length;
  }

  /// Get the number of remaining jokers
  int get remainingJokers {
    if (bet == null) return 0;
    return bet!.jokerCount - jokersUsed;
  }

  /// Get the total number of windows in the bet
  int get totalWindows {
    if (bet == null) return 0;
    return bet!.durationInWeeks * 
        (bet!.frequency == BetFrequency.daily ? 7 : 1);
  }

  /// Get the number of windows remaining
  int get remainingWindows {
    return totalWindows - streakCount;
  }

  /// Calculate time until next check-in window
  Duration get timeUntilWindow {
    if (isWithinWindow) return Duration.zero;
    return windowStart.difference(app_date_utils.DateUtils.getCurrentUtcTimestamp());
  }
} 