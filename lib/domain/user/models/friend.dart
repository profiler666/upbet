import 'package:cloud_firestore/cloud_firestore.dart';
import 'user.dart';

/// Friend status
enum FriendStatus {
  /// Friend request sent
  pending,

  /// Friend request accepted
  accepted,

  /// Friend request rejected
  rejected,
}

/// Friend model representing a friendship between two users
class Friend {
  /// Friend ID (document ID in Firestore)
  final String id;

  /// ID of the user who sent the request
  final String requesterId;

  /// ID of the user who received the request
  final String addresseeId;

  /// Current status of the friendship
  final FriendStatus status;

  /// When the friend request was created
  final DateTime createdAt;

  /// When the friend request was last updated
  final DateTime updatedAt;

  /// Create a new instance of Friend
  const Friend({
    required this.id,
    required this.requesterId,
    required this.addresseeId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create a Friend from a Firestore document
  factory Friend.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Friend(
      id: doc.id,
      requesterId: data['requesterId'] as String,
      addresseeId: data['addresseeId'] as String,
      status: FriendStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => FriendStatus.pending,
      ),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  /// Convert Friend to Firestore data
  Map<String, dynamic> toFirestore() {
    return {
      'requesterId': requesterId,
      'addresseeId': addresseeId,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Create a copy of this Friend with the given fields replaced with new values
  Friend copyWith({
    String? id,
    String? requesterId,
    String? addresseeId,
    FriendStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Friend(
      id: id ?? this.id,
      requesterId: requesterId ?? this.requesterId,
      addresseeId: addresseeId ?? this.addresseeId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Friend &&
        other.id == id &&
        other.requesterId == requesterId &&
        other.addresseeId == addresseeId &&
        other.status == status &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      requesterId,
      addresseeId,
      status,
      createdAt,
      updatedAt,
    );
  }
} 