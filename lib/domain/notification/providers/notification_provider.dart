import 'package:flutter/foundation.dart';
import '../data/notification_state.dart';
import '../services/notification_service.dart';
import '../../bet/models/bet.dart';

/// Provider for notification state management
class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService;
  final String _userId;

  NotificationState _state = const NotificationState();

  NotificationProvider({
    required NotificationService notificationService,
    required String userId,
  }) : _notificationService = notificationService,
       _userId = userId {
    _loadNotifications();
  }

  /// Current notification state
  NotificationState get state => _state;

  /// Load notifications for the user
  Future<void> _loadNotifications() async {
    try {
      _state = _state.copyWith(isLoading: true, error: null);
      notifyListeners();

      final notifications = await _notificationService.getUserNotifications(_userId);
      final unreadCount = await _notificationService.getUnreadCount(_userId);

      _state = _state.copyWith(
        notifications: notifications,
        unreadCount: unreadCount,
        isLoading: false,
      );
      notifyListeners();
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      notifyListeners();
    }
  }

  /// Refresh notifications
  Future<void> refresh() async {
    await _loadNotifications();
  }

  /// Dismiss a notification
  Future<void> dismissNotification(String notificationId) async {
    try {
      await _notificationService.dismissNotification(notificationId);
      
      // Update state immediately for better UX
      final updatedNotifications = _state.notifications.where((n) => n.id != notificationId).toList();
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
} 