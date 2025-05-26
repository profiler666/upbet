import 'package:cloud_firestore/cloud_firestore.dart';

class CheckinWindowUtils {
  /// Returns the start time of the current check-in window.
  static DateTime currentWindowStart({
    required Timestamp startDate,
    required String frequency,
    required DateTime now,
  }) {
    final start = startDate.toDate();
    final duration = _getDuration(frequency);
    final diff = now.difference(start);
    final windowIndex = diff.inSeconds ~/ duration.inSeconds;
    return start.add(duration * windowIndex);
  }

  /// Returns the end time of the current check-in window.
  static DateTime currentWindowEnd({
    required Timestamp startDate,
    required String frequency,
    required DateTime now,
  }) {
    final start = currentWindowStart(startDate: startDate, frequency: frequency, now: now);
    final duration = _getDuration(frequency);
    return start.add(duration);
  }

  /// Returns the time until the current window ends.
  static Duration timeUntilWindowEnd({
    required Timestamp startDate,
    required String frequency,
    required DateTime now,
  }) {
    final end = currentWindowEnd(startDate: startDate, frequency: frequency, now: now);
    return end.difference(now);
  }

  /// Returns true if the user has checked in for the current window.
  static bool hasCheckedInForCurrentWindow({
    required List<Map<String, dynamic>> checkins,
    required Timestamp startDate,
    required String frequency,
    required DateTime now,
  }) {
    final windowStart = currentWindowStart(startDate: startDate, frequency: frequency, now: now);
    final windowEnd = currentWindowEnd(startDate: startDate, frequency: frequency, now: now);
    return checkins.any((checkin) {
      final checkinTime = (checkin['timestamp'] as Timestamp).toDate();
      return checkinTime.isAfter(windowStart) && checkinTime.isBefore(windowEnd);
    });
  }

  /// Returns true if the current window is still active.
  static bool isCurrentWindowActive({
    required Timestamp startDate,
    required String frequency,
    required DateTime now,
  }) {
    final windowEnd = currentWindowEnd(startDate: startDate, frequency: frequency, now: now);
    return now.isBefore(windowEnd);
  }

  /// Returns the number of consecutive successful check-ins (streak).
  /// Also returns the number of jokers earned (1 for every 7 days of streak).
  static Map<String, int> calculateStreakAndJokers({
    required List<Map<String, dynamic>> checkins,
    required Timestamp startDate,
    required String frequency,
    required DateTime now,
    required int jokerCount,
  }) {
    if (checkins.isEmpty) return {'streak': 0, 'jokersEarned': 0};

    final sortedCheckins = List<Map<String, dynamic>>.from(checkins)
      ..sort((a, b) => (b['timestamp'] as Timestamp)
          .toDate()
          .compareTo((a['timestamp'] as Timestamp).toDate()));

    int streak = 0;
    int jokersEarned = 0;
    DateTime? lastCheckinTime;

    // Calculate all check-in windows from start to now
    final List<DateTime> windowEnds = [];
    DateTime windowStart = startDate.toDate();
    final endDate = now;
    final duration = _getDuration(frequency);

    while (windowStart.isBefore(endDate)) {
      final windowEnd = windowStart.add(duration);
      if (windowEnd.isAfter(endDate)) break;
      windowEnds.add(windowEnd);
      windowStart = windowEnd;
    }

    // Check each window in reverse order
    for (final windowEnd in windowEnds.reversed) {
      final windowStart = windowEnd.subtract(duration);
      
      // Find check-in for this window
      final checkin = sortedCheckins.firstWhere(
        (c) {
          final t = (c['timestamp'] as Timestamp).toDate();
          return t.isAfter(windowStart) && t.isBefore(windowEnd);
        },
        orElse: () => {},
      );

      if (checkin.isNotEmpty) {
        // Successful check-in
        streak++;
        // Award joker every 7 days of streak
        if (streak % 7 == 0) {
          jokersEarned++;
        }
        lastCheckinTime = (checkin['timestamp'] as Timestamp).toDate();
      } else if (jokerCount > 0) {
        // Use a joker and reset streak
        jokerCount--;
        streak = 0;
      } else {
        // No jokers left, streak broken
        streak = 0;
        break;
      }
    }

    return {
      'streak': streak,
      'jokersEarned': jokersEarned,
    };
  }

  /// Returns the duration for a given frequency.
  static Duration _getDuration(String frequency) {
    switch (frequency) {
      case 'Weekly':
        return const Duration(days: 7);
      case 'Every Minute':
        return const Duration(minutes: 1);
      case 'Daily':
      default:
        return const Duration(days: 1);
    }
  }
} 