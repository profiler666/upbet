class CheckInState {
  final bool isLoading;
  final bool isWithinWindow;
  final DateTime windowStartTime;
  final DateTime windowEndTime;
  final double completionRatio;
  final int streakCount;
  final int jokerCount;
  final DateTime? lastCheckInTime;
  final bool hasCheckedInToday;
  final String? error;

  const CheckInState({
    required this.isLoading,
    required this.isWithinWindow,
    required this.windowStartTime,
    required this.windowEndTime,
    required this.completionRatio,
    required this.streakCount,
    required this.jokerCount,
    this.lastCheckInTime,
    required this.hasCheckedInToday,
    this.error,
  });

  CheckInState copyWith({
    bool? isLoading,
    bool? isWithinWindow,
    DateTime? windowStartTime,
    DateTime? windowEndTime,
    double? completionRatio,
    int? streakCount,
    int? jokerCount,
    DateTime? lastCheckInTime,
    bool? hasCheckedInToday,
    String? error,
  }) {
    return CheckInState(
      isLoading: isLoading ?? this.isLoading,
      isWithinWindow: isWithinWindow ?? this.isWithinWindow,
      windowStartTime: windowStartTime ?? this.windowStartTime,
      windowEndTime: windowEndTime ?? this.windowEndTime,
      completionRatio: completionRatio ?? this.completionRatio,
      streakCount: streakCount ?? this.streakCount,
      jokerCount: jokerCount ?? this.jokerCount,
      lastCheckInTime: lastCheckInTime ?? this.lastCheckInTime,
      hasCheckedInToday: hasCheckedInToday ?? this.hasCheckedInToday,
      error: error,
    );
  }

  String get windowDescription {
    if (!isWithinWindow) {
      return 'Check-in window is closed';
    }
    final now = DateTime.now().toUtc();
    final timeUntilStart = windowStartTime.difference(now);
    final timeUntilEnd = windowEndTime.difference(now);
    
    if (timeUntilStart.inMilliseconds < 0 && timeUntilEnd.inMilliseconds > 0) {
      return 'Check-in window is open';
    } else if (timeUntilStart.inMilliseconds > 0) {
      return 'Next check-in window starts in ${_formatDuration(timeUntilStart)}';
    } else {
      return 'Check-in window has ended';
    }
  }

  Duration get timeRemaining {
    if (!isWithinWindow) return Duration.zero;
    final now = DateTime.now().toUtc();
    return windowEndTime.difference(now);
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '$hours hour${hours == 1 ? '' : 's'} $minutes minute${minutes == 1 ? '' : 's'}';
    }
    return '$minutes minute${minutes == 1 ? '' : 's'}';
  }
} 