import 'package:uuid/uuid.dart';
import '../../../core/utils/date_utils.dart' as date_utils;
import '../../../core/utils/error_handling.dart';
import '../../../core/utils/validation.dart' as validation;
import '../../../core/config/app_config.dart';
import '../models/bet.dart';
import '../models/reward.dart';
import '../models/check_in.dart';
import '../models/reward_category.dart' as rc;
import '../repositories/bet_repository.dart';
import '../../user/repositories/user_repository.dart';
import 'dart:math';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Service for managing bet lifecycle and business rules
/// Focused on core operations: create, join, check-in, and rewards
class BetLifecycleService {
  final BetRepository _repository;
  final UserRepository _userRepository;
  final FirebaseAuth _auth;
  
  /// Create a new bet lifecycle service
  BetLifecycleService({
    required BetRepository repository,
    required UserRepository userRepository,
    FirebaseAuth? auth,
  })  : _repository = repository,
        _userRepository = userRepository,
        _auth = auth ?? FirebaseAuth.instance;

  /// Get the repository instance
  BetRepository get repository => _repository;

  /// Get total windows for a bet
  int _getTotalWindows(Bet bet) {
    // In debug mode with test mode enabled, use minutes
    if (AppConfig.debug.useTestMode) {
      // 1 day = 1 minute in test mode
      return bet.durationInWeeks * 7; // Convert weeks to days (minutes)
    }

    // In normal mode, calculate based on frequency
    return bet.frequency == BetFrequency.daily 
      ? bet.durationInWeeks * 7 
      : bet.durationInWeeks;
  }

  /// Get window duration based on frequency
  Duration _getWindowDuration(BetFrequency frequency) {
    // In debug mode with test mode enabled, use 1-minute windows
    if (AppConfig.debug.useTestMode) {
      return const Duration(minutes: 1);
    }

    // In normal mode, use standard durations
    return frequency == BetFrequency.daily 
      ? const Duration(hours: 24)
      : const Duration(days: 7);
  }

  /// Get start of current time window
  DateTime _getWindowStart(DateTime now, BetFrequency frequency) {
    // Convert to UTC for consistent handling
    final utcNow = now.toUtc();
    
    if (AppConfig.debug.useTestMode) {
      // In test mode, window starts at the current minute
      return DateTime.utc(utcNow.year, utcNow.month, utcNow.day, utcNow.hour, utcNow.minute);
    }

    switch (frequency) {
      case BetFrequency.daily:
        // For daily bets, window starts at midnight UTC of the current day
        return DateTime.utc(utcNow.year, utcNow.month, utcNow.day);
      case BetFrequency.weekly:
        // For weekly bets, window starts at midnight UTC of the current week's Monday
        final daysSinceMonday = utcNow.weekday - DateTime.monday;
        return DateTime.utc(utcNow.year, utcNow.month, utcNow.day - daysSinceMonday);
    }
  }

  /// Get end of current time window
  DateTime _getWindowEnd(DateTime windowStart, BetFrequency frequency) {
    if (AppConfig.debug.useTestMode) {
      // In test mode, window ends 1 minute after start
      // Add 1 second overlap to prevent gaps (1/60 of the window duration)
      return windowStart.add(const Duration(minutes: 1, seconds: 1));
    }

    switch (frequency) {
      case BetFrequency.daily:
        // For daily bets, window ends at midnight UTC of the next day
        // Add 1 minute overlap to prevent gaps (1/1440 of the window duration)
        return DateTime.utc(windowStart.year, windowStart.month, windowStart.day + 1)
            .add(const Duration(minutes: 1));
      case BetFrequency.weekly:
        // For weekly bets, window ends at midnight UTC of the next week's Monday
        // Add 1 minute overlap to prevent gaps (1/10080 of the window duration)
        return DateTime.utc(windowStart.year, windowStart.month, windowStart.day + 7)
            .add(const Duration(minutes: 1));
    }
  }

