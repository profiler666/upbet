import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification.dart';
import 'notification_repository.dart';
import '../../../core/utils/error_handling.dart';

/// Firestore implementation of NotificationRepository
class FirestoreNotificationRepository implements NotificationRepository {
  final FirebaseFirestore _firestore;

  FirestoreNotificationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection('notifications');

  @override
  Future<void> createNotification(AppNotification notification) async {
    try {
      await _notifications.doc(notification.id).set(notification.toFirestore());
    } catch (e) {
      throw AppError.network('Failed to create notification: $e');
    }
  }

  @override
  Future<List<AppNotification>> getUserNotifications(String userId) async {
    try {
      final snapshot = await _notifications
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      final notifications = snapshot.docs
          .map((doc) => AppNotification.fromFirestore(doc))
          .toList();

      // Filter out expired notifications
      final now = DateTime.now();
      final validNotifications = notifications.where((notification) {
        if (notification.expiresAt == null) return true;
        return now.isBefore(notification.expiresAt!);
      }).toList();

      // If we filtered out expired notifications, mark them as expired in the database
      final expiredNotifications = notifications.where((notification) {
        if (notification.expiresAt == null) return false;
        return now.isAfter(notification.expiresAt!);
      }).toList();

      if (expiredNotifications.isNotEmpty) {
        await _markNotificationsAsExpired(expiredNotifications.map((n) => n.id).toList());
      }

      return validNotifications;
    } catch (e) {
      throw AppError.network('Failed to get user notifications: $e');
    }
  }

  /// Mark notifications as expired
  Future<void> _markNotificationsAsExpired(List<String> notificationIds) async {
    try {
      final batch = _firestore.batch();
      for (final id in notificationIds) {
        // Permanently delete expired notifications for better scalability
        batch.delete(_notifications.doc(id));
      }
      await batch.commit();
    } catch (e) {
      // Don't throw - this is cleanup, not critical
      print('Warning: Failed to delete expired notifications: $e');
    }
  }

  /// Clean up expired notifications (called periodically)
  Future<void> cleanupExpiredNotifications() async {
    try {
      final now = DateTime.now();
      final snapshot = await _notifications
          .where('expiresAt', isLessThan: now)
          .where('status', whereIn: [
            NotificationStatus.sent.toString().split('.').last,
            NotificationStatus.read.toString().split('.').last,
          ])
          .get();

      if (snapshot.docs.isNotEmpty) {
        final batch = _firestore.batch();
        for (final doc in snapshot.docs) {
          // Permanently delete expired notifications for better scalability
          batch.delete(doc.reference);
        }
        await batch.commit();
        print('Cleaned up ${snapshot.docs.length} expired notifications');
      }
    } catch (e) {
      print('Warning: Failed to cleanup expired notifications: $e');
    }
  }

  @override
  Future<List<AppNotification>> getPendingNotifications(String userId) async {
    try {
      final snapshot = await _notifications
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: NotificationStatus.pending.toString().split('.').last)
          .orderBy('scheduledAt', descending: false)
          .get();

      return snapshot.docs
          .map((doc) => AppNotification.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw AppError.network('Failed to get pending notifications: $e');
    }
  }

  @override
  Future<List<AppNotification>> getUnreadNotifications(String userId) async {
    try {
      final snapshot = await _notifications
          .where('userId', isEqualTo: userId)
          .where('status', whereIn: [
            NotificationStatus.sent.toString().split('.').last,
            NotificationStatus.pending.toString().split('.').last,
          ])
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => AppNotification.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw AppError.network('Failed to get unread notifications: $e');
    }
  }

  @override
  Future<void> updateNotificationStatus(String notificationId, NotificationStatus status) async {
    try {
      final updateData = <String, dynamic>{
        'status': status.toString().split('.').last,
      };

      if (status == NotificationStatus.sent) {
        updateData['sentAt'] = FieldValue.serverTimestamp();
      } else if (status == NotificationStatus.dismissed) {
        updateData['dismissedAt'] = FieldValue.serverTimestamp();
      }

      await _notifications.doc(notificationId).update(updateData);
    } catch (e) {
      throw AppError.network('Failed to update notification status: $e');
    }
  }

  @override
  Future<void> dismissNotification(String notificationId) async {
    try {
      // Permanently delete the notification for better scalability
      await _notifications.doc(notificationId).delete();
    } catch (e) {
      throw AppError.network('Failed to delete notification: $e');
    }
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _notifications.doc(notificationId).delete();
    } catch (e) {
      throw AppError.network('Failed to delete notification: $e');
    }
  }

  @override
  Future<void> deleteNotificationsForBet(String betId) async {
    try {
      final snapshot = await _notifications
          .where('betId', isEqualTo: betId)
          .get();

      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw AppError.network('Failed to delete notifications for bet: $e');
    }
  }

  @override
  Future<void> deleteNotificationsForUser(String userId) async {
    try {
      final snapshot = await _notifications
          .where('userId', isEqualTo: userId)
          .get();

      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw AppError.network('Failed to delete notifications for user: $e');
    }
  }

  @override
  Future<int> getNotificationCount(String userId) async {
    try {
      final snapshot = await _notifications
          .where('userId', isEqualTo: userId)
          .where('status', whereIn: [
            NotificationStatus.sent.toString().split('.').last,
            NotificationStatus.pending.toString().split('.').last,
          ])
          .count()
          .get();

      return snapshot.count ?? 0;
    } catch (e) {
      throw AppError.network('Failed to get notification count: $e');
    }
  }
} 