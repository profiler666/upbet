import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import '../../../core/utils/validation.dart';
import '../../../domain/bet/models/bet.dart' as bet_models;
import '../../../domain/bet/models/reward_category.dart' as rc;

/// State for the create bet feature
class CreateBetState {
  final String? challengeText;
  final bet_models.BetCategory? category;
  final bet_models.BetFrequency? frequency;
  final int? durationInWeeks;
  final String? initialRewardTitle;
  final rc.RewardCategory? initialRewardCategory;
  final bool isSelfBet;
  final bool isLoading;
  final String? error;
  final bet_models.BetVisibility visibility;

  // Default values
  static const String defaultChallengeText = "Do 10 push-ups";
  static const bet_models.BetCategory defaultCategory = bet_models.BetCategory.routine;
  static const bet_models.BetFrequency defaultFrequency = bet_models.BetFrequency.daily;
  static const int defaultDurationInWeeks = 4;
  static const String defaultRewardTitle = "Day at the SPA";
  static const rc.RewardCategory defaultRewardCategory = rc.RewardCategory.selfCare;
  static const bool defaultIsSelfBet = true;
  static const bet_models.BetVisibility defaultVisibility = bet_models.BetVisibility.public;

  const CreateBetState({
    this.challengeText = defaultChallengeText,
    this.category = defaultCategory,
    this.frequency = defaultFrequency,
    this.durationInWeeks = defaultDurationInWeeks,
    this.initialRewardTitle = defaultRewardTitle,
    this.initialRewardCategory = defaultRewardCategory,
    this.isSelfBet = defaultIsSelfBet,
    this.isLoading = false,
    this.error,
    this.visibility = defaultVisibility,
  });

  /// Create a copy of this state with some fields replaced
  CreateBetState copyWith({
    String? challengeText,
    bet_models.BetCategory? category,
    bet_models.BetFrequency? frequency,
    int? durationInWeeks,
    String? initialRewardTitle,
    rc.RewardCategory? initialRewardCategory,
    bool? isSelfBet,
    bool? isLoading,
    String? error,
    bet_models.BetVisibility? visibility,
  }) {
    return CreateBetState(
      challengeText: challengeText ?? this.challengeText,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      durationInWeeks: durationInWeeks ?? this.durationInWeeks,
      initialRewardTitle: initialRewardTitle ?? this.initialRewardTitle,
      initialRewardCategory: initialRewardCategory ?? this.initialRewardCategory,
      isSelfBet: isSelfBet ?? this.isSelfBet,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      visibility: visibility ?? this.visibility,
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

  /// Validate the participant step (and visibility)
  String? validateParticipantStep() {
    // Always valid for isSelfBet (default is true)
    // Optionally, you can add a check for visibility if needed.
    // (For example, if you want to enforce that a private bet is only for self, you can add a check here.)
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

  /// Helper to convert camelCase to snake_case
  String _toSnakeCase(String input) {
    return input.replaceAllMapped(
      RegExp(r'([a-z0-9])([A-Z])'),
      (Match m) => '${m[1]}_${m[2]}'
    ).toLowerCase();
  }

  /// Randomize the challenge based on current category
  Future<CreateBetState> randomizeChallenge() async {
    try {
      // Load challenge presets
      final jsonString = await rootBundle.loadString('assets/data/challenge_presets.json');
      final List<dynamic> presets = json.decode(jsonString);
      // Convert enum name to snake_case for matching
      final categoryKey = category != null ? _toSnakeCase(category!.name) : null;
      // Filter presets by current category
      final categoryPresets = presets.where((preset) => 
        preset['category'] == categoryKey
      ).toList();
      if (categoryPresets.isEmpty) {
        return copyWith(error: 'No presets found for this category');
      }
      // Pick random preset
      final random = Random();
      final preset = categoryPresets[random.nextInt(categoryPresets.length)];
      return copyWith(
        challengeText: preset['title'],
        frequency: bet_models.BetFrequency.values.firstWhere(
          (f) => f.name == preset['frequency'],
          orElse: () => defaultFrequency,
        ),
        durationInWeeks: preset['durationInWeeks'],
        error: null,
      );
    } catch (e) {
      return copyWith(error: 'Failed to randomize challenge: $e');
    }
  }

  /// Randomize the reward based on current category
  Future<CreateBetState> randomizeReward() async {
    try {
      // Load reward presets
      final jsonString = await rootBundle.loadString('assets/data/reward_presets.json');
      final List<dynamic> presets = json.decode(jsonString);
      
      // Get category name in the format used in the JSON
      final categoryKey = initialRewardCategory?.name;
      if (categoryKey == null) {
        return copyWith(error: 'Please select a reward category first');
      }

      // Filter presets by current category
      final categoryPresets = presets.where((preset) => 
        preset['category'] == categoryKey
      ).toList();

      if (categoryPresets.isEmpty) {
        return copyWith(error: 'No presets found for this category');
      }

      // Pick random preset
      final random = Random();
      final preset = categoryPresets[random.nextInt(categoryPresets.length)];
      return copyWith(
        initialRewardTitle: preset['title'],
        error: null,
      );
    } catch (e) {
      return copyWith(error: 'Failed to randomize reward: $e');
    }
  }
} 