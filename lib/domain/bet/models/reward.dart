import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/validation.dart';
import '../../../core/utils/error_handling.dart';
import 'reward_category.dart' as rc;

/// Reward category enum
enum RewardCategory {
  /// Self-care rewards
  selfCare,

  /// Adventure rewards
  adventure,

  /// Experience rewards
  experience,

  /// Lifestyle rewards
  lifestyle,

  /// Celebration rewards
  celebration,

  /// Cash rewards (not supported in v1.0)
  cash,
}

/// Represents a reward in a bet
class Reward {
  /// Unique identifier
  final String id;

  /// ID of the bet this reward belongs to
  final String betId;

  /// ID of the user who created this reward
  final String userId;

  /// Title of the reward
  final String title;

  /// Detailed description of the reward
  final String description;

  /// Category of the reward
  final rc.RewardCategory category;

  /// When the reward was created
  final DateTime createdAt;

  /// Create a new reward
  const Reward({
    required this.id,
    required this.betId,
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    required this.createdAt,
  });

  /// Create a copy of this reward with some fields replaced
  Reward copyWith({
    String? id,
    String? betId,
    String? userId,
    String? title,
    String? description,
    rc.RewardCategory? category,
    DateTime? createdAt,
  }) {
    return Reward(
      id: id ?? this.id,
      betId: betId ?? this.betId,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Convert to Firestore data
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'betId': betId,
      'userId': userId,
      'title': title,
      'description': description,
      'category': category.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Create from Firestore data
  static Reward fromFirestore(Map<String, dynamic> data) {
    return Reward(
      id: data['id'] as String,
      betId: data['betId'] as String,
      userId: data['userId'] as String,
      title: data['title'] as String,
      description: data['description'] as String,
      category: rc.RewardCategory.values.firstWhere(
        (e) => e.name == data['category'],
      ),
      createdAt: DateTime.parse(data['createdAt'] as String),
    );
  }

  /// Validate reward inputs
  static void validate({
    required String title,
    required rc.RewardCategory category,
  }) {
    // Validate title
    Validation.throwIfInvalid(
      Validation.validateRewardTitle(title)
    );

    // Validate category
    if (category == rc.RewardCategory.cash) {
      throw AppError(
        message: 'Cash rewards are not supported in v1.0',
        type: ErrorType.validation,
      );
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Reward &&
        other.id == id &&
        other.betId == betId &&
        other.userId == userId &&
        other.title == title &&
        other.description == description &&
        other.category == category &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      betId,
      userId,
      title,
      description,
      category,
      createdAt,
    );
  }
} 