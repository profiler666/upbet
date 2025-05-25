import 'package:cloud_firestore/cloud_firestore.dart';

class CheckinWindowUtils {
  /// Returns the start time of the current check-in window.
  static DateTime currentWindowStart({
    required Timestamp startDate,
    required String frequency,
    required DateTime now,
  }) {
    final start = startDate.toDate();
    final duration = frequency == 'Weekly'
        ? const Duration(days: 7)
        : frequency == 'Every Minute'
            ? const Duration(minutes: 1)
            : const Duration(days: 1);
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
    final duration = frequency == 'Weekly'
        ? const Duration(days: 7)
        : frequency == 'Every Minute'
            ? const Duration(minutes: 1)
            : const Duration(days: 1);
    return start.add(duration);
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
} 