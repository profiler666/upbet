import 'package:flutter/foundation.dart';
import 'bet_category.dart';
import 'bet_frequency.dart';
import 'bet_status.dart';
import 'bet_visibility.dart';

/// Preview model for displaying bet information in lists and previews
@immutable
class BetPreview {
  /// Unique identifier
  final String id;

  /// Text describing the challenge
  final String challengeText;

  /// Category of the bet
  final BetCategory category;

  /// How often check-ins are required
  final BetFrequency frequency;

  /// Duration of the bet in weeks
  final int durationInWeeks;

  /// Current status of the bet
  final BetStatus status;

  /// Visibility of the bet
  final BetVisibility visibility;

  /// Name of the participant
  final String participantName;

  /// Avatar URL of the participant
  final String? participantAvatar;

  /// Create a new bet preview
  const BetPreview({
    required this.id,
    required this.challengeText,
    required this.category,
    required this.frequency,
    required this.durationInWeeks,
    required this.status,
    required this.visibility,
    required this.participantName,
    this.participantAvatar,
  });

  /// Create a copy of this bet preview with some fields replaced
  BetPreview copyWith({
    String? id,
    String? challengeText,
    BetCategory? category,
    BetFrequency? frequency,
    int? durationInWeeks,
    BetStatus? status,
    BetVisibility? visibility,
    String? participantName,
    String? participantAvatar,
  }) {
    return BetPreview(
      id: id ?? this.id,
      challengeText: challengeText ?? this.challengeText,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      durationInWeeks: durationInWeeks ?? this.durationInWeeks,
      status: status ?? this.status,
      visibility: visibility ?? this.visibility,
      participantName: participantName ?? this.participantName,
      participantAvatar: participantAvatar ?? this.participantAvatar,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BetPreview &&
        other.id == id &&
        other.challengeText == challengeText &&
        other.category == category &&
        other.frequency == frequency &&
        other.durationInWeeks == durationInWeeks &&
        other.status == status &&
        other.visibility == visibility &&
        other.participantName == participantName &&
        other.participantAvatar == participantAvatar;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      challengeText,
      category,
      frequency,
      durationInWeeks,
      status,
      visibility,
      participantName,
      participantAvatar,
    );
  }
} 