/// Bet visibility enum
enum BetVisibility {
  /// Public bet (visible to all)
  public,

  /// Private bet (visible only to creator/participant)
  private,
}

/// Extension methods for BetVisibility
extension BetVisibilityExtension on BetVisibility {
  /// Convert string to BetVisibility
  static BetVisibility fromString(String value) {
    return BetVisibility.values.firstWhere(
      (e) => e.toString().split('.').last == value,
      orElse: () => BetVisibility.private,
    );
  }

  /// Convert BetVisibility to string value
  String toValue() {
    return name;
  }
} 