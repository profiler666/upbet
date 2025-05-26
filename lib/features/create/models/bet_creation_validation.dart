import 'bet_creation_dto.dart';
import '../../../shared/models/reward_contribution.dart';

/// Validation rules and methods for bet creation
class BetCreationValidation {
  /// Validates the challenge details
  static String? validateChallenge({
    required String category,
    required String description,
    required String frequency,
    required int durationInDays,
  }) {
    if (category.isEmpty) {
      return 'Please select a category';
    }

    if (description.isEmpty) {
      return 'Please enter a description';
    }

    if (description.length < 3) {
      return 'Description must be at least 3 characters';
    }

    if (description.length > 200) {
      return 'Description must be less than 200 characters';
    }

    if (frequency.isEmpty) {
      return 'Please select a frequency';
    }

    if (durationInDays < 1) {
      return 'Bet duration must be at least 1 day';
    }

    if (durationInDays > 365) {
      return 'Bet duration cannot exceed 1 year';
    }

    return null;
  }

  /// Validates the reward pot
  static String? validateRewardPot({
    required List<RewardContribution> contributions,
  }) {
    if (contributions.isEmpty) {
      return 'Please add at least one contribution';
    }

    // Check monetary contribution limits
    final monetaryTotal = contributions
        .where((c) => c.type == 'monetary')
        .fold<double>(0, (sum, c) => sum + (c.value as double? ?? 0.0));

    if (monetaryTotal < 0.25) {
      return 'Minimum monetary contribution is \$0.25';
    }

    if (monetaryTotal > 100) {
      return 'Maximum monetary contribution is \$100';
    }

    // Check non-monetary contribution limits
    for (final contribution in contributions) {
      if (contribution.type == 'nonMonetary') {
        if (contribution.quantity < 1) {
          return 'Non-monetary contribution quantity must be at least 1';
        }

        if (contribution.quantity > 100) {
          return 'Non-monetary contribution quantity cannot exceed 100';
        }
      }
    }

    return null;
  }

  /// Validates the participant selection
  static String? validateParticipant({
    required bool isSelf,
    String? invitedUserId,
  }) {
    if (!isSelf && invitedUserId == null) {
      return 'Please select a participant or choose "Bet on myself"';
    }

    return null;
  }

  /// Validates the entire bet creation form
  static String? validateBetCreation(BetCreationDTO dto) {
    // Validate challenge
    final challengeError = validateChallenge(
      category: dto.category,
      description: dto.description,
      frequency: dto.frequency,
      durationInDays: dto.durationInDays,
    );
    if (challengeError != null) return challengeError;

    // Validate reward pot
    final rewardPotError = validateRewardPot(
      contributions: dto.contributions,
    );
    if (rewardPotError != null) return rewardPotError;

    // Validate participant
    final participantError = validateParticipant(
      isSelf: dto.isSelf,
      invitedUserId: dto.invitedUserId,
    );
    if (participantError != null) return participantError;

    return null;
  }
} 