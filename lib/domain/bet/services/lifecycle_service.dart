import 'package:uuid/uuid.dart';
import '../../../core/utils/date_utils.dart' as date_utils;
import '../../../core/utils/error_handling.dart';
import '../../../core/utils/validation.dart' as validation;
import '../models/bet.dart';
import '../models/reward.dart';
import '../models/check_in.dart';
import '../models/reward_category.dart' as rc;
import '../repositories/bet_repository.dart';

/// Service for managing bet lifecycle and business rules
/// Focused on core operations: create, join, check-in, and rewards
class BetLifecycleService {
  final BetRepository _repository;
  
  /// Create a new bet lifecycle service
  const BetLifecycleService({
    required BetRepository repository,
  }) : _repository = repository;

  /// Get the repository instance
  BetRepository get repository => _repository;

  /// Create a new bet
  /// 
  /// Throws [AppError] if:
  /// - Validation fails
  /// - Network error
  Future<Bet> createBet({
    required String creatorId,
    required String challengeText,
    required BetCategory category,
    required BetFrequency frequency,
    required int durationInWeeks,
    required BetVisibility visibility,
  }) async {
    // Validate inputs
    Bet.validate(
      challengeText: challengeText,
      category: category,
      frequency: frequency,
      durationInWeeks: durationInWeeks,
      visibility: visibility,
      rewardCount: 0,
      jokerCount: 3,
    );

    // Calculate time windows
    final now = DateTime.now();
    final windowStart = _getWindowStart(now, frequency);
    final windowEnd = _getWindowEnd(windowStart, frequency);
    final nextWindowStart = _getNextWindowStart(windowStart, frequency);

    // Create bet
    final bet = Bet(
      id: const Uuid().v4(),
      creatorId: creatorId,
      participantId: creatorId, // Creator is initial participant
      challengeText: challengeText,
      category: category,
      frequency: frequency,
      durationInWeeks: durationInWeeks,
      status: BetStatus.active,
      visibility: visibility,
      activatedAt: now,
      createdAt: now,
      streakCount: 0,
      jokerCount: 3, // Start with 3 jokers
      rewardCount: 0,
      isJoined: true,
      windowStart: windowStart,
      windowEnd: windowEnd,
      nextWindowStart: nextWindowStart,
      lastCheckIn: null,
      completedAt: null,
      failedAt: null,
    );

    // Save to repository
    await _repository.createBet(bet);
    return bet;
  }

  /// Perform a check-in for a bet
  /// 
  /// Throws [AppError] if:
  /// - Bet not found
  /// - Bet not active
  /// - User not participant
  /// - Network error
  Future<CheckIn> performCheckIn(String betId, String userId) async {
    // Get and validate bet
    final bet = await _repository.getBet(betId);
    if (bet == null) {
      throw AppError.notFound('Bet not found');
    }
    if (bet.status != BetStatus.active) {
      throw AppError.state('Can only check in to active bets');
    }
    if (bet.participantId != userId) {
      throw AppError.permission('Only the participant can check in');
    }

    final now = DateTime.now();
    final isWithinWindow = now.isAfter(bet.windowStart) && 
                          now.isBefore(bet.windowEnd);

    // Create check-in
    final checkIn = CheckIn(
      id: const Uuid().v4(),
      betId: betId,
      userId: userId,
      timestamp: now,
      status: isWithinWindow ? CheckInStatus.success : CheckInStatus.joker,
      windowStart: bet.windowStart,
      windowEnd: bet.windowEnd,
    );

    // Calculate next window
    final windowDuration = bet.frequency == BetFrequency.daily 
      ? const Duration(hours: 24)
      : const Duration(days: 7);
    final nextWindowEnd = date_utils.DateUtils.calculateWindowEnd(
      bet.nextWindowStart,
      windowDuration
    );
    final nextNextWindowStart = date_utils.DateUtils.calculateNextWindowStart(
      nextWindowEnd,
      windowDuration
    );

    // Update bet
    final updatedBet = bet.copyWith(
      lastCheckIn: now,
      streakCount: isWithinWindow ? bet.streakCount + 1 : 0,
      jokerCount: isWithinWindow ? bet.jokerCount : bet.jokerCount - 1,
      windowStart: bet.nextWindowStart,
      windowEnd: nextWindowEnd,
      nextWindowStart: nextNextWindowStart,
    );

    // Check if bet is complete or failed
    final finalBet = _updateBetStatus(updatedBet);

    // Save updates
    await _repository.updateBet(finalBet);
    return checkIn;
  }

  /// Add a reward to a bet
  /// 
  /// Throws [AppError] if:
  /// - Bet not found
  /// - Bet not active
  /// - User is participant
  /// - Network error
  Future<Reward> addReward(
    String betId,
    String userId,
    String title,
    String description,
    rc.RewardCategory category,
  ) async {
    // Validate reward
    validation.Validation.throwIfInvalid(
      validation.Validation.validateRewardTitle(title)
    );

    // Get and validate bet
    final bet = await _repository.getBet(betId);
    if (bet == null) {
      throw AppError.notFound('Bet not found');
    }
    if (bet.status != BetStatus.active) {
      throw AppError.state('Can only add rewards to active bets');
    }
    if (bet.participantId == userId) {
      throw AppError.permission('Participants cannot add rewards to their own bets');
    }

    // Create reward
    final reward = Reward(
      id: const Uuid().v4(),
      betId: betId,
      userId: userId,
      title: title,
      description: description,
      category: category,
      createdAt: DateTime.now(),
    );

    // Save reward
    await _repository.addReward(betId, reward);
    return reward;
  }

