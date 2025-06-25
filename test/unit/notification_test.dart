import 'package:flutter_test/flutter_test.dart';
import 'package:betpot/domain/notification/models/notification.dart';
import 'package:betpot/domain/notification/data/notification_state.dart';

void main() {
  group('Notification System Tests', () {
    test('AppNotification model creation and serialization', () {
      final now = DateTime.now();
      final notification = AppNotification(
        id: 'test_id',
        userId: 'user_123',
        betId: 'bet_456',
        type: NotificationType.checkInReminder,
        status: NotificationStatus.pending,
        title: 'Test Reminder',
        body: 'Your bet is due soon!',
        scheduledAt: now,
        createdAt: now,
      );

      expect(notification.id, 'test_id');
      expect(notification.userId, 'user_123');
      expect(notification.betId, 'bet_456');
      expect(notification.type, NotificationType.checkInReminder);
      expect(notification.status, NotificationStatus.pending);
      expect(notification.title, 'Test Reminder');
      expect(notification.body, 'Your bet is due soon!');
    });

    test('NotificationState copyWith functionality', () {
      const initialState = NotificationState();
      
      final updatedState = initialState.copyWith(
        unreadCount: 5,
        isLoading: true,
      );

      expect(updatedState.unreadCount, 5);
      expect(updatedState.isLoading, true);
      expect(updatedState.notifications, isEmpty);
      expect(updatedState.error, isNull);
    });

    test('NotificationType enum values', () {
      expect(NotificationType.values.length, 2);
      expect(NotificationType.checkInReminder, isA<NotificationType>());
      expect(NotificationType.rewardAdded, isA<NotificationType>());
    });

    test('NotificationStatus enum values', () {
      expect(NotificationStatus.values.length, 3);
      expect(NotificationStatus.pending, isA<NotificationStatus>());
      expect(NotificationStatus.sent, isA<NotificationStatus>());
      expect(NotificationStatus.dismissed, isA<NotificationStatus>());
    });
  });
} 