import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:uuid/uuid.dart';
import '../models/notification.dart';
import '../repositories/notification_repository.dart';
import '../../bet/models/bet.dart';
import '../../../core/utils/error_handling.dart';

/// Service for managing notifications
class NotificationService {
  final NotificationRepository _repository;
  final FlutterLocalNotificationsPlugin _localNotifications;
  final Uuid _uuid;

  NotificationService({
    required NotificationRepository repository,
    FlutterLocalNotificationsPlugin? localNotifications,
    Uuid? uuid,
  }) : _repository = repository,
       _localNotifications = localNotifications ?? FlutterLocalNotificationsPlugin(),
       _uuid = uuid ?? const Uuid();

  /// Initialize the notification service
  Future<void> initialize() async {
    // Initialize timezone data
    tz.initializeTimeZones();
    
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(initSettings);
  }

  /// Schedule a check-in reminder for a bet
  Future<void> scheduleCheckInReminder(Bet bet, String userId) async {
    try {
      // Only schedule reminders for active bets where user is participant
      if (bet.status != BetStatus.active || bet.participantId != userId) {
        return;
      }

      // Check if user has already checked in for current window
      final now = DateTime.now().toUtc();
      final hasCheckedIn = bet.lastCheckIn != null &&
          bet.lastCheckIn!.isAfter(bet.windowStart) &&
          bet.lastCheckIn!.isBefore(bet.windowEnd);

      if (hasCheckedIn) {
        return; // Already checked in, no reminder needed
      }

      // Schedule reminder 1 hour before window ends (window times are in UTC)
      final reminderTime = bet.windowEnd.subtract(const Duration(hours: 1));
      
      // Only schedule if reminder time is in the future
      if (reminderTime.isBefore(now)) {
        return;
      }

      // Check if we already have a pending reminder for this bet
      final existingNotifications = await _repository.getPendingNotifications(userId);
      final hasExistingReminder = existingNotifications.any(
        (n) => n.betId == bet.id && n.type == NotificationType.checkInReminder,
      );

      if (hasExistingReminder) {
        return; // Already have a reminder scheduled
      }

      // Create notification
      final notification = AppNotification(
        id: _uuid.v4(),
        userId: userId,
        betId: bet.id,
        type: NotificationType.checkInReminder,
        status: NotificationStatus.pending,
        title: 'Check-in Reminder',
        body: 'Your bet "${bet.challengeText}" is due in 1 hour!',
        scheduledAt: reminderTime,
        createdAt: now,
      );

      // Save to repository
      await _repository.createNotification(notification);

      // Schedule local notification
      await _scheduleLocalNotification(notification);
    } catch (e) {
      throw AppError.state('Failed to schedule check-in reminder: $e');
    }
  }

  /// Reschedule all pending notifications (called when app resumes)
  Future<void> reschedulePendingNotifications(String userId) async {
    try {
      final pendingNotifications = await _repository.getPendingNotifications(userId);
      
      for (final notification in pendingNotifications) {
        // Only reschedule if the scheduled time is still in the future
        if (notification.scheduledAt.isAfter(DateTime.now().toUtc())) {
          await _scheduleLocalNotification(notification);
        } else {
          // If notification time has passed, dismiss it
          await dismissNotification(notification.id);
        }
      }
    } catch (e) {
      throw AppError.state('Failed to reschedule pending notifications: $e');
    }
  }

  /// Clear all notifications for a bet (called when bet is completed, failed, or deleted)
  Future<void> clearNotificationsForBet(String betId) async {
    try {
      // Get pending notifications to cancel local notifications first
      final pendingNotifications = await _repository.getPendingNotifications(betId);
      
      // Cancel local notifications for pending notifications
      for (final notification in pendingNotifications) {
        if (notification.betId == betId) {
          await _cancelLocalNotification(notification.id);
        }
      }
      
      // Delete all notifications for this bet from repository
      await _repository.deleteNotificationsForBet(betId);
    } catch (e) {
      throw AppError.state('Failed to clear notifications for bet: $e');
    }
  }

  /// Dismiss notifications for a bet (e.g., when user checks in)
  Future<void> dismissNotificationsForBet(String betId) async {
    try {
      // Get all pending notifications for this bet
      final pendingNotifications = await _repository.getPendingNotifications(betId);
      
      // Dismiss each one
      for (final notification in pendingNotifications) {
        if (notification.betId == betId) {
          await _repository.dismissNotification(notification.id);
          await _cancelLocalNotification(notification.id);
        }
      }
    } catch (e) {
      throw AppError.state('Failed to dismiss notifications for bet: $e');
    }
  }

  /// Get unread notification count for a user
  Future<int> getUnreadCount(String userId) async {
    try {
      return await _repository.getNotificationCount(userId);
    } catch (e) {
      throw AppError.network('Failed to get notification count: $e');
    }
  }

  /// Get all notifications for a user
  Future<List<AppNotification>> getUserNotifications(String userId) async {
    try {
      return await _repository.getUserNotifications(userId);
    } catch (e) {
      throw AppError.network('Failed to get user notifications: $e');
    }
  }

  /// Dismiss a specific notification
  Future<void> dismissNotification(String notificationId) async {
    try {
      await _repository.dismissNotification(notificationId);
      await _cancelLocalNotification(notificationId);
    } catch (e) {
      throw AppError.state('Failed to dismiss notification: $e');
    }
  }

  /// Schedule a local notification
  Future<void> _scheduleLocalNotification(AppNotification notification) async {
    final androidDetails = AndroidNotificationDetails(
      'betpot_reminders',
      'BetPot Reminders',
      channelDescription: 'Reminders for bet check-ins',
      importance: Importance.high,
      priority: Priority.high,
    );

    final iosDetails = const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.zonedSchedule(
      int.parse(notification.id.hashCode.toString().replaceAll('-', '')),
      notification.title,
      notification.body,
      _convertToTZDateTime(notification.scheduledAt),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancel a local notification
  Future<void> _cancelLocalNotification(String notificationId) async {
    final id = int.parse(notificationId.hashCode.toString().replaceAll('-', ''));
    await _localNotifications.cancel(id);
  }

  /// Convert DateTime to TZDateTime for scheduling
  tz.TZDateTime _convertToTZDateTime(DateTime dateTime) {
    // Convert UTC time to local timezone for scheduling
    // This ensures notifications fire at the correct local time
    final localTime = dateTime.toLocal();
    return tz.TZDateTime.from(localTime, tz.local);
  }
} 