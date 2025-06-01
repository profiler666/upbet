/// Bet status enum
enum BetStatus {
  pending,
  active,
  completed,
  failed
}

/// Extension methods for BetStatus
extension BetStatusExtension on BetStatus {
  /// Convert string to BetStatus
  static BetStatus fromString(String value) {
    return BetStatus.values.firstWhere(
      (e) => e.toString().split('.').last == value,
      orElse: () => BetStatus.pending,
    );
  }

  /// Convert BetStatus to string value
  String toValue() {
    return name;
  }
} 