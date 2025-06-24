import '../models/notification.dart';

/// State for notification management
class NotificationState {
  /// List of notifications
  final List<AppNotification> notifications;

  /// Number of unread notifications
  final int unreadCount;

  /// Whether notifications are loading
  final bool isLoading;

  /// Error message if any
  final String? error;

  /// Create a new instance of NotificationState
  const NotificationState({
    this.notifications = const [],
    this.unreadCount = 0,
    this.isLoading = false,
    this.error,
  });

  /// Create a copy with updated fields
  NotificationState copyWith({
    List<AppNotification>? notifications,
    int? unreadCount,
    bool? isLoading,
    String? error,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  /// Create loading state
  factory NotificationState.loading() {
    return const NotificationState(isLoading: true);
  }

  /// Create error state
  factory NotificationState.error(String message) {
    return NotificationState(error: message);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotificationState &&
        other.notifications == notifications &&
        other.unreadCount == unreadCount &&
        other.isLoading == isLoading &&
        other.error == error;
  }

  @override
  int get hashCode {
    return Object.hash(notifications, unreadCount, isLoading, error);
  }
} 