import 'package:flutter/foundation.dart';
import '../data/notification_state.dart';
import '../services/notification_service.dart';
import '../models/notification.dart';
import '../../bet/models/bet.dart';

/// Provider for notification state management
class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService;
  String _userId; // Make this mutable

  NotificationState _state = const NotificationState();

  NotificationProvider({
    required NotificationService notificationService,
    required String userId,
  }) : _notificationService = notificationService,
       _userId = userId {
    print('🔔 [NotificationProvider] Initializing for user: $userId');
    _loadNotifications();
  }

  /// Current notification state
  NotificationState get state => _state;

  /// Update the user ID and refresh notifications
  /// This is called when the user switches accounts
  Future<void> updateUserId(String newUserId) async {
    if (_userId != newUserId) {
      print('🔔 [NotificationProvider] Updating user ID from $_userId to $newUserId');
      _userId = newUserId;
      await _loadNotifications();
    }
  }

  /// Load notifications for the user
  Future<void> _loadNotifications() async {
    try {
      print('🔔 [NotificationProvider] Loading notifications for user: $_userId');
      _state = _state.copyWith(isLoading: true, error: null);
      notifyListeners();

      final notifications = await _notificationService.getUserNotifications(_userId);
      final unreadCount = await _notificationService.getUnreadCount(_userId);

      print('🔔 [NotificationProvider] Loaded ${notifications.length} notifications, unread count: $unreadCount');

      _state = _state.copyWith(
        notifications: notifications,
        unreadCount: unreadCount,
        isLoading: false,
      );
      notifyListeners();
    } catch (e) {
      print('❌ [NotificationProvider] Error loading notifications: $e');
      _state = _state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      notifyListeners();
    }
  }

  /// Refresh notifications
  Future<void> refresh() async {
    print('🔔 [NotificationProvider] Refreshing notifications for user: $_userId');
    await _loadNotifications();
  }

  /// Dismiss a notification
  Future<void> dismissNotification(String notificationId) async {
    try {
      print('🔔 [NotificationProvider] Dismissing notification: $notificationId');
      
      // First, update local state immediately for better UX
      final updatedNotifications = _state.notifications.where((n) => n.id != notificationId).toList();
      _state = _state.copyWith(
        notifications: updatedNotifications,
        error: null,
      );
      notifyListeners();
      
      // Then, update the backend
      await _notificationService.dismissNotification(notificationId);
      print('🔔 [NotificationProvider] Notification dismissed successfully');
      
      // Update unread count
      final newCount = await _notificationService.getUnreadCount(_userId);
      _state = _state.copyWith(unreadCount: newCount);
      notifyListeners();
      
      print('🔔 [NotificationProvider] Updated notifications count: ${updatedNotifications.length}');
      print('🔔 [NotificationProvider] New unread count: $newCount');
      print('🔔 [NotificationProvider] State updated and listeners notified');
    } catch (e) {
      print('❌ [NotificationProvider] Error dismissing notification: $e');
      
      // Revert local state on error
      await _loadNotifications();
      
      _state = _state.copyWith(error: e.toString());
      notifyListeners();
      
      // Re-throw the error so the UI can handle it
      rethrow;
    }
  }

  /// Dismiss notifications for a bet (called when user checks in)
  Future<void> dismissNotificationsForBet(String betId) async {
    try {
      await _notificationService.dismissNotificationsForBet(betId);
      
      // Update state immediately for better UX
      final updatedNotifications = _state.notifications.where((n) => n.betId != betId).toList();
      final newCount = await _notificationService.getUnreadCount(_userId);
      
      _state = _state.copyWith(
        notifications: updatedNotifications,
        unreadCount: newCount,
        error: null,
      );
      notifyListeners();
    } catch (e) {
      _state = _state.copyWith(error: e.toString());
      notifyListeners();
    }
  }

  /// Schedule a check-in reminder for a bet
  Future<void> scheduleCheckInReminder(Bet bet) async {
    try {
      await _notificationService.scheduleCheckInReminder(bet, _userId);
    } catch (e) {
      _state = _state.copyWith(error: e.toString());
      notifyListeners();
    }
  }

  /// Create a reward notification
  Future<void> createRewardNotification({
    required String betId,
    required String rewardTitle,
    required String addedByUserId,
    required String challengeText,
  }) async {
    try {
      await _notificationService.createRewardNotification(
        betId: betId,
        rewardTitle: rewardTitle,
        addedByUserId: addedByUserId,
        participantUserId: _userId,
        challengeText: challengeText,
      );
      
      // Refresh notifications to show the new one
      await refresh();
    } catch (e) {
      _state = _state.copyWith(error: e.toString());
      notifyListeners();
    }
  }

  /// Clear error state
  void clearError() {
    if (_state.error != null) {
      _state = _state.copyWith(error: null);
      notifyListeners();
    }
  }

  /// Mark notifications as read when user opens the notification drawer
  Future<void> markNotificationsAsRead() async {
    try {
      print('🔔 [NotificationProvider] Marking notifications as read');
      
      // Get all unread notifications
      final unreadNotifications = _state.notifications.where((n) => 
        n.status == NotificationStatus.sent || n.status == NotificationStatus.pending
      ).toList();
      
      if (unreadNotifications.isEmpty) {
        print('🔔 [NotificationProvider] No unread notifications to mark');
        return;
      }
      
      // Mark each notification as read
      for (final notification in unreadNotifications) {
        await _notificationService.updateNotificationStatus(notification.id, NotificationStatus.read);
      }
      
      // Update local state
      final updatedNotifications = _state.notifications.map((n) {
        if (n.status == NotificationStatus.sent || n.status == NotificationStatus.pending) {
          return n.copyWith(status: NotificationStatus.read);
        }
        return n;
      }).toList();
      
      _state = _state.copyWith(
        notifications: updatedNotifications,
        unreadCount: 0, // All notifications are now read
        error: null,
      );
      notifyListeners();
      
      print('🔔 [NotificationProvider] Marked ${unreadNotifications.length} notifications as read');
    } catch (e) {
      print('❌ [NotificationProvider] Error marking notifications as read: $e');
      _state = _state.copyWith(error: e.toString());
      notifyListeners();
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      print('🔔 [NotificationProvider] Marking all notifications as read');
      
      // Get all unread notifications
      final unreadNotifications = _state.notifications.where((n) => 
        n.status == NotificationStatus.sent || n.status == NotificationStatus.pending
      ).toList();
      
      if (unreadNotifications.isEmpty) {
        print('🔔 [NotificationProvider] No unread notifications to mark');
        return;
      }
      
      // Mark each notification as read
      for (final notification in unreadNotifications) {
        await _notificationService.updateNotificationStatus(notification.id, NotificationStatus.read);
      }
      
      // Update local state
      final updatedNotifications = _state.notifications.map((n) {
        if (n.status == NotificationStatus.sent || n.status == NotificationStatus.pending) {
          return n.copyWith(status: NotificationStatus.read);
        }
        return n;
      }).toList();
      
      _state = _state.copyWith(
        notifications: updatedNotifications,
        unreadCount: 0, // All notifications are now read
        error: null,
      );
      notifyListeners();
      
      print('🔔 [NotificationProvider] Marked all notifications as read');
    } catch (e) {
      print('❌ [NotificationProvider] Error marking all notifications as read: $e');
      _state = _state.copyWith(error: e.toString());
      notifyListeners();
    }
  }
} 