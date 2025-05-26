/// Enum representing the mode of bet creation
enum BetCreationMode {
  /// Creating a new bet from scratch
  createNew,
  
  /// Copying an existing bet (pre-fills challenge data)
  copy,
}

/// Extension to provide helper methods for BetCreationMode
extension BetCreationModeExtension on BetCreationMode {
  /// Returns whether this mode is copying an existing bet
  bool get isCopyMode => this == BetCreationMode.copy;
  
  /// Returns whether this mode is creating a new bet
  bool get isNewMode => this == BetCreationMode.createNew;
  
  /// Returns a user-friendly string representation
  String get displayName => isCopyMode ? 'Copy Bet' : 'New Bet';
} 