import 'package:uuid/uuid.dart';
import '../../../core/utils/error_handling.dart';
import '../models/reward_fulfillment.dart';
import '../models/bet.dart';
import '../repositories/bet_repository.dart';
import '../../user/repositories/user_repository.dart';
import '../../notification/services/notification_service.dart';
import '../../notification/providers/notification_provider.dart';

/// Service for managing karma points and reward fulfillment
class KarmaService {
  final BetRepository _betRepository;
  final UserRepository _userRepository;
  final NotificationService? _notificationService;
  final NotificationProvider? _notificationProvider;
  final _uuid = const Uuid();

  const KarmaService(
    this._betRepository,
    this._userRepository, {
    NotificationService? notificationService,
    NotificationProvider? notificationProvider,
  }) : _notificationService = notificationService,
       _notificationProvider = notificationProvider;

  /// Create reward fulfillments when a bet is completed
  /// This is called by the bet lifecycle service when a bet status changes to completed
  Future<void> createRewardFulfillments(String betId) async {
    try {
      // Get the bet and all its rewards
      final bet = await _betRepository.getBet(betId);
      if (bet == null) {
        throw AppError.notFound('Bet not found');
      }

      if (bet.status != BetStatus.completed) {
        throw AppError.state('Can only create fulfillments for completed bets');
      }

      final rewards = await _betRepository.getRewards(betId).first;
      
      // Create fulfillments for all rewards (excluding rewards added by the participant to their own bet)
      for (final reward in rewards) {
        // Skip rewards added by the participant to their own bet
        // This covers the case where someone adds a reward to their own bet
        if (reward.userId == bet.participantId) {
          print('🔄 [KarmaService] Skipping fulfillment for reward added by participant to their own bet');
          continue;
        }

        // Skip rewards added by the creator to their own bet (self-bet)
        // This covers the case where creator creates a bet for themselves and adds rewards
        if (bet.creatorId == bet.participantId && reward.userId == bet.creatorId) {
          print('🔄 [KarmaService] Skipping fulfillment for reward added by creator to their own bet');
          continue;
        }

        print('🔄 [KarmaService] Creating fulfillment for reward: ${reward.title} by user: ${reward.userId}');
        
        final fulfillment = RewardFulfillment(
          id: _uuid.v4(),
          betId: betId,
          rewardId: reward.id,
          rewarderId: reward.userId,
          rewardedId: bet.participantId!,
          rewardTitle: reward.title,
          status: FulfillmentStatus.pending,
          createdAt: DateTime.now(),
        );

        // Save fulfillment
        await _betRepository.createRewardFulfillment(fulfillment);

        // Create notification for the rewarder
        await _createRewardToFulfillNotification(fulfillment, bet);
      }
    } catch (e) {
      throw AppError.state('Failed to create reward fulfillments: $e');
    }
  }

  /// Mark a reward as fulfilled by the rewarder
  Future<void> markRewardAsFulfilled(String fulfillmentId, String rewarderId) async {
    try {
      final fulfillment = await _betRepository.getRewardFulfillment(fulfillmentId);
      if (fulfillment == null) {
        throw AppError.notFound('Reward fulfillment not found');
      }

      if (fulfillment.rewarderId != rewarderId) {
        throw AppError.permission('Only the rewarder can mark the reward as fulfilled');
      }

      if (!fulfillment.canBeFulfilled) {
        throw AppError.state('Reward cannot be fulfilled in its current status');
      }

      final updatedFulfillment = fulfillment.copyWith(
        status: FulfillmentStatus.fulfilled,
        fulfilledAt: DateTime.now(),
      );

      await _betRepository.updateRewardFulfillment(updatedFulfillment);

      // Create notification for the rewarded
      await _createRewardFulfilledNotification(updatedFulfillment);
    } catch (e) {
      throw AppError.state('Failed to mark reward as fulfilled: $e');
    }
  }

