import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/models/reward.dart';
import 'package:betpot/domain/bet/models/check_in.dart';
import 'package:betpot/domain/bet/models/reward_fulfillment.dart';
import 'package:betpot/domain/bet/models/feed_bet_preview.dart';

/// Core repository interface for bet operations
/// Kept minimal but maintainable for a solid app
abstract class BetRepository {
  /// Get a bet by ID
  Future<Bet?> getBet(String id);

  /// Create a new bet
  Future<void> createBet(Bet bet);

  /// Update an existing bet
  Future<void> updateBet(Bet bet);

  /// Add a reward to a bet
  Future<void> addReward(String betId, Reward reward);

  /// Add a check-in to a bet
  Future<void> addCheckIn(String betId, CheckIn checkIn);

  /// Get rewards for a bet
  Stream<List<Reward>> getRewards(String betId);

  /// Get active bets for a user
  Stream<List<Bet>> getActiveBets(String userId);

  /// Get completed bets for a user
  Stream<List<Bet>> getCompletedBets(String userId);

  /// Get failed bets for a user
  Stream<List<Bet>> getFailedBets(String userId);

  /// Get public bets
  /// 
  /// Returns a stream of all public bets that are not joined by any user
  Stream<List<Bet>> getPublicBets();

  /// Get social feed bets for a user
  /// 
  /// Returns a paginated list of public active bets, excluding user's own bets,
  /// with randomization based on visibility scores. Optimized for lightweight,
  /// scalable feed loading.
  /// 
  /// [userId] - Current user's ID to exclude their own bets
  /// [page] - Page number for pagination (0-based)
  /// [limit] - Number of bets per page (default: 3 for lightweight loading)
  /// [userLocation] - User's location for future filtering (default: "world")
  Future<List<Bet>> getSocialFeed({
    required String userId,
    int page = 0,
    int limit = 3,
    String userLocation = 'world',
  });

  /// Get social feed bets for infinite scroll
  /// 
  /// Returns a list of lightweight bet previews for infinite scroll, excluding user's own bets.
  /// Uses true cursor-based pagination with DocumentSnapshot for efficient, scalable loading.
  /// 
  /// [userId] - Current user's ID to exclude their own bets
  /// [limit] - Number of bets to load (default: 3 for lightweight loading)
  /// [lastDocument] - DocumentSnapshot of the last bet from previous load (null for first load)
  /// [userLocation] - User's location for future filtering (default: "world")
  /// 
  /// Returns a map with 'bets' (FeedBetPreview list) and 'lastDocument' for proper cursor-based pagination
  Future<Map<String, dynamic>> getSocialFeedInfinite({
    required String userId,
    int limit = 3,
    dynamic lastDocument, // DocumentSnapshot from Firestore
    String userLocation = 'world',
  });

  /// Get a bet by invite code
  /// 
  /// Returns null if no bet is found with the given code or if the code has expired
  /// Throws AppError.permission if the current user is the creator of the bet and allowCreatorJoin is false
  Future<Bet?> getBetByInviteCode(String code, {
    required String currentUserId,
    bool allowCreatorJoin = false,
  });

  /// Get the latest check-in for a bet
  /// 
  /// Returns null if no check-ins exist
  Future<CheckIn?> getLatestCheckIn(String betId);

  /// Stream check-ins for a bet
  /// 
  /// Returns a stream of all check-ins for the bet, ordered by timestamp
  Stream<List<CheckIn>> watchBetCheckIns(String betId);

  /// Get a stream of updates for a specific bet
  /// 
  /// Returns a stream that emits the bet whenever it is updated
  Stream<Bet?> getBetStream(String betId);

  /// Join a bet by updating its participant ID
  /// 
  /// Throws [AppError] if:
  /// - Bet not found
  /// - Bet not active
  /// - Bet already joined
  /// - Network error
  Future<Bet> joinBet(String betId, String userId);

  /// Force an immediate refresh of a bet in the stream
  /// This is used to trigger immediate UI updates after operations
  /// like check-ins or window transitions
  Future<void> forceRefreshBet(Bet bet);

  /// Get a stream of all active bets for a user
  Stream<List<Bet>> getActiveBetsStream(String userId);

  /// Run a transaction for atomic updates
  Future<T> runTransaction<T>(Future<T> Function(BetTransaction transaction) action);

  /// Update the last active timestamp for a user
  /// This is used to track user activity and handle offline/online transitions
  Future<void> updateUserLastActive(String userId);

  // Reward Fulfillment Methods

  /// Create a new reward fulfillment
  Future<void> createRewardFulfillment(RewardFulfillment fulfillment);

  /// Get a reward fulfillment by ID
  Future<RewardFulfillment?> getRewardFulfillment(String fulfillmentId);

  /// Update a reward fulfillment
  Future<void> updateRewardFulfillment(RewardFulfillment fulfillment);

  /// Get all reward fulfillments for a bet
  Stream<List<RewardFulfillment>> getRewardFulfillments(String betId);

  /// Get reward fulfillments by rewarder (user who needs to fulfill)
  Stream<List<RewardFulfillment>> getRewardFulfillmentsByRewarder(String rewarderId);

  /// Get reward fulfillments by rewarded (user who needs to confirm)
  Stream<List<RewardFulfillment>> getRewardFulfillmentsByRewarded(String rewardedId);
}

/// Interface for bet transactions
abstract class BetTransaction {
  /// Get a bet within the transaction
  Future<Bet?> getBet(String betId);
  
  /// Get the latest check-in within the transaction
  Future<CheckIn?> getLatestCheckIn(String betId);
  
  /// Add a check-in within the transaction
  Future<void> addCheckIn(String betId, CheckIn checkIn);
  
  /// Update a bet within the transaction
  Future<void> updateBet(Bet bet);
} 