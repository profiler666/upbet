import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'error_handling.dart';
import '../config/app_config.dart';

/// Date utilities for consistent UTC handling
@immutable
class DateUtils {
  /// Private constructor to prevent instantiation
  const DateUtils._();
  
  /// Get current UTC timestamp
  static DateTime getCurrentUtcTimestamp() {
    return DateTime.now().toUtc();
  }
  
  /// Convert local time to UTC
  static DateTime toUtc(DateTime local) {
    return local.toUtc();
  }
  
  /// Convert UTC to local time
  static DateTime toLocal(DateTime utc) {
    return utc.toLocal();
  }
  
  /// Format UTC timestamp for display
  static String formatForDisplay(DateTime utc) {
    final local = utc.toLocal();
    return '${local.year}-${_pad(local.month)}-${_pad(local.day)} '
           '${_pad(local.hour)}:${_pad(local.minute)}';
  }
  
  /// Format UTC timestamp for API
  static String formatForApi(DateTime utc) {
    return utc.toIso8601String();
  }
  
  /// Parse UTC timestamp from API
  static DateTime parseFromApi(String isoString) {
    return DateTime.parse(isoString).toUtc();
  }
  
  /// Check if a UTC timestamp is within a time window
  static bool isWithinWindow({
    required DateTime timestamp,
    required DateTime windowStart,
    required DateTime windowEnd,
  }) {
    // Ensure all times are in UTC
    final utcTimestamp = timestamp.toUtc();
    final utcWindowStart = windowStart.toUtc();
    final utcWindowEnd = windowEnd.toUtc();
    
    // Check if timestamp is within window (inclusive of start, exclusive of end)
    return !utcTimestamp.isBefore(utcWindowStart) && 
           utcTimestamp.isBefore(utcWindowEnd);
  }
  
  /// Calculate next window start given a window end and duration
  static DateTime calculateNextWindowStart(DateTime windowEnd, Duration windowDuration) {
    return windowEnd.add(windowDuration);
  }

  /// Calculate the end of a time window based on a duration
  static DateTime calculateWindowEnd(DateTime start, Duration windowDuration) {
    return start.add(windowDuration);
  }

  /// Calculate time until next window
  static Duration timeUntilNextWindow({
    required DateTime windowStart,
    required DateTime windowEnd,
  }) {
    final now = getCurrentUtcTimestamp();
    if (now.isAfter(windowEnd)) {
      return Duration.zero;
    }
    if (now.isBefore(windowStart)) {
      return windowStart.difference(now);
    }
    return windowEnd.difference(now);
  }
  
  /// Format duration for display
  static String formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays}d ${duration.inHours.remainder(24)}h';
    }
    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
    }
    if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m ${duration.inSeconds.remainder(60)}s';
    }
    return '${duration.inSeconds}s';
  }

  /// Convert DateTime to Firestore Timestamp
  static Timestamp toFirestoreTimestamp(DateTime dateTime) {
    return Timestamp.fromDate(dateTime.toUtc());
  }

  /// Convert Firestore Timestamp to DateTime
  static DateTime fromFirestoreTimestamp(Timestamp timestamp) {
    return timestamp.toDate().toUtc();
  }
  
  /// Pad number with leading zero
  static String _pad(int n) {
    return n.toString().padLeft(2, '0');
  }

  // --- Domain-specific helpers removed ---
  // TODO: Move bet window/frequency helpers to domain layer.
} 