import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:uuid/uuid.dart';
import '../models/notification.dart';
import '../repositories/notification_repository.dart';
import '../../bet/models/bet.dart';
import '../../user/repositories/user_repository.dart';
import '../../../core/utils/error_handling.dart';

/// Service for managing notifications
class NotificationService {
  final NotificationRepository _repository;
  final FlutterLocalNotificationsPlugin _localNotifications;
  final Uuid _uuid;
  final UserRepository? _userRepository;

  NotificationService({
    required NotificationRepository repository,
    FlutterLocalNotificationsPlugin? localNotifications,
    Uuid? uuid,
    UserRepository? userRepository,
  }) : _repository = repository,
       _localNotifications = localNotifications ?? FlutterLocalNotificationsPlugin(),
       _uuid = uuid ?? const Uuid(),
       _userRepository = userRepository;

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

    // Create notification channels for Android
    await _createNotificationChannels();
  }

  /// Create notification channels for Android
  Future<void> _createNotificationChannels() async {
    const androidReminderChannel = AndroidNotificationChannel(
      'betpot_reminders',
      'BetPot Reminders',
      description: 'Reminders for bet check-ins',
      importance: Importance.high,
    );

    const androidRewardChannel = AndroidNotificationChannel(
      'betpot_rewards',
      'BetPot Rewards',
      description: 'Notifications when rewards are added to your bets',
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidReminderChannel);

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidRewardChannel);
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

      // Check if we already have a pending reminder for this bet and window
      final existingNotifications = await _repository.getPendingNotifications(userId);
      final hasExistingReminder = existingNotifications.any(
        (n) => n.betId == bet.id && 
               n.type == NotificationType.checkInReminder &&
               n.scheduledAt.isAfter(bet.windowStart) &&
               n.scheduledAt.isBefore(bet.windowEnd),
      );

      if (hasExistingReminder) {
        return; // Already have a reminder scheduled for this window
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

  /// Create a reward notification
  Future<void> createRewardNotification({
    required String betId,
    required String rewardTitle,
    required String addedByUserId,
    required String participantUserId,
    required String challengeText,
  }) async {
    try {
      print('🔔 [NotificationService] Creating reward notification');
      print('🔔 [NotificationService] Bet ID: $betId');
      print('🔔 [NotificationService] Reward title: $rewardTitle');
      print('🔔 [NotificationService] Added by user: $addedByUserId');
      print('🔔 [NotificationService] Participant user: $participantUserId');
      print('🔔 [NotificationService] Challenge text: $challengeText');
      
      // Don't notify if the user is adding a reward to their own bet
      if (addedByUserId == participantUserId) {
        print('🔔 [NotificationService] Skipping notification - user is adding to their own bet');
        return;
      }

      // Get the user's display name for the notification
      String addedByUserName = 'Someone';
      if (_userRepository != null) {
        try {
          final user = await _userRepository.getUser(addedByUserId);
          if (user != null && user.displayName != null && user.displayName!.isNotEmpty) {
            addedByUserName = user.displayName!;
          }
        } catch (e) {
          print('🔔 [NotificationService] Warning: Failed to get user name: $e');
          // Fall back to "Someone" if we can't get the user name
        }
      }
      
      // Set expiry for ephemeral notifications (7 days from now)
      final now = DateTime.now().toUtc();
      final expiresAt = now.add(const Duration(days: 7));
      
      final notification = AppNotification(
        id: _uuid.v4(),
        userId: participantUserId,
        betId: betId,
        type: NotificationType.rewardAdded,
        status: NotificationStatus.sent, // Send immediately
        title: 'New Reward Added!',
        body: '$addedByUserName added "$rewardTitle" to your bet "$challengeText"',
        scheduledAt: now,
        createdAt: now,
        sentAt: now,
        expiresAt: expiresAt, // Ephemeral notification expires in 7 days
      );

      print('🔔 [NotificationService] Created notification object: ${notification.id}');
      print('🔔 [NotificationService] Notification user ID: ${notification.userId}');
      print('🔔 [NotificationService] Notification title: ${notification.title}');
      print('🔔 [NotificationService] Notification body: ${notification.body}');
      print('🔔 [NotificationService] Notification expires at: ${notification.expiresAt}');

      // Save to repository
      await _repository.createNotification(notification);
      print('🔔 [NotificationService] Notification saved to repository');

      // Show immediate local notification
      await _showImmediateNotification(notification);
      print('🔔 [NotificationService] Local notification shown');
    } catch (e) {
      print('❌ [NotificationService] Error creating reward notification: $e');
      print('❌ [NotificationService] Error stack trace: ${StackTrace.current}');
      throw AppError.state('Failed to create reward notification: $e');
    }
  }

  /// Show an immediate notification (for reward notifications)
  Future<void> _showImmediateNotification(AppNotification notification) async {
    try {
      print('🔔 [NotificationService] Showing immediate notification');
      print('🔔 [NotificationService] Notification ID: ${notification.id}');
      print('🔔 [NotificationService] Title: ${notification.title}');
      print('🔔 [NotificationService] Body: ${notification.body}');
      
      const androidDetails = AndroidNotificationDetails(
        'betpot_rewards',
        'BetPot Rewards',
        channelDescription: 'Notifications when rewards are added to your bets',
        importance: Importance.high,
        priority: Priority.high,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      final notificationId = int.parse(notification.id.hashCode.toString().replaceAll('-', ''));
      print('🔔 [NotificationService] Using notification ID: $notificationId');

      await _localNotifications.show(
        notificationId,
        notification.title,
        notification.body,
        details,
      );
      
      print('🔔 [NotificationService] Local notification show() completed successfully');
    } catch (e) {
      print('❌ [NotificationService] Error showing immediate notification: $e');
      print('❌ [NotificationService] Error details: ${e.toString()}');
      rethrow;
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
    const androidDetails = AndroidNotificationDetails(
      'betpot_reminders',
      'BetPot Reminders',
      channelDescription: 'Reminders for bet check-ins',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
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

  /// Update notification status
  Future<void> updateNotificationStatus(String notificationId, NotificationStatus status) async {
    try {
      await _repository.updateNotificationStatus(notificationId, status);
    } catch (e) {
      throw AppError.state('Failed to update notification status: $e');
    }
  }

  /// Create a notification for rewarder to fulfill a reward
  Future<void> createRewardToFulfillNotification({
    required String betId,
    required String rewardTitle,
    required String rewarderId,
    required String challengeText,
    required String fulfillmentId,
  }) async {
    try {
      print('🔔 [NotificationService] Creating reward to fulfill notification');
      print('🔔 [NotificationService] Bet ID: $betId');
      print('🔔 [NotificationService] Reward title: $rewardTitle');
      print('🔔 [NotificationService] Rewarder ID: $rewarderId');
      print('🔔 [NotificationService] Fulfillment ID: $fulfillmentId');
      
      final notification = AppNotification(
        id: _uuid.v4(),
        userId: rewarderId,
        betId: betId,
        fulfillmentId: fulfillmentId,
        type: NotificationType.rewardToFulfill,
        status: NotificationStatus.sent,
        title: 'Reward to Fulfill!',
        body: 'Time to fulfill your reward "$rewardTitle" for the bet "$challengeText"',
        scheduledAt: DateTime.now().toUtc(),
        createdAt: DateTime.now().toUtc(),
        sentAt: DateTime.now().toUtc(),
      );

      // Save to repository
      await _repository.createNotification(notification);

      // Show immediate local notification
      await _showImmediateNotification(notification);
    } catch (e) {
      print('❌ [NotificationService] Error creating reward to fulfill notification: $e');
      throw AppError.state('Failed to create reward to fulfill notification: $e');
    }
  }

  /// Create a notification for rewarded to confirm a reward
  Future<void> createRewardFulfilledNotification({
    required String betId,
    required String rewardTitle,
    required String rewardedId,
    required String rewarderId,
    required String fulfillmentId,
  }) async {
    try {
      print('🔔 [NotificationService] Creating reward fulfilled notification');
      print('🔔 [NotificationService] Bet ID: $betId');
      print('🔔 [NotificationService] Reward title: $rewardTitle');
      print('🔔 [NotificationService] Rewarded ID: $rewardedId');
      print('🔔 [NotificationService] Rewarder ID: $rewarderId');
      print('🔔 [NotificationService] Fulfillment ID: $fulfillmentId');
      
      // Get the rewarder's display name for the notification
      String rewarderName = 'Someone';
      if (_userRepository != null) {
        try {
          final user = await _userRepository.getUser(rewarderId);
          if (user != null && user.displayName != null && user.displayName!.isNotEmpty) {
            rewarderName = user.displayName!;
          }
        } catch (e) {
          print('🔔 [NotificationService] Warning: Failed to get rewarder name: $e');
          // Fall back to "Someone" if we can't get the user name
        }
      }
      
      final notification = AppNotification(
        id: _uuid.v4(),
        userId: rewardedId,
        betId: betId,
        fulfillmentId: fulfillmentId,
        type: NotificationType.rewardFulfilled,
        status: NotificationStatus.sent,
        title: 'Reward Fulfilled!',
        body: '$rewarderName has fulfilled your reward "$rewardTitle". Tap to confirm receipt!',
        scheduledAt: DateTime.now().toUtc(),
        createdAt: DateTime.now().toUtc(),
        sentAt: DateTime.now().toUtc(),
      );

      // Save to repository
      await _repository.createNotification(notification);

      // Show immediate local notification
      await _showImmediateNotification(notification);
    } catch (e) {
      print('❌ [NotificationService] Error creating reward fulfilled notification: $e');
      throw AppError.state('Failed to create reward fulfilled notification: $e');
    }
  }

  /// Create a karma earned notification (ephemeral)
  Future<void> createKarmaEarnedNotification({
    required String userId,
    required String rewardTitle,
    required String rewarderName,
  }) async {
    try {
      print('🔔 [NotificationService] Creating karma earned notification');
      print('🔔 [NotificationService] User ID: $userId');
      print('🔔 [NotificationService] Reward title: $rewardTitle');
      print('🔔 [NotificationService] Rewarder name: $rewarderName');
      
      // Set expiry for ephemeral notifications (7 days from now)
      final now = DateTime.now().toUtc();
      final expiresAt = now.add(const Duration(days: 7));
      
      final notification = AppNotification(
        id: _uuid.v4(),
        userId: userId,
        betId: '', // Not associated with a specific bet
        type: NotificationType.karmaEarned,
        status: NotificationStatus.sent,
        title: 'Karma Point Earned!',
        body: 'You earned 1 karma point for confirming receipt of "$rewardTitle" from $rewarderName',
        scheduledAt: now,
        createdAt: now,
        sentAt: now,
        expiresAt: expiresAt, // Ephemeral notification expires in 7 days
      );

      print('🔔 [NotificationService] Created karma notification: ${notification.id}');
      print('🔔 [NotificationService] Notification expires at: ${notification.expiresAt}');

      // Save to repository
      await _repository.createNotification(notification);
      print('🔔 [NotificationService] Karma notification saved to repository');

      // Show immediate local notification
      await _showImmediateNotification(notification);
      print('🔔 [NotificationService] Karma notification shown');
    } catch (e) {
      print('❌ [NotificationService] Error creating karma notification: $e');
      // Don't throw - karma notifications are not critical
    }
  }
} 