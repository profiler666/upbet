/// Bet category enum
enum BetCategory {
  routine,
  nutrition,
  wellness,
  finances,
  creativity
}

/// Extension methods for BetCategory
extension BetCategoryExtension on BetCategory {
  /// Convert string to BetCategory
  static BetCategory fromString(String value) {
    return BetCategory.values.firstWhere(
      (e) => e.toString().split('.').last == value,
      orElse: () => BetCategory.routine,
    );
  }

  /// Convert BetCategory to string value
  String toValue() {
    return name;
  }
} 