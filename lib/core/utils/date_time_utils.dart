import 'package:intl/intl.dart';

class DateTimeUtils {
  static String formatDate(DateTime date, {String pattern = 'yMMMd'}) {
    return DateFormat(pattern).format(date);
  }

  static String formatTime(DateTime date, {String pattern = 'jm'}) {
    return DateFormat(pattern).format(date);
  }

  static String formatDateTime(DateTime date, {String pattern = 'yMMMd jm'}) {
    return DateFormat(pattern).format(date);
  }

  static DateTime parse(String dateStr, {String pattern = 'yMMMd'}) {
    return DateFormat(pattern).parse(dateStr);
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return isSameDay(now, date);
  }

  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return isSameDay(yesterday, date);
  }
} 