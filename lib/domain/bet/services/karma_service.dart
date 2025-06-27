import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/reward_fulfillment.dart';
import '../../notification/models/notification.dart';
import '../../notification/services/notification_service.dart';
import '../../user/repositories/user_repository.dart';
import '../../../core/utils/error_handling.dart';

/// Service for managing karma points and reward fulfillment
class KarmaService {
  final FirebaseFirestore _firestore;
  final NotificationService _notificationService;
  final UserRepository _userRepository;
  final Uuid _uuid;

  KarmaService({
    required FirebaseFirestore firestore,
    required NotificationService notificationService,
    required UserRepository userRepository,
    Uuid? uuid,
  }) : _firestore = firestore,
       _notificationService = notificationService,
       _userRepository = userRepository,
       _uuid = uuid ?? const Uuid();

  /// Create reward fulfillments when a bet is completed
  Future<void> createRewardFulfillments(String betId) async {
    try {
      // Get the bet and its rewards
      final betDoc = await _firestore.collection('bets').doc(betId).get();
      if (!betDoc.exists) {
        throw AppError.notFound('Bet not found');
      }

      final betData = betDoc.data()!;
      final participantId = betData['participantId'] as String?;
      if (participantId == null) {
        throw AppError.state('Bet has no participant');
      }

      // Get all rewards for this bet
      final rewardsQuery = await _firestore
          .collection('rewards')
          .where('betId', isEqualTo: betId)
          .get();

      final rewards = rewardsQuery.docs;
      if (rewards.isEmpty) {
        return; // No rewards to fulfill
      }

      final batch = _firestore.batch();

      for (final rewardDoc in rewards) {
        final rewardData = rewardDoc.data();
        final rewarderId = rewardData['userId'] as String;
        final rewardTitle = rewardData['title'] as String;

        // Skip if rewarder is the same as participant (no karma earned)
        if (rewarderId == participantId) {
          continue;
        }

        // Create fulfillment record
        final fulfillmentId = _uuid.v4();
        final fulfillment = RewardFulfillment(
          id: fulfillmentId,
          betId: betId,
          rewardId: rewardDoc.id,
          rewarderId: rewarderId,
          rewardedId: participantId,
          rewardTitle: rewardTitle,
          status: FulfillmentStatus.pending,
          createdAt: DateTime.now(),
        );

        batch.set(
          _firestore.collection('reward_fulfillments').doc(fulfillmentId),
          fulfillment.toFirestore(),
        );

        // Create notification for rewarder to fulfill
        await _notificationService.createRewardToFulfillNotification(
          betId: betId,
          rewardTitle: rewardTitle,
          rewarderId: rewarderId,
          challengeText: betData['challengeText'] as String? ?? 'Unknown Challenge',
          fulfillmentId: fulfillmentId,
        );

        // Create notification for rewarded to confirm
        await _notificationService.createRewardFulfilledNotification(
          betId: betId,
          rewardTitle: rewardTitle,
          rewardedId: participantId,
          rewarderId: rewarderId,
          fulfillmentId: fulfillmentId,
        );
      }

      // Commit batch
      await batch.commit();

    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError.network('Failed to create reward fulfillments: $e');
    }
  }

  /// Mark a reward as fulfilled by the rewarder
  Future<void> markRewardAsFulfilled(String fulfillmentId, String rewarderId) async {
    try {
      final fulfillmentDoc = await _firestore
          .collection('reward_fulfillments')
          .doc(fulfillmentId)
          .get();

      if (!fulfillmentDoc.exists) {
        throw AppError.notFound('Fulfillment not found');
      }

      final fulfillment = RewardFulfillment.fromFirestore(fulfillmentDoc);

      // Validate that the user is the rewarder
      if (fulfillment.rewarderId != rewarderId) {
        throw AppError.permission('Only the rewarder can mark as fulfilled');
      }

      // Check if already fulfilled
      if (fulfillment.status != FulfillmentStatus.pending) {
        throw AppError.state('Reward already fulfilled or processed');
      }

      // Update fulfillment status
      final updatedFulfillment = fulfillment.copyWith(
        status: FulfillmentStatus.fulfilled,
        fulfilledAt: DateTime.now(),
      );

      await _firestore
          .collection('reward_fulfillments')
          .doc(fulfillmentId)
          .update(updatedFulfillment.toFirestore());

      // Update notification for rewarded user
      await _notificationService.updateNotificationStatus(
        fulfillmentId,
        NotificationStatus.sent,
      );

    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError.network('Failed to mark reward as fulfilled: $e');
    }
  }

