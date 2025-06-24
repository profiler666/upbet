import '../models/notification.dart';

/// Interface for notification operations
abstract class NotificationRepository {
  /// Create a new notification
  Future<void> createNotification(AppNotification notification);

  /// Get all notifications for a user
  Future<List<AppNotification>> getUserNotifications(String userId);

  /// Get pending notifications for a user
  Future<List<AppNotification>> getPendingNotifications(String userId);

  /// Get unread notifications for a user
  Future<List<AppNotification>> getUnreadNotifications(String userId);

  /// Update notification status
  Future<void> updateNotificationStatus(String notificationId, NotificationStatus status);

  /// Dismiss a notification
  Future<void> dismissNotification(String notificationId);

  /// Delete a notification
  Future<void> deleteNotification(String notificationId);

  /// Delete all notifications for a bet
  Future<void> deleteNotificationsForBet(String betId);

  /// Delete all notifications for a user
  Future<void> deleteNotificationsForUser(String userId);

  /// Get notification count for a user
  Future<int> getNotificationCount(String userId);
} 