import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/validation.dart' as validation;

/// Represents an invite code for joining a bet
class InviteCode {
  /// The invite code string
  final String code;

  /// ID of the bet this invite code is for
  final String betId;

  /// When the invite code was created
  final DateTime createdAt;

  /// When the invite code expires
  final DateTime expiresAt;

  /// Create a new instance of InviteCode
  const InviteCode({
    required this.code,
    required this.betId,
    required this.createdAt,
    required this.expiresAt,
  });

  /// Create an InviteCode from a Firestore document
  static InviteCode fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return InviteCode(
      code: doc.id,
      betId: data['betId'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      expiresAt: (data['expiresAt'] as Timestamp).toDate(),
    );
  }

  /// Convert to Firestore data
  Map<String, dynamic> toFirestore() {
    return {
      'betId': betId,
      'createdAt': Timestamp.fromDate(createdAt),
      'expiresAt': Timestamp.fromDate(expiresAt),
    };
  }

  /// Create a copy of this InviteCode with some fields replaced
  InviteCode copyWith({
    String? code,
    String? betId,
    DateTime? createdAt,
    DateTime? expiresAt,
  }) {
    return InviteCode(
      code: code ?? this.code,
      betId: betId ?? this.betId,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  /// Validate invite code
  static void validate(String? code) {
    validation.Validation.throwIfInvalid(
      validation.Validation.validateInviteCode(code)
    );
  }

  /// Check if invite code is expired
  bool get isExpired {
    final now = DateTime.now().toUtc();
    return now.isAfter(expiresAt);
  }

  /// Check if invite code is valid
  bool get isValid => !isExpired;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InviteCode &&
          runtimeType == other.runtimeType &&
          code == other.code &&
          betId == other.betId &&
          createdAt == other.createdAt &&
          expiresAt == other.expiresAt;

  @override
  int get hashCode =>
      code.hashCode ^
      betId.hashCode ^
      createdAt.hashCode ^
      expiresAt.hashCode;
} 