  /// Get start of next time window
  DateTime _getNextWindowStart(DateTime windowStart, BetFrequency frequency) {
    if (AppConfig.debug.useTestMode) {
      // In test mode, next window starts 1 minute after current window
      return windowStart.add(const Duration(minutes: 1));
    }

    switch (frequency) {
      case BetFrequency.daily:
        // For daily bets, next window starts at midnight UTC of the next day
        return DateTime.utc(windowStart.year, windowStart.month, windowStart.day + 1);
      case BetFrequency.weekly:
        // For weekly bets, next window starts at midnight UTC of the next week's Monday
        return DateTime.utc(windowStart.year, windowStart.month, windowStart.day + 7);
    }
  }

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
    required String initialRewardTitle,
    required rc.RewardCategory initialRewardCategory,
    String? participantId, // Optional participant ID for self-bets
  }) async {
    // In test mode, we don't need to convert duration since we're using 1 day = 1 minute
    final actualWeeks = durationInWeeks;

    // Validate inputs
    Bet.validate(
      challengeText: challengeText,
      category: category,
      frequency: frequency,
      durationInWeeks: actualWeeks,
      visibility: visibility,
      rewardCount: 1, // Start with 1 reward
      jokerCount: 0,
    );

    // Calculate time windows
    final now = DateTime.now();
    final windowStart = _getWindowStart(now, frequency);
    final windowEnd = _getWindowEnd(windowStart, frequency);
    final nextWindowStart = _getNextWindowStart(windowStart, frequency);

    // Generate invite code if this is not a self-bet
    final String? inviteCode = participantId == null ? _generateInviteCode() : null;
    final DateTime? inviteCodeExpiry = inviteCode != null 
        ? now.add(const Duration(hours: 48))
        : null;

    // Create bet
    final bet = Bet(
      id: const Uuid().v4(),
      creatorId: creatorId,
      participantId: participantId ?? creatorId, // Self-bet if no participant
      challengeText: challengeText,
      category: category,
      frequency: frequency,
      durationInWeeks: actualWeeks,
      status: participantId == null ? BetStatus.pending : BetStatus.active,
      visibility: visibility,
      activatedAt: now,
      createdAt: now,
      streakCount: 0,
      completionCount: 0,  // Start with 0 completed check-ins
      jokerCount: 0,
      rewardCount: 1,
      isJoined: participantId != null,
      windowStart: windowStart,
      windowEnd: windowEnd,
      nextWindowStart: nextWindowStart,
      inviteCode: inviteCode,
      inviteCodeExpiry: inviteCodeExpiry,
    );

    // Create initial reward
    final reward = Reward(
      id: const Uuid().v4(),
      betId: bet.id,
      userId: creatorId,
      title: initialRewardTitle,
      description: 'Initial reward for completing the challenge',
      category: initialRewardCategory,
      createdAt: now,
    );

    // Save to repository
    await _repository.createBet(bet);
    await _repository.addReward(bet.id, reward);
    
    // Update last active time for creator
    await _userRepository.updateLastActive(creatorId);
    
    return bet;
  }

  /// Generate a unique invite code
  /// Format: ADJECTIVE-NOUN-999
  String _generateInviteCode() {
    final adjectives = [
      'HAPPY', 'BRAVE', 'SMART', 'QUICK', 'WISE',
      'BOLD', 'CALM', 'FAST', 'KIND', 'PROUD'
    ];
    final nouns = [
      'PANDA', 'TIGER', 'EAGLE', 'BEAR', 'WOLF',
      'LION', 'HAWK', 'FOX', 'DEER', 'OWL'
    ];
    
    final random = Random();
    final adjective = adjectives[random.nextInt(adjectives.length)];
    final noun = nouns[random.nextInt(nouns.length)];
    final number = random.nextInt(900) + 100; // 100-999
    
    return '$adjective-$noun-$number';
  }

  /// Check if a window has expired and handle accordingly
  /// Returns true if the bet was updated (joker used or failed)
  Future<bool> _handleExpiredWindow(Bet bet) async {
    final now = DateTime.now().toUtc();
    
    print('Expired Window Debug:');
    print('  Bet ID: ${bet.id}');
    print('  Current UTC time: $now');
    print('  Window end: ${bet.windowEnd}');
    print('  Window start: ${bet.windowStart}');
    print('  Has check-in: ${bet.lastCheckIn != null}');
    print('  Joker count: ${bet.jokerCount}');
    print('  Status: ${bet.status}');
    
    // If window hasn't ended yet, nothing to do
    if (now.isBefore(bet.windowEnd)) {
      print('  Window has not ended yet');
      return false;
    }

    // Check if there was a check-in during this window
    final latestCheckIn = await _repository.getLatestCheckIn(bet.id);
    final hadCheckIn = latestCheckIn != null && 
        latestCheckIn.timestamp.isAfter(bet.windowStart) && 
        latestCheckIn.timestamp.isBefore(bet.windowEnd);
    
    print('  Latest check-in: ${latestCheckIn?.timestamp}');
    print('  Had check-in in window: $hadCheckIn');

    // If there was a check-in, window wasn't missed
    if (hadCheckIn) {
      print('  Window was not missed (had check-in)');
      return false;
    }

    // Window was missed - try to use a joker
    if (bet.jokerCount <= 0) {
      print('  No jokers left, marking bet as failed');
      // No jokers left, mark bet as failed
      final failedBet = bet.copyWith(
        status: BetStatus.failed,
        failedAt: now,
      );
      await _repository.updateBet(failedBet);
      print('  Bet marked as failed');
      return true;
    }

    // Calculate next window
    final windowDuration = _getWindowDuration(bet.frequency);
    final nextWindowEnd = date_utils.DateUtils.calculateWindowEnd(
      bet.nextWindowStart,
      windowDuration
    );
    final nextNextWindowStart = date_utils.DateUtils.calculateNextWindowStart(
      nextWindowEnd,
      windowDuration
    );

    // Create a check-in record for the joker usage
    final checkIn = CheckIn(
      id: const Uuid().v4(),
      betId: bet.id,
      userId: bet.participantId,
      timestamp: now,
      status: CheckInStatus.joker,
      windowStart: bet.windowStart,
      windowEnd: bet.windowEnd,
    );

    // Save check-in to repository
    await _repository.addCheckIn(bet.id, checkIn);

    // Use a joker for the missed window and update window times
    final updatedBet = bet.copyWith(
      jokerCount: bet.jokerCount - 1,
      streakCount: 0,  // Reset streak when using joker
      windowStart: bet.nextWindowStart,
      windowEnd: nextWindowEnd,
      nextWindowStart: nextNextWindowStart,
      lastCheckIn: now,  // Update last check-in time
    );
    await _repository.updateBet(updatedBet);
    return true;
  }

  /// Get the number of jokers to award based on streak count
  /// Returns 1 if streak is a multiple of 7, 0 otherwise
  int _getJokersToAward(int streakCount) {
    // Award 1 joker every 7 successful check-ins
    return streakCount % 7 == 0 ? 1 : 0;
  }

  /// Update bet status based on current state
  Bet _updateBetStatus(Bet bet) {
    if (bet.status != BetStatus.active) return bet;

    // Get total windows based on frequency and test mode
    final totalWindows = _getTotalWindows(bet);

    // Check completion based on actual completed check-ins, not streak
    if (bet.completionCount >= totalWindows) {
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

    // Use UTC for consistent time comparison
    final now = DateTime.now().toUtc();
    final isWithinWindow = now.isAfter(bet.windowStart) && 
                          now.isBefore(bet.windowEnd);

    // Make out-of-window check-ins explicit
    if (!isWithinWindow) {
      if (bet.jokerCount > 0) {
        throw AppError.state(
          'Check-in window is closed. You can use a joker to check in outside the window.'
        );
      } else {
        throw AppError.state(
          'Check-in window is closed. Next window opens at ${bet.nextWindowStart.hour.toString().padLeft(2, '0')}:${bet.nextWindowStart.minute.toString().padLeft(2, '0')}.'
        );
      }
    }

    // Use a transaction to ensure atomic updates
    return await _repository.runTransaction((transaction) async {
      // Re-fetch bet within transaction to ensure we have latest state
      final currentBet = await transaction.getBet(betId);
      if (currentBet == null) {
        throw AppError.notFound('Bet not found');
      }
      if (currentBet.status != BetStatus.active) {
        throw AppError.state('Can only check in to active bets');
      }

      // Check if there's already a check-in for this window
      final latestCheckIn = await transaction.getLatestCheckIn(betId);
      if (latestCheckIn != null && 
          latestCheckIn.timestamp.isAfter(currentBet.windowStart) && 
          latestCheckIn.timestamp.isBefore(currentBet.windowEnd)) {
        // Silently ignore duplicate check-in attempt
        return latestCheckIn;
      }

      // Create check-in
      final checkIn = CheckIn(
        id: const Uuid().v4(),
        betId: betId,
        userId: userId,
        timestamp: now,
        status: CheckInStatus.success,
        windowStart: currentBet.windowStart,
        windowEnd: currentBet.windowEnd,
      );

      // Calculate next window
      final windowDuration = _getWindowDuration(currentBet.frequency);
      final nextWindowEnd = date_utils.DateUtils.calculateWindowEnd(
        currentBet.nextWindowStart,
        windowDuration
      );
      final nextNextWindowStart = date_utils.DateUtils.calculateNextWindowStart(
        nextWindowEnd,
        windowDuration
      );

      // Calculate new streak and completion counts
      final newStreakCount = currentBet.streakCount + 1;
      final newCompletionCount = currentBet.completionCount + 1;
      final jokersToAward = _getJokersToAward(newStreakCount);
      final newJokerCount = min(3, currentBet.jokerCount + jokersToAward);

      // Update bet
      final updatedBet = currentBet.copyWith(
        lastCheckIn: now,
        streakCount: newStreakCount,
        completionCount: newCompletionCount,
        jokerCount: newJokerCount,
        windowStart: currentBet.nextWindowStart,
        windowEnd: nextWindowEnd,
        nextWindowStart: nextNextWindowStart,
      );

      // Check if bet is complete
      final finalBet = _updateBetStatus(updatedBet);

      // Save updates atomically
      await transaction.addCheckIn(betId, checkIn);
      await transaction.updateBet(finalBet);
      
      // Update last active time for participant
      await _userRepository.updateLastActive(userId);
      
      return checkIn;
    });
  }

  /// Add a reward to a bet
  /// 
  /// Throws [AppError] if:
  /// - Bet not found
  /// - Bet not active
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
    
    // Update last active time for reward giver
    await _userRepository.updateLastActive(userId);
    
    return reward;
  }

  /// Get a stream of updates for a specific bet
  /// 
  /// Returns a stream that emits the bet whenever it is updated
  Stream<Bet?> getBetStream(String betId) {
    return _repository.getBetStream(betId).asyncMap((bet) async {
      if (bet == null || bet.status != BetStatus.active) {
        return bet;
      }

      // Check window expiration for active bets
      final wasUpdated = await _handleExpiredWindow(bet);
      if (wasUpdated) {
        // Get the updated bet after window expiration handling
        return await _repository.getBet(betId);
      }
      return bet;
    });
  }

  /// Get a stream of public bets
  /// 
  /// Returns a stream of all public bets that are not joined by the user
  Stream<List<Bet>> getPublicBets() {
    return _repository.getPublicBets();
  }

  /// Get a stream of active bets with real-time window updates
  Stream<List<Bet>> getActiveBetsWithWindowUpdates(String userId) {
    // Get the base stream of active bets
    final betStream = _repository.getActiveBets(userId);
    
    // Create a stream controller for window updates
    final controller = StreamController<List<Bet>>();
    List<Bet>? currentBets;
    Timer? windowCheckTimer;

    // Function to handle window transitions
    Future<void> handleWindowTransition(List<Bet> bets) async {
      if (bets.isEmpty) return;
      
      final now = DateTime.now().toUtc();
      bool needsUpdate = false;
      
      print('Window Check Debug:');
      print('  Current UTC time: $now');
      print('  Number of active bets: ${bets.where((bet) => bet.status == BetStatus.active).length}');
      
      // Process all active bets
      for (final bet in bets.where((bet) => bet.status == BetStatus.active)) {
        print('  Checking bet ${bet.id}:');
        print('    Window end: ${bet.windowEnd}');
        print('    Status: ${bet.status}');
        print('    Has check-in: ${bet.lastCheckIn != null}');
        print('    Joker count: ${bet.jokerCount}');
        
        // Check for bet completion
        final totalWindows = _getTotalWindows(bet);
        if (bet.completionCount >= totalWindows) {
          print('    Bet completed!');
          final completedBet = bet.copyWith(
            status: BetStatus.completed,
            completedAt: now,
          );
          await _repository.updateBet(completedBet);
          needsUpdate = true;
          continue;
        }
        
        // Check for expired window
        if (now.isAfter(bet.windowEnd)) {
          print('    Window expired! Checking for missed check-in...');
          final wasUpdated = await _handleExpiredWindow(bet);
          if (wasUpdated) {
            print('    Bet updated after window expiration');
            needsUpdate = true;
          } else {
            print('    No update needed for expired window');
          }
        } else {
          print('    Window still active');
        }
      }
      
      // If any bet was updated, refresh the list
      if (needsUpdate) {
        print('  Refreshing bet list due to updates');
        final updatedBets = await _repository.getActiveBets(userId).first;
        currentBets = updatedBets;
        controller.add(updatedBets);
      } else {
        print('  No updates needed');
      }
    }

    // Function to set up local window check timer
    void setupWindowCheckTimer(List<Bet> bets) {
      // Cancel any existing timer
      windowCheckTimer?.cancel();
      
      // Find the next window transition time
      DateTime? nextTransition;
      for (final bet in bets) {
        if (bet.status != BetStatus.active) continue;
        
        // Check window end time
        if (bet.windowEnd.isAfter(DateTime.now().toUtc())) {
          if (nextTransition == null || bet.windowEnd.isBefore(nextTransition)) {
            nextTransition = bet.windowEnd;
          }
        }
      }
      
      if (nextTransition == null) {
        print('Window Check Debug: No active windows found');
        return;
      }
      
      // Calculate time until next check
      final now = DateTime.now().toUtc();
      final timeUntilNext = nextTransition.difference(now);
      
      print('Window Check Debug:');
      print('  Next window transition: $nextTransition');
      print('  Time until next check: ${timeUntilNext.inMinutes}m ${timeUntilNext.inSeconds % 60}s');
      
      // Set up timer to check windows
      // Check every 10 seconds if we're within 1 minute of a transition
      // Otherwise check every minute
      final checkInterval = timeUntilNext.inSeconds <= 60 
          ? const Duration(seconds: 10)
          : const Duration(minutes: 1);
      
      print('  Setting up timer with interval: ${checkInterval.inSeconds}s');
      
      windowCheckTimer = Timer.periodic(checkInterval, (timer) async {
        print('Window Check Debug: Timer tick');
        if (currentBets != null) {
          await handleWindowTransition(currentBets!);
          
          // Update next check time
          setupWindowCheckTimer(currentBets!);
        }
      });
    }
    
    // Listen to the base bet stream
    final subscription = betStream.listen((bets) {
      print('Window Check Debug: Received bet stream update');
      print('  Number of bets: ${bets.length}');
      print('  Active bets: ${bets.where((bet) => bet.status == BetStatus.active).length}');
      currentBets = bets;
      controller.add(bets);
      
      // Set up window check timer
      setupWindowCheckTimer(bets);
    });
    
    // Clean up when the stream is cancelled
    controller.onCancel = () {
      print('Window Check Debug: Stream cancelled, cleaning up');
      subscription.cancel();
      windowCheckTimer?.cancel();
    };
    
    return controller.stream;
  }

  /// Get a stream of active bets for a user
  /// This will also check for expired windows when the stream is first listened to
  Stream<List<Bet>> getActiveBets(String userId) async* {
    // First get all active bets
    final bets = await _repository.getActiveBets(userId).first;
    
    // Check each bet for expired windows
    for (final bet in bets) {
      if (bet.status == BetStatus.active) {
        await _handleExpiredWindow(bet);
      }
    }
    
    // Now yield the stream of updated bets
    yield* _repository.getActiveBets(userId);
  }

  /// Get a stream of all active bets for a user
  Stream<List<Bet>> getActiveBetsStream(String userId) {
    return _repository.getActiveBetsStream(userId).asyncMap((bets) async {
      final updatedBets = <Bet>[];
      for (final bet in bets) {
        // Check window expiration for each active bet
        final wasUpdated = await _handleExpiredWindow(bet);
        if (wasUpdated) {
          // Get the updated bet after window expiration handling
          final updatedBet = await _repository.getBet(bet.id);
          if (updatedBet != null) {
            updatedBets.add(updatedBet);
          }
        } else {
          updatedBets.add(bet);
        }
      }
      return updatedBets;
    });
  }

  /// Get a bet by invite code
  /// 
  /// Returns null if no bet is found with the given code or if the code has expired
  /// Throws AppError.permission if the current user is the creator of the bet and allowCreatorJoin is false
  Future<Bet?> getBetByInviteCode(String code, {bool allowCreatorJoin = false}) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw AppError.permission('No user signed in');
    }
    return _repository.getBetByInviteCode(
      code, 
      currentUserId: currentUser.uid,
      allowCreatorJoin: allowCreatorJoin,
    );
  }

  /// Join a bet using its invite code
  Future<Bet> joinBet(String inviteCode, {bool allowCreatorJoin = false}) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw AppError.permission('No user signed in');
      }

      // Get bet by invite code
      final bet = await _repository.getBetByInviteCode(
        inviteCode, 
        currentUserId: currentUser.uid,
        allowCreatorJoin: allowCreatorJoin,
      );
      if (bet == null) {
        throw AppError.notFound('Bet not found');
      }

      // Check if bet is active
      if (bet.status != BetStatus.active) {
        throw AppError.state('Bet is not active');
      }

      // Check if user has already joined
      if (bet.isJoined) {
        throw AppError.state('Bet is already joined');
      }
    
      // Join bet
      final updatedBet = await _repository.joinBet(bet.id, currentUser.uid);

      // Only create friendship if creator and participant are different users
      if (bet.creatorId != currentUser.uid) {
        await _userRepository.createFriendship(bet.creatorId, currentUser.uid);
      }

      return updatedBet;
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to join bet', e);
    }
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