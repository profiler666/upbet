import 'dart:math';

/// Utility class for generating invite codes
class InviteCodeGenerator {
  static const _chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  static const _codeLength = 6;
  static final _random = Random.secure();

  /// Generates a random invite code
  static String generate() {
    return List.generate(
      _codeLength,
      (index) => _chars[_random.nextInt(_chars.length)],
    ).join();
  }

  /// Validates an invite code format
  static bool isValid(String code) {
    if (code.length != _codeLength) return false;
    return code.toUpperCase().split('').every((char) => _chars.contains(char));
  }
} 