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

  /// The user's username (unique, required)
  final String username;

  /// The user's display name (optional)
  final String? displayName;

  /// The user's profile photo URL (optional)
  final String? photoUrl;

  /// The user's avatar URL (required, fallback to UI Avatars)
  final String avatarUrl;

  /// The type of account (required)
  final AccountType accountType;

  /// Number of friends the user has (default: 0)
  final int friendCount;

  /// Karma points earned from fulfilled rewards (default: 0, max: 9999)
  final int karmaPoints;

  /// When the user was created (required)
  final DateTime createdAt;

  /// When the user was last active (optional)
  final DateTime? lastActive;

  /// When the user was last updated (optional)
  final DateTime? updatedAt;

  /// FCM token for push notifications (optional)
  final String? fcmToken;

  /// User's location for feed filtering (default: "world")
  /// Used for future location-based feed filtering
  final String location;

  /// Create a new instance of User
  const User({
    required this.id,
    required this.username,
    required this.avatarUrl,
    required this.accountType,
    required this.friendCount,
    required this.karmaPoints,
    required this.createdAt,
    this.displayName,
    this.photoUrl,
    this.lastActive,
    this.updatedAt,
    this.fcmToken,
    this.location = 'world',
  });

  /// Create a User from a Firestore document with robust fallbacks
  factory User.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    
    // Generate a fallback username if missing
    String getUsername() {
      final storedUsername = data['username'] as String?;
      if (storedUsername != null && storedUsername.isNotEmpty) {
        return storedUsername;
      }
      // Generate username from ID
      return 'user_${doc.id.substring(0, 8)}';
    }

    // Generate a fallback avatar URL if missing
    String getAvatarUrl() {
      final storedAvatarUrl = data['avatarUrl'] as String?;
      if (storedAvatarUrl != null && storedAvatarUrl.isNotEmpty) {
        return storedAvatarUrl;
      }
      // Use UI Avatars as fallback
      final displayName = data['displayName'] as String? ?? 'User';
      return 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(displayName)}&background=random';
    }

    // Determine account type with fallback
    AccountType getAccountType() {
      final accountTypeStr = data['accountType'] as String?;
      if (accountTypeStr != null) {
        try {
          return AccountType.values.firstWhere((e) => e.name == accountTypeStr);
        } catch (e) {
          // Fallback to guest if invalid
          return AccountType.guest;
        }
      }
      return AccountType.guest;
    }

    // Get creation date with fallback
    DateTime getCreatedAt() {
      final timestamp = data['createdAt'] as Timestamp?;
      if (timestamp != null) {
        return timestamp.toDate();
      }
      // Fallback to current time if missing
      return DateTime.now();
    }

    return User(
      id: doc.id,
      username: getUsername(),
      displayName: data['displayName'] as String?,
      photoUrl: data['photoUrl'] as String?,
      avatarUrl: getAvatarUrl(),
      accountType: getAccountType(),
      friendCount: data['friendCount'] as int? ?? 0,
      karmaPoints: data['karmaPoints'] as int? ?? 0,
      createdAt: getCreatedAt(),
      lastActive: (data['lastActive'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      fcmToken: data['fcmToken'] as String?,
      location: data['location'] as String? ?? 'world',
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
      'karmaPoints': karmaPoints,
      'createdAt': Timestamp.fromDate(createdAt),
      if (lastActive != null) 'lastActive': Timestamp.fromDate(lastActive!),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
      if (fcmToken != null) 'fcmToken': fcmToken,
      'location': location,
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
    int? karmaPoints,
    DateTime? createdAt,
    DateTime? lastActive,
    DateTime? updatedAt,
    String? fcmToken,
    String? location,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      accountType: accountType ?? this.accountType,
      friendCount: friendCount ?? this.friendCount,
      karmaPoints: karmaPoints ?? this.karmaPoints,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
      updatedAt: updatedAt ?? this.updatedAt,
      fcmToken: fcmToken ?? this.fcmToken,
      location: location ?? this.location,
    );
  }

  /// Validate that this user has all required fields
  bool get isValid {
    return id.isNotEmpty && 
           username.isNotEmpty && 
           avatarUrl.isNotEmpty &&
           createdAt.isBefore(DateTime.now().add(const Duration(days: 1)));
  }

  /// Get a user-friendly display name
  String get displayNameOrUsername => displayName ?? username;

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
          karmaPoints == other.karmaPoints &&
          createdAt == other.createdAt &&
          lastActive == other.lastActive &&
          updatedAt == other.updatedAt &&
          fcmToken == other.fcmToken &&
          location == other.location;

  @override
  int get hashCode =>
      id.hashCode ^
      username.hashCode ^
      displayName.hashCode ^
      photoUrl.hashCode ^
      avatarUrl.hashCode ^
      accountType.hashCode ^
      friendCount.hashCode ^
      karmaPoints.hashCode ^
      createdAt.hashCode ^
      lastActive.hashCode ^
      updatedAt.hashCode ^
      fcmToken.hashCode ^
      location.hashCode;
} 