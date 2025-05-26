import 'dart:core';

class ValidationUtils {
  static bool isEmail(String? input) {
    if (input == null || input.trim().isEmpty) return false;
    final RegExp emailRegExp = RegExp(r'^[a-zA-Z0–9.]+@[a-zA-Z0–9]+\.[a-zA-Z]+');
    return emailRegExp.hasMatch(input.trim());
  }

  static bool isPassword(String? input) {
    if (input == null || input.trim().isEmpty) return false;
    // V1.0 minimal: at least 8 chars, no spaces.
    return (input.trim().length >= 8) && !input.contains(" ");
  }

  static bool isInviteCode(String? input) {
    if (input == null || input.trim().isEmpty) return false;
    // V1.0 minimal: 8 chars, alphanumeric (uppercase).
    final RegExp inviteRegExp = RegExp(r'^[A-Z0-9]{8}$');
    return inviteRegExp.hasMatch(input.trim());
  }

  static bool isNotEmpty(String? input) {
    return (input != null && input.trim().isNotEmpty);
  }

  static bool isNumeric(String? input) {
    if (input == null || input.trim().isEmpty) return false;
    return double.tryParse(input.trim()) != null;
  }
} 