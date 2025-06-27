import 'package:cloud_firestore/cloud_firestore.dart';

/// Status of reward fulfillment
enum FulfillmentStatus {
  /// Reward needs to be fulfilled by rewarder
  pending,

  /// Reward has been marked as fulfilled by rewarder
  fulfilled,

  /// Reward has been confirmed as received by rewarded
  confirmed,

  /// Reward fulfillment was cancelled (bet failed)
  cancelled,
}

/// Represents a reward fulfillment process
class RewardFulfillment {
  /// Unique identifier
  final String id;

  /// ID of the bet this fulfillment is for
  final String betId;

  /// ID of the reward being fulfilled
  final String rewardId;

  /// ID of the user who added the reward (rewarder)
  final String rewarderId;

  /// ID of the user who should receive the reward (rewarded)
  final String rewardedId;

  /// Title of the reward
  final String rewardTitle;

  /// Current status of the fulfillment
  final FulfillmentStatus status;

  /// When the fulfillment was created
  final DateTime createdAt;

  /// When the reward was marked as fulfilled by rewarder
  final DateTime? fulfilledAt;

  /// When the reward was confirmed as received by rewarded
  final DateTime? confirmedAt;

  /// When the fulfillment was cancelled (bet failed)
  final DateTime? cancelledAt;

  /// Create a new instance of RewardFulfillment
  const RewardFulfillment({
    required this.id,
    required this.betId,
    required this.rewardId,
    required this.rewarderId,
    required this.rewardedId,
    required this.rewardTitle,
    required this.status,
    required this.createdAt,
    this.fulfilledAt,
    this.confirmedAt,
    this.cancelledAt,
  });

  /// Create a RewardFulfillment from a Firestore document
  factory RewardFulfillment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RewardFulfillment(
      id: doc.id,
      betId: data['betId'] as String? ?? '',
      rewardId: data['rewardId'] as String? ?? '',
      rewarderId: data['rewarderId'] as String? ?? '',
      rewardedId: data['rewardedId'] as String? ?? '',
      rewardTitle: data['rewardTitle'] as String? ?? '',
      status: FulfillmentStatus.values.firstWhere(
        (e) => e.toString().split('.').last == data['status'],
        orElse: () => FulfillmentStatus.pending,
      ),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      fulfilledAt: (data['fulfilledAt'] as Timestamp?)?.toDate(),
      confirmedAt: (data['confirmedAt'] as Timestamp?)?.toDate(),
      cancelledAt: (data['cancelledAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert to Firestore data
  Map<String, dynamic> toFirestore() {
    return {
      'betId': betId,
      'rewardId': rewardId,
      'rewarderId': rewarderId,
      'rewardedId': rewardedId,
      'rewardTitle': rewardTitle,
      'status': status.toString().split('.').last,
      'createdAt': Timestamp.fromDate(createdAt),
      'fulfilledAt': fulfilledAt != null ? Timestamp.fromDate(fulfilledAt!) : null,
      'confirmedAt': confirmedAt != null ? Timestamp.fromDate(confirmedAt!) : null,
      'cancelledAt': cancelledAt != null ? Timestamp.fromDate(cancelledAt!) : null,
    };
  }

  /// Create a copy of this fulfillment with some fields replaced
  RewardFulfillment copyWith({
    String? id,
    String? betId,
    String? rewardId,
    String? rewarderId,
    String? rewardedId,
    String? rewardTitle,
    FulfillmentStatus? status,
    DateTime? createdAt,
    DateTime? fulfilledAt,
    DateTime? confirmedAt,
    DateTime? cancelledAt,
  }) {
    return RewardFulfillment(
      id: id ?? this.id,
      betId: betId ?? this.betId,
      rewardId: rewardId ?? this.rewardId,
      rewarderId: rewarderId ?? this.rewarderId,
      rewardedId: rewardedId ?? this.rewardedId,
      rewardTitle: rewardTitle ?? this.rewardTitle,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      fulfilledAt: fulfilledAt ?? this.fulfilledAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
    );
  }

  /// Check if this fulfillment is completed (confirmed)
  bool get isCompleted => status == FulfillmentStatus.confirmed;

  /// Check if this fulfillment is cancelled
  bool get isCancelled => status == FulfillmentStatus.cancelled;

  /// Check if the rewarder can earn karma from this fulfillment
  bool get canEarnKarma => 
      isCompleted && 
      rewarderId != rewardedId; // Rewarder cannot earn karma from their own rewards

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RewardFulfillment && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
} 