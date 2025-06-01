import 'dart:math';
import '../config/app_config.dart';

/// Utility class for generating and validating invite codes
class InviteCodeGenerator {
  // Private constructor to prevent instantiation
  InviteCodeGenerator._();

  /// List of adjectives for invite codes
  static const List<String> _adjectives = [
    'BRAVE', 'HAPPY', 'SMART', 'QUICK', 'BOLD',
    'WISE', 'FAST', 'COOL', 'WILD', 'FREE',
    'CALM', 'KIND', 'PROUD', 'SAFE', 'TRUE',
    'WARM', 'YOUNG', 'ZESTY', 'ALIVE', 'BRIGHT',
  ];

  /// List of nouns for invite codes
  static const List<String> _nouns = [
    'BEAR', 'WOLF', 'LION', 'EAGLE', 'TIGER',
    'HAWK', 'FOX', 'DEER', 'OWL', 'CAT',
    'DOG', 'FISH', 'BIRD', 'DUCK', 'GOOSE',
    'SWAN', 'DOVE', 'CROW', 'RABBIT', 'SNAKE',
  ];

  /// Random number generator
  static final _random = Random();

  /// Generate a new invite code
  /// Format: ADJECTIVE-NOUN-XXX where XXX is a random 3-digit number
  static String generate() {
    final adjective = _adjectives[_random.nextInt(_adjectives.length)];
    final noun = _nouns[_random.nextInt(_nouns.length)];
    final number = _random.nextInt(1000).toString().padLeft(3, '0');
    return '$adjective-$noun-$number';
  }

  /// Validate an invite code
  /// Returns null if valid, error message if invalid
  static String? validate(String? code) {
    if (code == null || code.isEmpty) {
      return 'Invite code is required';
    }

    if (!AppConfig.inviteCodePattern.hasMatch(code)) {
      return 'Invalid invite code format (ADJECTIVE-NOUN-999)';
    }

    final parts = code.split('-');
    if (parts.length != 3) {
      return 'Invalid invite code format';
    }

    final adjective = parts[0];
    final noun = parts[1];
    final number = parts[2];

    if (!_adjectives.contains(adjective)) {
      return 'Invalid adjective';
    }

    if (!_nouns.contains(noun)) {
      return 'Invalid noun';
    }

    if (!RegExp(r'^\d{3}$').hasMatch(number)) {
      return 'Invalid number';
    }

    return null;
  }

  /// Generate a batch of unique invite codes
  /// Returns a list of unique invite codes
  static List<String> generateBatch(int count) {
    if (count <= 0) {
      throw ArgumentError('Count must be positive');
    }

    final codes = <String>{};
    while (codes.length < count) {
      codes.add(generate());
    }

    return codes.toList();
  }

  /// Check if an invite code is expired
  /// Returns true if the code is expired, false otherwise
  static bool isExpired(DateTime createdAt) {
    final expiryTime = createdAt.add(AppConfig.inviteCodeExpiry);
    return DateTime.now().isAfter(expiryTime);
  }

  /// Get remaining time until invite code expires
  /// Returns null if already expired, otherwise returns Duration
  static Duration? getRemainingTime(DateTime createdAt) {
    final expiryTime = createdAt.add(AppConfig.inviteCodeExpiry);
    final now = DateTime.now();
    if (now.isAfter(expiryTime)) {
      return null;
    }
    return expiryTime.difference(now);
  }
} 