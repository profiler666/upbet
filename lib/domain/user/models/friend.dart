import 'package:cloud_firestore/cloud_firestore.dart';

/// Friend model representing a permanent friendship between two users
class Friend {
  /// Friend ID (document ID in Firestore)
  final String id;

  /// ID of the first user in the friendship
  final String userId1;

  /// ID of the second user in the friendship
  final String userId2;

  /// When the friendship was created
  final DateTime createdAt;

  /// Create a new instance of Friend
  const Friend({
    required this.id,
    required this.userId1,
    required this.userId2,
    required this.createdAt,
  });

  /// Create a Friend from a Firestore document
  factory Friend.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Friend(
      id: doc.id,
      userId1: data['userId1'] as String,
      userId2: data['userId2'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  /// Convert Friend to Firestore data
  Map<String, dynamic> toFirestore() {
    return {
      'userId1': userId1,
      'userId2': userId2,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Create a copy of this Friend with the given fields replaced with new values
  Friend copyWith({
    String? id,
    String? userId1,
    String? userId2,
    DateTime? createdAt,
  }) {
    return Friend(
      id: id ?? this.id,
      userId1: userId1 ?? this.userId1,
      userId2: userId2 ?? this.userId2,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Friend &&
        other.id == id &&
        other.userId1 == userId1 &&
        other.userId2 == userId2 &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      userId1,
      userId2,
      createdAt,
    );
  }
} 