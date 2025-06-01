import 'package:cloud_firestore/cloud_firestore.dart';

/// Type of user account
enum AccountType {
  /// Guest account (anonymous)
  guest,

  /// Google account
  google,
}

/// Represents a user in the app
class User {
  /// The user's unique ID (from Firebase Auth)
  final String id;

  /// The user's username (unique)
  final String username;

  /// The user's display name
  final String? displayName;

  /// The user's profile photo URL
  final String? photoUrl;

  /// The user's avatar URL (fallback to UI Avatars)
  final String avatarUrl;

  /// The type of account
  final AccountType accountType;

  /// Number of friends the user has
  final int friendCount;

  /// When the user was created
  final DateTime createdAt;

  /// When the user was last active
  final DateTime? lastActive;

  /// When the user was last updated
  final DateTime? updatedAt;

  /// Create a new instance of User
  const User({
    required this.id,
    required this.username,
    required this.avatarUrl,
    required this.accountType,
    required this.friendCount,
    required this.createdAt,
    this.displayName,
    this.photoUrl,
    this.lastActive,
    this.updatedAt,
  });

  /// Create a User from a Firestore document
  factory User.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return User(
      id: doc.id,
      username: data['username'] as String,
      displayName: data['displayName'] as String?,
      photoUrl: data['photoUrl'] as String?,
      avatarUrl: data['avatarUrl'] as String,
      accountType: AccountType.values.firstWhere(
        (e) => e.name == data['accountType'],
        orElse: () => AccountType.guest,
      ),
      friendCount: data['friendCount'] as int? ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastActive: (data['lastActive'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert to Firestore data
  Map<String, dynamic> toFirestore() {
    return {
      'username': username,
      if (displayName != null) 'displayName': displayName,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'avatarUrl': avatarUrl,
      'accountType': accountType.name,
      'friendCount': friendCount,
      'createdAt': Timestamp.fromDate(createdAt),
      if (lastActive != null) 'lastActive': Timestamp.fromDate(lastActive!),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
    };
  }

  /// Create a copy of this User with some fields replaced
  User copyWith({
    String? id,
    String? username,
    String? displayName,
    String? photoUrl,
    String? avatarUrl,
    AccountType? accountType,
    int? friendCount,
    DateTime? createdAt,
    DateTime? lastActive,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      accountType: accountType ?? this.accountType,
      friendCount: friendCount ?? this.friendCount,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          username == other.username &&
          displayName == other.displayName &&
          photoUrl == other.photoUrl &&
          avatarUrl == other.avatarUrl &&
          accountType == other.accountType &&
          friendCount == other.friendCount &&
          createdAt == other.createdAt &&
          lastActive == other.lastActive &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode =>
      id.hashCode ^
      username.hashCode ^
      displayName.hashCode ^
      photoUrl.hashCode ^
      avatarUrl.hashCode ^
      accountType.hashCode ^
      friendCount.hashCode ^
      createdAt.hashCode ^
      lastActive.hashCode ^
      updatedAt.hashCode;
} 