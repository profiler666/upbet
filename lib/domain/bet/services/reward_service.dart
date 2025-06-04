import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/models/reward.dart';
import 'package:betpot/domain/bet/models/reward_category.dart' as rc;
import 'package:betpot/domain/bet/repositories/bet_repository.dart';
import 'package:betpot/core/utils/error_handling.dart';

/// Service for managing rewards
class RewardService {
  final BetRepository _repository;

  const RewardService(this._repository);

  /// Add a new reward to a bet
  Future<void> addReward({
    required String betId,
    required String userId,
    required String title,
    required String description,
    required rc.RewardCategory category,
  }) async {
    try {
      final reward = Reward(
        id: '', // Will be set by Firestore
        betId: betId,
        userId: userId,
        title: title,
        description: description,
        category: category,
        createdAt: DateTime.now(),
      );

      await _repository.addReward(betId, reward);
    } catch (e) {
      throw AppError(
        message: 'Failed to add reward: $e',
        type: ErrorType.unknown,
        originalError: e,
      );
    }
  }

  /// Get a stream of rewards for a bet
  Stream<List<Reward>> getRewards(String betId) {
    try {
      return _repository.getRewards(betId);
    } catch (e) {
      throw AppError(
        message: 'Failed to get rewards: $e',
        type: ErrorType.unknown,
        originalError: e,
      );
    }
  }

  /// Validates if a user can add a reward to a bet.
  /// 
  /// Throws [AppError] if:
  /// - Bet is not found
  /// - Bet is not active
  Future<void> validateCanAddReward(String betId) async {
    final bet = await _repository.getBet(betId);
    if (bet == null) {
      throw AppError.notFound('Bet not found');
    }
    
    if (bet.status != BetStatus.active) {
      throw AppError.state('Cannot add rewards to a ${bet.status.name} bet');
    }
  }
} 