  /// Confirm reward received by the rewarded user
  Future<void> confirmRewardReceived(String fulfillmentId, String rewardedId) async {
    try {
      final fulfillmentDoc = await _firestore
          .collection('reward_fulfillments')
          .doc(fulfillmentId)
          .get();

      if (!fulfillmentDoc.exists) {
        throw AppError.notFound('Fulfillment not found');
      }

      final fulfillment = RewardFulfillment.fromFirestore(fulfillmentDoc);

      // Validate that the user is the rewarded
      if (fulfillment.rewardedId != rewardedId) {
        throw AppError.permission('Only the rewarded user can confirm receipt');
      }

      // Check if already confirmed
      if (fulfillment.status == FulfillmentStatus.confirmed) {
        throw AppError.state('Reward already confirmed');
      }

      // Check if reward was fulfilled first
      if (fulfillment.status != FulfillmentStatus.fulfilled) {
        throw AppError.state('Reward must be fulfilled before confirmation');
      }

      // Update fulfillment status
      final updatedFulfillment = fulfillment.copyWith(
        status: FulfillmentStatus.confirmed,
        confirmedAt: DateTime.now(),
      );

      await _firestore
          .collection('reward_fulfillments')
          .doc(fulfillmentId)
          .update(updatedFulfillment.toFirestore());

      // Award karma points to rewarder (if not the same user)
      if (fulfillment.rewarderId != fulfillment.rewardedId) {
        await _awardKarmaPoints(fulfillment.rewarderId);
        
        // Send notification to rewarder about karma earned
        await _notificationService.createKarmaEarnedNotification(
          userId: fulfillment.rewarderId,
          rewardTitle: fulfillment.rewardTitle,
          rewarderName: 'You', // The rewarder is earning karma for themselves
        );
      }

      // Update notification status
      await _notificationService.updateNotificationStatus(
        fulfillmentId,
        NotificationStatus.read,
      );

    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError.network('Failed to confirm reward receipt: $e');
    }
  }

  /// Cancel reward fulfillments when a bet fails
  Future<void> cancelRewardFulfillments(String betId) async {
    try {
      final fulfillmentsQuery = await _firestore
          .collection('reward_fulfillments')
          .where('betId', isEqualTo: betId)
          .where('status', whereIn: ['pending', 'fulfilled'])
          .get();

      if (fulfillmentsQuery.docs.isEmpty) {
        return; // No fulfillments to cancel
      }

      final batch = _firestore.batch();
      final now = DateTime.now();

      for (final doc in fulfillmentsQuery.docs) {
        final fulfillment = RewardFulfillment.fromFirestore(doc);
        final updatedFulfillment = fulfillment.copyWith(
          status: FulfillmentStatus.cancelled,
          cancelledAt: now,
        );

        batch.update(doc.reference, updatedFulfillment.toFirestore());
      }

      await batch.commit();

    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError.network('Failed to cancel reward fulfillments: $e');
    }
  }

  /// Get pending fulfillments for a user (rewards they need to fulfill)
  Future<List<RewardFulfillment>> getPendingFulfillments(String userId) async {
    try {
      final query = await _firestore
          .collection('reward_fulfillments')
          .where('rewarderId', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .orderBy('createdAt', descending: true)
          .get();

      return query.docs
          .map((doc) => RewardFulfillment.fromFirestore(doc))
          .toList();

    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError.network('Failed to get pending fulfillments: $e');
    }
  }

  /// Get fulfillments to confirm for a user (rewards they need to confirm receipt)
  Future<List<RewardFulfillment>> getFulfillmentsToConfirm(String userId) async {
    try {
      final query = await _firestore
          .collection('reward_fulfillments')
          .where('rewardedId', isEqualTo: userId)
          .where('status', isEqualTo: 'fulfilled')
          .orderBy('fulfilledAt', descending: true)
          .get();

      return query.docs
          .map((doc) => RewardFulfillment.fromFirestore(doc))
          .toList();

    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError.network('Failed to get fulfillments to confirm: $e');
    }
  }

  /// Award karma points to a user with retry logic
  Future<void> _awardKarmaPoints(String userId) async {
    const maxRetries = 3;
    const retryDelay = Duration(seconds: 1);

    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        // Get current user
        final user = await _userRepository.getUser(userId);
        if (user == null) {
          throw AppError.notFound('User not found');
        }

        // Calculate new karma points (capped at 9999)
        final currentKarma = user.karmaPoints;
        final newKarma = (currentKarma + 1).clamp(0, 9999);

        // Update user karma points
        await _userRepository.updateUser(
          userId,
          displayName: null,
          photoUrl: null,
          karmaPoints: newKarma,
        );

        return; // Success, exit retry loop

      } catch (e) {
        if (attempt == maxRetries) {
          // Final attempt failed
          if (e is AppError) rethrow;
          throw AppError.network('Failed to award karma points after $maxRetries attempts: $e');
        }

        // Wait before retry
        await Future.delayed(retryDelay * attempt);
      }
    }
  }
} 