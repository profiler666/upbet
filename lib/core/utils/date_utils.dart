/// Date utility functions for Upbet app
class DateUtils {
  /// Get current UTC time
  static DateTime get now => DateTime.now().toUtc();

  /// Get start of day in UTC
  static DateTime startOfDay(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day);
  }

  /// Get end of day in UTC
  static DateTime endOfDay(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day, 23, 59, 59, 999);
  }

  /// Get start of week in UTC
  static DateTime startOfWeek(DateTime date) {
    final daysFromMonday = date.weekday - 1;
    return startOfDay(date.subtract(Duration(days: daysFromMonday)));
  }

  /// Get end of week in UTC
  static DateTime endOfWeek(DateTime date) {
    final daysToSunday = 7 - date.weekday;
    return endOfDay(date.add(Duration(days: daysToSunday)));
  }

  /// Check if a date is within a time window
  static bool isWithinWindow(DateTime date, DateTime windowStart, DateTime windowEnd) {
    return date.isAfter(windowStart) && date.isBefore(windowEnd);
  }

  /// Calculate days between two dates
  static int daysBetween(DateTime start, DateTime end) {
    return end.difference(start).inDays;
  }

  /// Calculate weeks between two dates
  static int weeksBetween(DateTime start, DateTime end) {
    return end.difference(start).inDays ~/ 7;
  }

  /// Format date for display
  static String formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'Today';
    } else if (dateOnly == yesterday) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  /// Format time for display
  static String formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Get timezone offset string
  static String getTimezoneOffset() {
    final now = DateTime.now();
    final offset = now.timeZoneOffset;
    final hours = offset.inHours.abs();
    final minutes = (offset.inMinutes.abs() % 60);
    
    if (offset.isNegative) {
      return '-${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
    } else {
      return '+${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
    }
  }

  /// Check if a date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && 
           date.month == now.month && 
           date.day == now.day;
  }

  /// Check if a date is this week
  static bool isThisWeek(DateTime date) {
    final now = DateTime.now();
    final startOfThisWeek = startOfWeek(now);
    final endOfThisWeek = endOfWeek(now);
    return date.isAfter(startOfThisWeek) && date.isBefore(endOfThisWeek);
  }
} 