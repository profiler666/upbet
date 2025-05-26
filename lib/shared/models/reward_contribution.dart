import 'package:cloud_firestore/cloud_firestore.dart';

/// Model for reward contributions in a bet pot
class RewardContribution {
  final String id;
  final String betPotId;
  final String userId;
  final String type; // 'monetary' or 'nonMonetary'
  final dynamic value; // double for monetary, String for nonMonetary
  final int quantity;
  final DateTime timestamp;

  const RewardContribution({
    required this.id,
    required this.betPotId,
    required this.userId,
    required this.type,
    required this.value,
    required this.quantity,
    required this.timestamp,
  });

  /// Creates a copy of this contribution with the given fields replaced with new values
  RewardContribution copyWith({
    String? id,
    String? betPotId,
    String? userId,
    String? type,
    dynamic value,
    int? quantity,
    DateTime? timestamp,
  }) {
    return RewardContribution(
      id: id ?? this.id,
      betPotId: betPotId ?? this.betPotId,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      value: value ?? this.value,
      quantity: quantity ?? this.quantity,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  /// Converts this contribution to a Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'betPotId': betPotId,
      'userId': userId,
      'type': type,
      'value': value,
      'quantity': quantity,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  /// Creates a contribution from a Firestore document
  factory RewardContribution.fromFirestore(Map<String, dynamic> doc) {
    return RewardContribution(
      id: doc['id'] as String,
      betPotId: doc['betPotId'] as String,
      userId: doc['userId'] as String,
      type: doc['type'] as String,
      value: doc['value'],
      quantity: doc['quantity'] as int,
      timestamp: (doc['timestamp'] as Timestamp).toDate(),
    );
  }

  /// Creates a new monetary contribution
  factory RewardContribution.monetary({
    required String betPotId,
    required String userId,
    required double value,
  }) {
    return RewardContribution(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      betPotId: betPotId,
      userId: userId,
      type: 'monetary',
      value: value,
      quantity: 1,
      timestamp: DateTime.now(),
    );
  }

  /// Creates a new non-monetary contribution
  factory RewardContribution.nonMonetary({
    required String betPotId,
    required String userId,
    required String value,
    required int quantity,
  }) {
    return RewardContribution(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      betPotId: betPotId,
      userId: userId,
      type: 'nonMonetary',
      value: value,
      quantity: quantity,
      timestamp: DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RewardContribution &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          betPotId == other.betPotId &&
          userId == other.userId &&
          type == other.type &&
          value == other.value &&
          quantity == other.quantity &&
          timestamp == other.timestamp;

  @override
  int get hashCode =>
      id.hashCode ^
      betPotId.hashCode ^
      userId.hashCode ^
      type.hashCode ^
      value.hashCode ^
      quantity.hashCode ^
      timestamp.hashCode;
} 