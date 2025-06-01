/// Reward category enum
enum RewardCategory {
  selfCare,
  adventure,
  experience,
  lifestyle,
  celebration,
  cash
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