  /// Update bet status based on current state
  Bet _updateBetStatus(Bet bet) {
    if (bet.status != BetStatus.active) return bet;

    // Check if bet is complete
    final totalWindows = bet.durationInWeeks * 
      (bet.frequency == BetFrequency.daily ? 7 : 1);
    if (bet.streakCount >= totalWindows) {
      return bet.copyWith(
        status: BetStatus.completed,
        completedAt: DateTime.now(),
      );
    }

    // Check if bet has failed
    if (bet.jokerCount < 0) {
      return bet.copyWith(
        status: BetStatus.failed,
        failedAt: DateTime.now(),
      );
    }

    return bet;
  }

  /// Get start of current time window
  DateTime _getWindowStart(DateTime now, BetFrequency frequency) {
    switch (frequency) {
      case BetFrequency.daily:
        // For daily bets, window starts at midnight of the current day
        return DateTime(now.year, now.month, now.day);
      case BetFrequency.weekly:
        // For weekly bets, window starts at midnight of the current week's Monday
        final daysSinceMonday = now.weekday - DateTime.monday;
        return DateTime(now.year, now.month, now.day - daysSinceMonday);
    }
  }

  /// Get end of current time window
  DateTime _getWindowEnd(DateTime windowStart, BetFrequency frequency) {
    switch (frequency) {
      case BetFrequency.daily:
        // For daily bets, window ends at midnight of the next day
        return windowStart.add(const Duration(days: 1));
      case BetFrequency.weekly:
        // For weekly bets, window ends at midnight of the next week's Monday
        return windowStart.add(const Duration(days: 7));
    }
  }

  /// Get start of next time window
  DateTime _getNextWindowStart(DateTime windowStart, BetFrequency frequency) {
    switch (frequency) {
      case BetFrequency.daily:
        // For daily bets, next window starts at midnight of the next day
        return windowStart.add(const Duration(days: 1));
      case BetFrequency.weekly:
        // For weekly bets, next window starts at midnight of the next week's Monday
        return windowStart.add(const Duration(days: 7));
    }
  }

  /// Get a stream of updates for a specific bet
  /// 
  /// Returns a stream that emits the bet whenever it is updated
  Stream<Bet?> getBetStream(String betId) {
    return _repository.getBetStream(betId);
  }

  /// Get a stream of public bets
  /// 
  /// Returns a stream of all public bets that are not joined by the user
  Stream<List<Bet>> getPublicBets() {
    return _repository.getPublicBets();
  }

  /// Get a stream of active bets for a user
  /// 
  /// Returns a stream of all active bets where the user is the participant
  Stream<List<Bet>> getActiveBets(String userId) {
    return _repository.getActiveBets(userId);
  }

  /// Get a bet by invite code
  /// 
  /// Returns null if no bet is found with the given code or if the code has expired
  Future<Bet?> getBetByInviteCode(String code) async {
    return _repository.getBetByInviteCode(code);
  }

  /// Join a bet using its ID
  /// 
  /// Throws [AppError] if:
  /// - Bet not found
  /// - Bet not active
  /// - User already joined
  /// - Network error
  Future<Bet> joinBet(String betId, String userId) async {
    // Get and validate bet
    final bet = await _repository.getBet(betId);
    if (bet == null) {
      throw AppError.notFound('Bet not found');
    }
    if (bet.status != BetStatus.active) {
      throw AppError.state('Can only join active bets');
    }
    if (bet.participantId == userId) {
      throw AppError.state('Already joined this bet');
    }

    // Update bet
    final updatedBet = bet.copyWith(
      participantId: userId,
      isJoined: true,
    );

    // Save to repository
    await _repository.updateBet(updatedBet);
    return updatedBet;
  }

  /// Use a joker for a bet
  /// 
  /// Throws [AppError] if:
  /// - Bet not found
  /// - Bet not active
  /// - User not participant
  /// - No jokers remaining
  /// - Network error
  Future<Bet> useJoker(String betId, String userId) async {
    // Get and validate bet
    final bet = await _repository.getBet(betId);
    if (bet == null) {
      throw AppError.notFound('Bet not found');
    }
    if (bet.status != BetStatus.active) {
      throw AppError.state('Can only use jokers for active bets');
    }
    if (bet.participantId != userId) {
      throw AppError.permission('Only the participant can use jokers');
    }
    if (bet.jokerCount <= 0) {
      throw AppError.state('No jokers remaining');
    }

    // Update bet
    final updatedBet = bet.copyWith(
      jokerCount: bet.jokerCount - 1,
      streakCount: bet.streakCount + 1,
    );

    // Check if bet is complete
    final finalBet = _updateBetStatus(updatedBet);

    // Save to repository
    await _repository.updateBet(finalBet);
    return finalBet;
  }
} 