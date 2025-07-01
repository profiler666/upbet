import 'package:betpot/domain/bet/models/reward_category.dart';

/// Wishlist item model for storing user's saved reward ideas
class WishlistItem {
  final String id;
  final String userId;
  final String title;
  final RewardCategory category;
  final DateTime createdAt;

  const WishlistItem({
    required this.id,
    required this.userId,
    required this.title,
    required this.category,
    required this.createdAt,
  });

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() => {
    'id': id,
    'userId': userId,
    'title': title,
    'category': category.name,
    'createdAt': createdAt.toIso8601String(),
  };

  /// Create from Firestore document
  factory WishlistItem.fromFirestore(Map<String, dynamic> data) {
    return WishlistItem(
      id: data['id'] as String,
      userId: data['userId'] as String,
      title: data['title'] as String,
      category: RewardCategory.values.firstWhere(
        (e) => e.name == data['category'],
      ),
      createdAt: DateTime.parse(data['createdAt'] as String),
    );
  }

  /// Create a copy with modified fields
  WishlistItem copyWith({
    String? id,
    String? userId,
    String? title,
    RewardCategory? category,
    DateTime? createdAt,
  }) {
    return WishlistItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WishlistItem &&
        other.id == id &&
        other.userId == userId &&
        other.title == title &&
        other.category == category &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return Object.hash(id, userId, title, category, createdAt);
  }

  @override
  String toString() {
    return 'WishlistItem(id: $id, userId: $userId, title: $title, category: $category, createdAt: $createdAt)';
  }
} 