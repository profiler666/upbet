import 'package:cloud_firestore/cloud_firestore.dart';
import 'bet_creation_mode.dart';
import '../../../shared/models/reward_contribution.dart';

/// Data Transfer Object for bet creation
class BetCreationDTO {
  final String category;
  final String description;
  final String frequency;
  final int durationInDays;
  final List<RewardContribution> contributions;
  final bool isSelf;
  final String? invitedUserId;
  final BetCreationMode mode;

  const BetCreationDTO({
    required this.category,
    required this.description,
    required this.frequency,
    required this.durationInDays,
    required this.contributions,
    required this.isSelf,
    this.invitedUserId,
    required this.mode,
  });

  /// Creates a copy of this DTO with the given fields replaced with new values
  BetCreationDTO copyWith({
    String? category,
    String? description,
    String? frequency,
    int? durationInDays,
    List<RewardContribution>? contributions,
    bool? isSelf,
    String? invitedUserId,
    BetCreationMode? mode,
  }) {
    return BetCreationDTO(
      category: category ?? this.category,
      description: description ?? this.description,
      frequency: frequency ?? this.frequency,
      durationInDays: durationInDays ?? this.durationInDays,
      contributions: contributions ?? this.contributions,
      isSelf: isSelf ?? this.isSelf,
      invitedUserId: invitedUserId ?? this.invitedUserId,
      mode: mode ?? this.mode,
    );
  }

  /// Converts this DTO to a Map for Firestore
  Map<String, dynamic> toFirestore() {
    final now = DateTime.now();
    final endDate = now.add(Duration(days: durationInDays));
    
    return {
      'category': category,
      'description': description,
      'frequency': frequency,
      'durationInDays': durationInDays,
      'startDate': isSelf ? now : null, // Only set start date for self-bets
      'endDate': endDate,
      'contributions': contributions.map((c) => c.toFirestore()).toList(),
      'isSelf': isSelf,
      'invitedUserId': invitedUserId,
      'mode': mode.toString(),
    };
  }

  /// Creates a DTO from a Firestore document
  factory BetCreationDTO.fromFirestore(Map<String, dynamic> doc) {
    final startDate = doc['startDate'] as Timestamp?;
    final endDate = doc['endDate'] as Timestamp;
    final durationInDays = startDate != null 
        ? endDate.toDate().difference(startDate.toDate()).inDays
        : doc['durationInDays'] as int? ?? 28;

    return BetCreationDTO(
      category: doc['category'] as String,
      description: doc['description'] as String,
      frequency: doc['frequency'] as String,
      durationInDays: durationInDays,
      contributions: (doc['contributions'] as List)
          .map((c) => RewardContribution.fromFirestore(c as Map<String, dynamic>))
          .toList(),
      isSelf: doc['isSelf'] as bool,
      invitedUserId: doc['invitedUserId'] as String?,
      mode: BetCreationMode.values.firstWhere(
        (e) => e.toString() == doc['mode'],
        orElse: () => BetCreationMode.createNew,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BetCreationDTO &&
          runtimeType == other.runtimeType &&
          category == other.category &&
          description == other.description &&
          frequency == other.frequency &&
          durationInDays == other.durationInDays &&
          contributions == other.contributions &&
          isSelf == other.isSelf &&
          invitedUserId == other.invitedUserId &&
          mode == other.mode;

  @override
  int get hashCode =>
      category.hashCode ^
      description.hashCode ^
      frequency.hashCode ^
      durationInDays.hashCode ^
      contributions.hashCode ^
      isSelf.hashCode ^
      invitedUserId.hashCode ^
      mode.hashCode;
} 