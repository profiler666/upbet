import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/models/reward.dart';
import 'package:betpot/domain/bet/models/reward_category.dart' as rc;
import 'package:betpot/domain/bet/repositories/bet_repository.dart';
import 'package:betpot/domain/notification/services/notification_service.dart';
import 'package:betpot/domain/notification/providers/notification_provider.dart';
import 'package:betpot/core/utils/error_handling.dart';

/// Service for managing rewards
class RewardService {
  final BetRepository _repository;
  final NotificationService? _notificationService;
  final NotificationProvider? _notificationProvider;

  const RewardService(
    this._repository, {
    NotificationService? notificationService,
    NotificationProvider? notificationProvider,
  }) : _notificationService = notificationService,
       _notificationProvider = notificationProvider;

  /// Add a new reward to a bet
  Future<void> addReward({
    required String betId,
    required String userId,
    required String title,
    required String description,
    required rc.RewardCategory category,
  }) async {
    try {
      print('🎁 [RewardService] Adding reward to bet $betId by user $userId');
      print('🎁 [RewardService] Reward title: $title');
      print('🎁 [RewardService] Notification service available: ${_notificationService != null}');
      print('🎁 [RewardService] Notification provider available: ${_notificationProvider != null}');
      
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
      print('🎁 [RewardService] Reward saved to repository successfully');
      
      // Create notification for the bet participant
      if (_notificationService != null) {
        try {
          print('🎁 [RewardService] Attempting to create notification...');
          final bet = await _repository.getBet(betId);
          print('🎁 [RewardService] Retrieved bet: ${bet?.id}');
          print('🎁 [RewardService] Bet participant: ${bet?.participantId}');
          print('🎁 [RewardService] Current user: $userId');
          
          if (bet != null && bet.participantId != null) {
            // Don't send notification if the user adding the reward is the bet creator or participant
            // This covers both cases:
            // 1. User creates bet for themselves and adds reward (creatorId == participantId == userId)
            // 2. User creates bet for someone else and adds reward (creatorId == userId, participantId != userId)
            // 3. User is the participant and adds reward to their own bet (participantId == userId)
            if (bet.creatorId == userId || bet.participantId == userId) {
              print('🎁 [RewardService] No notification needed: user is bet creator or participant');
            } else {
              print('🎁 [RewardService] Creating notification for participant ${bet.participantId}');
              await _notificationService.createRewardNotification(
                betId: betId,
                rewardTitle: title,
                addedByUserId: userId,
                participantUserId: bet.participantId!,
                challengeText: bet.challengeText,
              );
              print('🎁 [RewardService] Notification created successfully');
              
              // Refresh the notification provider to show the new notification immediately
              if (_notificationProvider != null) {
                print('🎁 [RewardService] Refreshing notification provider...');
                await _notificationProvider.refresh();
                print('🎁 [RewardService] Notification provider refreshed');
              } else {
                print('🎁 [RewardService] No notification provider available for refresh');
              }
            }
          } else {
            print('🎁 [RewardService] No notification needed: bet is null or participant is null');
          }
        } catch (e) {
          // Don't fail the reward addition if notification fails
          print('❌ [RewardService] Warning: Failed to create reward notification: $e');
        }
      } else {
        print('❌ [RewardService] No notification service available');
      }
    } catch (e) {
      print('❌ [RewardService] Error adding reward: $e');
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