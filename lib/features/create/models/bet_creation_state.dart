import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'bet_creation_mode.dart';
import '../../../shared/models/reward_contribution.dart';

/// State model for bet creation flow
class BetCreationState {
  // Challenge details
  final String category;
  final String description;
  final String frequency;
  final int durationInDays;
  final bool isChallengeValid;

  // Reward pot
  final List<RewardContribution> contributions;
  final bool isRewardPotValid;

  // Participant
  final bool isSelf;
  final String? invitedUserId;
  final bool isParticipantValid;

  // Creation mode
  final BetCreationMode mode;

  // Submission state
  final bool isSubmitting;
  final bool isSubmitted;
  final String? error;

  const BetCreationState({
    required this.category,
    required this.description,
    required this.frequency,
    required this.durationInDays,
    required this.isChallengeValid,
    required this.contributions,
    required this.isRewardPotValid,
    required this.isSelf,
    this.invitedUserId,
    required this.isParticipantValid,
    required this.mode,
    required this.isSubmitting,
    required this.isSubmitted,
    this.error,
  });

  /// Creates the initial state for bet creation
  factory BetCreationState.initial() {
    return BetCreationState(
      category: '',
      description: '',
      frequency: '',
      durationInDays: 28,
      isChallengeValid: false,
      contributions: [],
      isRewardPotValid: false,
      isSelf: true,
      invitedUserId: null,
      isParticipantValid: true, // Valid by default since isSelf is true
      mode: BetCreationMode.createNew,
      isSubmitting: false,
      isSubmitted: false,
      error: null,
    );
  }

  /// Creates a copy of this state with the given fields replaced with new values
  BetCreationState copyWith({
    String? category,
    String? description,
    String? frequency,
    int? durationInDays,
    bool? isChallengeValid,
    List<RewardContribution>? contributions,
    bool? isRewardPotValid,
    bool? isSelf,
    String? invitedUserId,
    bool? isParticipantValid,
    BetCreationMode? mode,
    bool? isSubmitting,
    bool? isSubmitted,
    String? error,
  }) {
    return BetCreationState(
      category: category ?? this.category,
      description: description ?? this.description,
      frequency: frequency ?? this.frequency,
      durationInDays: durationInDays ?? this.durationInDays,
      isChallengeValid: isChallengeValid ?? this.isChallengeValid,
      contributions: contributions ?? this.contributions,
      isRewardPotValid: isRewardPotValid ?? this.isRewardPotValid,
      isSelf: isSelf ?? this.isSelf,
      invitedUserId: invitedUserId ?? this.invitedUserId,
      isParticipantValid: isParticipantValid ?? this.isParticipantValid,
      mode: mode ?? this.mode,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      error: error ?? this.error,
    );
  }

  /// Whether the entire form is valid
  bool get isValid =>
      isChallengeValid && isRewardPotValid && isParticipantValid && !isSubmitting;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BetCreationState &&
          runtimeType == other.runtimeType &&
          category == other.category &&
          description == other.description &&
          frequency == other.frequency &&
          durationInDays == other.durationInDays &&
          isChallengeValid == other.isChallengeValid &&
          contributions == other.contributions &&
          isRewardPotValid == other.isRewardPotValid &&
          isSelf == other.isSelf &&
          invitedUserId == other.invitedUserId &&
          isParticipantValid == other.isParticipantValid &&
          mode == other.mode &&
          isSubmitting == other.isSubmitting &&
          isSubmitted == other.isSubmitted &&
          error == other.error;

  @override
  int get hashCode =>
      category.hashCode ^
      description.hashCode ^
      frequency.hashCode ^
      durationInDays.hashCode ^
      isChallengeValid.hashCode ^
      contributions.hashCode ^
      isRewardPotValid.hashCode ^
      isSelf.hashCode ^
      invitedUserId.hashCode ^
      isParticipantValid.hashCode ^
      mode.hashCode ^
      isSubmitting.hashCode ^
      isSubmitted.hashCode ^
      error.hashCode;
} 