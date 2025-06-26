import 'package:cloud_firestore/cloud_firestore.dart';

/// Status of reward fulfillment
enum FulfillmentStatus {
  /// Reward needs to be fulfilled by the rewarder
  pending,

  /// Reward has been marked as fulfilled by the rewarder
  fulfilled,

  /// Reward has been confirmed as received by the rewarded
  confirmed,

  /// Reward fulfillment was cancelled (bet failed, etc.)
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

  /// When the fulfillment was created (when bet was completed)
  final DateTime createdAt;

  /// When the reward was marked as fulfilled by the rewarder
  final DateTime? fulfilledAt;

  /// When the reward was confirmed as received by the rewarded
  final DateTime? confirmedAt;

  /// When the fulfillment was cancelled (if applicable)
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
      betId: data['betId'] as String,
      rewardId: data['rewardId'] as String,
      rewarderId: data['rewarderId'] as String,
      rewardedId: data['rewardedId'] as String,
      rewardTitle: data['rewardTitle'] as String,
      status: FulfillmentStatus.values.firstWhere(
        (e) => e.name == data['status'],
      ),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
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
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      if (fulfilledAt != null) 'fulfilledAt': Timestamp.fromDate(fulfilledAt!),
      if (confirmedAt != null) 'confirmedAt': Timestamp.fromDate(confirmedAt!),
      if (cancelledAt != null) 'cancelledAt': Timestamp.fromDate(cancelledAt!),
    };
  }

  /// Create a copy of this RewardFulfillment with some fields replaced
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

  /// Check if the fulfillment is in a final state (confirmed or cancelled)
  bool get isFinalized => status == FulfillmentStatus.confirmed || 
                         status == FulfillmentStatus.cancelled;

  /// Check if the rewarder can still fulfill this reward
  bool get canBeFulfilled => status == FulfillmentStatus.pending;

  /// Check if the rewarded can confirm this reward
  bool get canBeConfirmed => status == FulfillmentStatus.fulfilled;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RewardFulfillment &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          betId == other.betId &&
          rewardId == other.rewardId &&
          rewarderId == other.rewarderId &&
          rewardedId == other.rewardedId &&
          rewardTitle == other.rewardTitle &&
          status == other.status &&
          createdAt == other.createdAt &&
          fulfilledAt == other.fulfilledAt &&
          confirmedAt == other.confirmedAt &&
          cancelledAt == other.cancelledAt;

  @override
  int get hashCode =>
      id.hashCode ^
      betId.hashCode ^
      rewardId.hashCode ^
      rewarderId.hashCode ^
      rewardedId.hashCode ^
      rewardTitle.hashCode ^
      status.hashCode ^
      createdAt.hashCode ^
      fulfilledAt.hashCode ^
      confirmedAt.hashCode ^
      cancelledAt.hashCode;
} 