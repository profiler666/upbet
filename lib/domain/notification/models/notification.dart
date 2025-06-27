import 'package:cloud_firestore/cloud_firestore.dart';

/// Type of notification
enum NotificationType {
  /// Check-in reminder
  checkInReminder,
  
  /// Reward added by another user (ephemeral)
  rewardAdded,

  /// Reward needs to be fulfilled by the rewarder
  rewardToFulfill,

  /// Reward has been fulfilled and needs confirmation by the rewarded
  rewardFulfilled,

  /// Karma point earned (ephemeral)
  karmaEarned,
}

/// Status of notification
enum NotificationStatus {
  /// Notification is pending (not sent yet)
  pending,

  /// Notification has been sent but not read
  sent,

  /// Notification has been read by the user
  read,

  /// Notification has been dismissed
  dismissed,

  /// Notification has expired (ephemeral notifications only)
  expired,
}

/// Represents a notification in the app
class AppNotification {
  /// Unique identifier
  final String id;

  /// ID of the user who should receive the notification
  final String userId;

  /// ID of the bet this notification is about
  final String betId;

  /// Optional: ID of the reward fulfillment this notification is about
  final String? fulfillmentId;

  /// Type of notification
  final NotificationType type;

  /// Current status of the notification
  final NotificationStatus status;

  /// Title of the notification
  final String title;

  /// Body text of the notification
  final String body;

  /// When the notification should be sent
  final DateTime scheduledAt;

  /// When the notification was created
  final DateTime createdAt;

  /// When the notification was sent (if sent)
  final DateTime? sentAt;

  /// When the notification was dismissed (if dismissed)
  final DateTime? dismissedAt;

  /// When the notification expires (for ephemeral notifications)
  final DateTime? expiresAt;

  /// Create a new instance of AppNotification
  const AppNotification({
    required this.id,
    required this.userId,
    required this.betId,
    this.fulfillmentId,
    required this.type,
    required this.status,
    required this.title,
    required this.body,
    required this.scheduledAt,
    required this.createdAt,
    this.sentAt,
    this.dismissedAt,
    this.expiresAt,
  });

  /// Check if this notification is ephemeral (can be dismissed)
  bool get isEphemeral {
    return type == NotificationType.rewardAdded || 
           type == NotificationType.karmaEarned ||
           type == NotificationType.checkInReminder;
  }

  /// Check if this notification requires confirmation
  bool get requiresConfirmation {
    return type == NotificationType.rewardToFulfill || 
           type == NotificationType.rewardFulfilled;
  }

  /// Check if this notification has expired
  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  /// Create an AppNotification from a Firestore document
  factory AppNotification.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppNotification(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      betId: data['betId'] as String? ?? '',
      fulfillmentId: data['fulfillmentId'] as String?,
      type: NotificationType.values.firstWhere(
        (e) => e.toString().split('.').last == data['type'],
        orElse: () => NotificationType.checkInReminder,
      ),
      status: NotificationStatus.values.firstWhere(
        (e) => e.toString().split('.').last == data['status'],
        orElse: () => NotificationStatus.pending,
      ),
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      scheduledAt: (data['scheduledAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      sentAt: (data['sentAt'] as Timestamp?)?.toDate(),
      dismissedAt: (data['dismissedAt'] as Timestamp?)?.toDate(),
      expiresAt: (data['expiresAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert to Firestore data
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'betId': betId,
      if (fulfillmentId != null) 'fulfillmentId': fulfillmentId,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'title': title,
      'body': body,
      'scheduledAt': Timestamp.fromDate(scheduledAt),
      'createdAt': Timestamp.fromDate(createdAt),
      'sentAt': sentAt != null ? Timestamp.fromDate(sentAt!) : null,
      'dismissedAt': dismissedAt != null ? Timestamp.fromDate(dismissedAt!) : null,
      'expiresAt': expiresAt != null ? Timestamp.fromDate(expiresAt!) : null,
    };
  }

  /// Create a copy of this notification with some fields replaced
  AppNotification copyWith({
    String? id,
    String? userId,
    String? betId,
    String? fulfillmentId,
    NotificationType? type,
    NotificationStatus? status,
    String? title,
    String? body,
    DateTime? scheduledAt,
    DateTime? createdAt,
    DateTime? sentAt,
    DateTime? dismissedAt,
    DateTime? expiresAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      betId: betId ?? this.betId,
      fulfillmentId: fulfillmentId ?? this.fulfillmentId,
      type: type ?? this.type,
      status: status ?? this.status,
      title: title ?? this.title,
      body: body ?? this.body,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      createdAt: createdAt ?? this.createdAt,
      sentAt: sentAt ?? this.sentAt,
      dismissedAt: dismissedAt ?? this.dismissedAt,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppNotification && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'AppNotification(id: $id, type: $type, status: $status, title: $title)';
  }
} 