  /// Confirm a reward as received by the rewarded
  Future<void> confirmRewardReceived(String fulfillmentId, String rewardedId) async {
    try {
      final fulfillment = await _betRepository.getRewardFulfillment(fulfillmentId);
      if (fulfillment == null) {
        throw AppError.notFound('Reward fulfillment not found');
      }

      if (fulfillment.rewardedId != rewardedId) {
        throw AppError.permission('Only the rewarded can confirm receipt');
      }

      if (!fulfillment.canBeConfirmed) {
        throw AppError.state('Reward cannot be confirmed in its current status');
      }

      final updatedFulfillment = fulfillment.copyWith(
        status: FulfillmentStatus.confirmed,
        confirmedAt: DateTime.now(),
      );

      await _betRepository.updateRewardFulfillment(updatedFulfillment);

      // Award karma point to the rewarder
      await _awardKarmaPoint(fulfillment.rewarderId);
    } catch (e) {
      throw AppError.state('Failed to confirm reward receipt: $e');
    }
  }

  /// Cancel reward fulfillments when a bet fails
  Future<void> cancelRewardFulfillments(String betId) async {
    try {
      final fulfillments = await _betRepository.getRewardFulfillments(betId).first;
      
      for (final fulfillment in fulfillments) {
        if (fulfillment.status == FulfillmentStatus.pending) {
          final updatedFulfillment = fulfillment.copyWith(
            status: FulfillmentStatus.cancelled,
            cancelledAt: DateTime.now(),
          );
          await _betRepository.updateRewardFulfillment(updatedFulfillment);
        }
      }
    } catch (e) {
      throw AppError.state('Failed to cancel reward fulfillments: $e');
    }
  }

  /// Get pending fulfillments for a user (rewards they need to fulfill)
  Future<List<RewardFulfillment>> getPendingFulfillments(String userId) async {
    try {
      final fulfillments = await _betRepository.getRewardFulfillmentsByRewarder(userId).first;
      return fulfillments.where((f) => f.status == FulfillmentStatus.pending).toList();
    } catch (e) {
      throw AppError.network('Failed to get pending fulfillments: $e');
    }
  }

  /// Get fulfillments waiting for confirmation by a user (rewards they need to confirm)
  Future<List<RewardFulfillment>> getFulfillmentsToConfirm(String userId) async {
    try {
      final fulfillments = await _betRepository.getRewardFulfillmentsByRewarded(userId).first;
      return fulfillments.where((f) => f.status == FulfillmentStatus.fulfilled).toList();
    } catch (e) {
      throw AppError.network('Failed to get fulfillments to confirm: $e');
    }
  }

  /// Award a karma point to a user
  Future<void> _awardKarmaPoint(String userId) async {
    try {
      final user = await _userRepository.getUser(userId);
      if (user == null) {
        throw AppError.notFound('User not found');
      }

      // Cap karma points at 9999
      final newKarmaPoints = (user.karmaPoints + 1).clamp(0, 9999);
      
      final updatedUser = user.copyWith(
        karmaPoints: newKarmaPoints,
        updatedAt: DateTime.now(),
      );

      await _userRepository.updateUser(
        userId,
        displayName: updatedUser.displayName,
        photoUrl: updatedUser.photoUrl,
        karmaPoints: newKarmaPoints,
      );
    } catch (e) {
      throw AppError.state('Failed to award karma point: $e');
    }
  }

  /// Create notification for rewarder to fulfill a reward
  Future<void> _createRewardToFulfillNotification(
    RewardFulfillment fulfillment,
    Bet bet,
  ) async {
    if (_notificationService == null) return;

    try {
      await _notificationService.createRewardToFulfillNotification(
        betId: fulfillment.betId,
        rewardTitle: fulfillment.rewardTitle,
        rewarderId: fulfillment.rewarderId,
        challengeText: bet.challengeText,
        fulfillmentId: fulfillment.id,
      );
    } catch (e) {
      // Don't fail the fulfillment creation if notification fails
      print('Warning: Failed to create reward to fulfill notification: $e');
    }
  }

  /// Create notification for rewarded to confirm a reward
  Future<void> _createRewardFulfilledNotification(
    RewardFulfillment fulfillment,
  ) async {
    if (_notificationService == null) return;

    try {
      await _notificationService.createRewardFulfilledNotification(
        betId: fulfillment.betId,
        rewardTitle: fulfillment.rewardTitle,
        rewardedId: fulfillment.rewardedId,
        rewarderId: fulfillment.rewarderId,
        fulfillmentId: fulfillment.id,
      );
    } catch (e) {
      // Don't fail the fulfillment if notification fails
      print('Warning: Failed to create reward fulfilled notification: $e');
    }
  }
} 