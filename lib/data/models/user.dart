import 'package:upbet/core/enums/app_enums.dart';

/// User model for Upbet app
class User {
  final String id;
  final String username;
  final String? email;
  final String? avatarUrl;
  final int karmaPoints;
  final DateTime createdAt;
  final DateTime updatedAt;

  const User({
    required this.id,
    required this.username,
    this.email,
    this.avatarUrl,
    this.karmaPoints = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create User from Firestore document
  factory User.fromFirestore(Map<String, dynamic> data) {
    return User(
      id: data['id'] ?? '',
      username: data['username'] ?? '',
      email: data['email'],
      avatarUrl: data['avatar_url'],
      karmaPoints: data['karma_points'] ?? 0,
      createdAt: DateTime.parse(data['created_at']),
      updatedAt: DateTime.parse(data['updated_at']),
    );
  }

  /// Convert User to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'avatar_url': avatarUrl,
      'karma_points': karmaPoints,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Create a copy of User with updated fields
  User copyWith({
    String? id,
    String? username,
    String? email,
    String? avatarUrl,
    int? karmaPoints,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      karmaPoints: karmaPoints ?? this.karmaPoints,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'User(id: $id, username: $username, karmaPoints: $karmaPoints)';
  }
} 