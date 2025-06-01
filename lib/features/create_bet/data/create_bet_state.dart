import 'package:flutter/material.dart';
import '../../../core/utils/validation.dart';
import '../../../core/utils/error_handling.dart';
import '../../../domain/bet/models/bet.dart' as bet_models;
import '../../../domain/bet/models/bet_category.dart';
import '../../../domain/bet/models/bet_frequency.dart';
import '../../../domain/bet/models/reward_category.dart' as rc;

/// State for the create bet feature
class CreateBetState {
  final bool isLoading;
  final String? error;
  final String challengeText;
  final BetCategory? category;
  final BetFrequency? frequency;
  final int? durationInWeeks;
  final String initialRewardTitle;
  final String? initialRewardDescription;
  final rc.RewardCategory? initialRewardCategory;
  final bool isInvite;
  final bet_models.Bet? bet;

  const CreateBetState({
    this.isLoading = false,
    this.error,
    this.challengeText = '',
    this.category,
    this.frequency,
    this.durationInWeeks = 1,
    this.initialRewardTitle = '',
    this.initialRewardDescription,
    this.initialRewardCategory,
    this.isInvite = false,
    this.bet,
  });

  /// Create a copy of this state with some fields replaced
  CreateBetState copyWith({
    bool? isLoading,
    String? error,
    String? challengeText,
    BetCategory? category,
    BetFrequency? frequency,
    int? durationInWeeks,
    String? initialRewardTitle,
    String? initialRewardDescription,
    rc.RewardCategory? initialRewardCategory,
    bool? isInvite,
    bet_models.Bet? bet,
  }) {
    return CreateBetState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      challengeText: challengeText ?? this.challengeText,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      durationInWeeks: durationInWeeks ?? this.durationInWeeks,
      initialRewardTitle: initialRewardTitle ?? this.initialRewardTitle,
      initialRewardDescription: initialRewardDescription ?? this.initialRewardDescription,
      initialRewardCategory: initialRewardCategory ?? this.initialRewardCategory,
      isInvite: isInvite ?? this.isInvite,
      bet: bet ?? this.bet,
    );
  }

  /// Validate the challenge text
  String? validateChallengeText() {
    return Validation.validateChallengeText(challengeText);
  }

  /// Validate the duration
  String? validateDuration() {
    return Validation.validateDuration(durationInWeeks);
  }

  /// Validate the reward title
  String? validateRewardTitle() {
    return Validation.validateRewardTitle(initialRewardTitle);
  }

  /// Validate the challenge step
  String? validateChallengeStep() {
    final challengeError = validateChallengeText();
    if (challengeError != null) return challengeError;

    if (category == null) {
      return 'Please select a category';
    }
    if (frequency == null) {
      return 'Please select a frequency';
    }
    return validateDuration();
  }

  /// Validate the reward step
  String? validateRewardStep() {
    final rewardError = validateRewardTitle();
    if (rewardError != null) return rewardError;

    if (initialRewardCategory == null) {
      return 'Please select a reward category';
    }
    return null;
  }

  /// Validate the participant step
  String? validateParticipantStep() {
    // Always valid since we have a default value (self-bet)
    return null;
  }

  /// Validate the current step based on the step index
  String? validateCurrentStep(int stepIndex) {
    switch (stepIndex) {
      case 0:
        return validateChallengeStep();
      case 1:
        return validateRewardStep();
      case 2:
        return validateParticipantStep();
      default:
        return 'Invalid step index';
    }
  }
} 