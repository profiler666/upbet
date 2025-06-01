/// Bet frequency enum
enum BetFrequency {
  daily,
  weekly
}

/// Extension methods for BetFrequency
extension BetFrequencyExtension on BetFrequency {
  /// Convert string to BetFrequency
  static BetFrequency fromString(String value) {
    return BetFrequency.values.firstWhere(
      (e) => e.toString().split('.').last == value,
      orElse: () => BetFrequency.daily,
    );
  }

  /// Convert BetFrequency to string value
  String toValue() {
    return name;
  }
} 