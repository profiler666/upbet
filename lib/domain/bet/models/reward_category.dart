/// Reward category enum (for bet rewards)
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

/// Extension methods for RewardCategory
extension RewardCategoryExtension on RewardCategory {
  /// Convert string to RewardCategory
  static RewardCategory fromString(String value) {
    return RewardCategory.values.firstWhere(
      (e) => e.toString().split('.').last == value,
      orElse: () => RewardCategory.selfCare,
    );
  }

  /// Convert RewardCategory to string value
  String toValue() {
    return name;
  }
} 