import 'package:uuid/uuid.dart';
import '../../../core/utils/error_handling.dart';
import '../../../core/utils/validation.dart' as validation;
import '../../../core/config/app_config.dart';
import '../models/bet.dart';
import '../models/reward.dart';
import '../models/check_in.dart';
import '../models/reward_category.dart' as rc;
import '../models/feed_bet_preview.dart';
import '../repositories/bet_repository.dart';
import '../../user/repositories/user_repository.dart';
import 'dart:math';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/services/window_manager.dart';
import '../../../../core/storage/offline_queue.dart';
import 'package:flutter/foundation.dart';
import 'package:betpot/core/utils/validation.dart';
import '../../notification/services/notification_service.dart';
import 'karma_service.dart';

/// Service for managing bet lifecycle and business rules
/// Focused on core operations: create, join, check-in, and rewards
class BetLifecycleService {
  final BetRepository _repository;
  final UserRepository _userRepository;
  final FirebaseAuth _auth;
  final OfflineQueue _offlineQueue;
  final NotificationService? _notificationService;
  final KarmaService? _karmaService;
  final _uuid = const Uuid();
  DateTime? _lastTimerCheck;
  final int _timerCheckCount = 0;
  Timer? _windowCheckTimer;
  final String _userId;
  
  /// Create a new bet lifecycle service
  BetLifecycleService({
    required BetRepository repository,
    required UserRepository userRepository,
    required OfflineQueue offlineQueue,
    required String userId,
    FirebaseAuth? auth,
    NotificationService? notificationService,
    KarmaService? karmaService,
  })  : _repository = repository,
        _userRepository = userRepository,
        _auth = auth ?? FirebaseAuth.instance,
        _offlineQueue = offlineQueue,
        _notificationService = notificationService,
        _karmaService = karmaService,
        _userId = userId {
    debugPrint('''
🔄 Initializing BetLifecycleService:
  User ID: $_userId
  Timer Interval: Adaptive (1-5 minutes)
  Repository: ${repository.runtimeType}
  User Repository: ${userRepository.runtimeType}
  Notification Service: ${notificationService?.runtimeType ?? 'None'}
  Karma Service: ${karmaService?.runtimeType ?? 'None'}
''');
    
    // Start with a 1-minute interval
    scheduleNextCheck();
  }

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
    required String initialRewardTitle,
    required rc.RewardCategory initialRewardCategory,
    required BetVisibility visibility,
    String? participantId,
  }) async {
    debugPrint('''
🎲 Creating bet:
  Creator: $creatorId
  Participant: ${participantId ?? 'None (invite bet)'}
  Challenge: $challengeText
  Category: $category
  Frequency: $frequency
  Duration: $durationInWeeks weeks
  Visibility: $visibility
''');

    // Validate inputs
    Bet.validate(
      challengeText: challengeText,
      category: category,
      frequency: frequency,
      durationInWeeks: durationInWeeks,
      visibility: visibility,
      rewardCount: 1,  // Initial reward
      jokerCount: 0,  // Start with 0 jokers
    );

    final now = DateTime.now();
    
    // For self-bets (with participant), window starts at creation time
    // For invite bets (no participant), set window times to far future until joined
    final windowStart = participantId != null 
        ? now.toUtc()  // Start at creation time for self-bets
        : DateTime(2099, 12, 31).toUtc();  // Far future for pending bets
    
    final windowEnd = WindowManager.getWindowEnd(windowStart, frequency);
    final nextWindowStart = WindowManager.getNextWindowStart(windowStart, frequency);

    debugPrint('''
⏰ Window timing:
  Start: ${windowStart.toIso8601String()}
  End: ${windowEnd.toIso8601String()}
  Next: ${nextWindowStart.toIso8601String()}
  Type: ${participantId != null ? 'Self-bet (creation time)' : 'Invite bet (far future)'}
''');

    // Generate invite code if needed
    final String? inviteCode = participantId == null ? _generateInviteCode() : null;
    final DateTime? inviteCodeExpiry = inviteCode != null 
        ? now.add(const Duration(hours: 48))
        : null;

    if (inviteCode != null) {
      debugPrint('''
🎟️ Generated invite code:
  Code: $inviteCode
  Expires: ${inviteCodeExpiry?.toIso8601String()}
''');
    }

    // Create bet
    final bet = Bet(
      id: const Uuid().v4(),
      creatorId: creatorId,
      participantId: participantId,  // Use participantId directly - null for invite bets, userId for self-bets
      challengeText: challengeText,
      category: category,
      frequency: frequency,
      durationInWeeks: durationInWeeks,
      status: participantId == null ? BetStatus.pending : BetStatus.active,  // Active when participant is set
      visibility: visibility,
      activatedAt: now,
      createdAt: now,
      streakCount: 0,
      completionCount: 0,  // Start with 0 completions
      jokerCount: 0,  // Start with 0 jokers
      rewardCount: 1,  // Initial reward
      isJoined: participantId != null,
      windowStart: windowStart,
      windowEnd: windowEnd,
      nextWindowStart: nextWindowStart,
      inviteCode: inviteCode,
      inviteCodeExpiry: inviteCodeExpiry,
    );

    debugPrint('''
📝 Created bet:
  ID: ${bet.id}
  Status: ${bet.status}
  Is Joined: ${bet.isJoined}
  Participant: ${bet.participantId ?? 'None'}
  Invite Code: ${bet.inviteCode ?? 'None'}
''');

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

    debugPrint('''
🎁 Created initial reward:
  ID: ${reward.id}
  Title: ${reward.title}
  Category: ${reward.category}
''');

    // Save to Firestore
    await _repository.createBet(bet);
    await _repository.addReward(bet.id, reward);

    // Schedule notification reminder for self-bets
    if (bet.participantId == creatorId && _notificationService != null) {
      try {
        await _notificationService.scheduleCheckInReminder(bet, creatorId);
      } catch (e) {
        debugPrint('Warning: Failed to schedule notification for new bet ${bet.id}: $e');
        // Don't fail bet creation if notification scheduling fails
      }
    }

    debugPrint('✅ Bet and reward saved to Firestore');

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
    
    // Use WindowManager for window validation
    final windowState = WindowManager.getCurrentWindowStateWithValidation(bet);
    if (!windowState.isExpired) {
      print('  Window has not ended yet');
      return false;
    }

    // Use transaction to ensure atomic updates
    return _repository.runTransaction((transaction) async {
      // Re-fetch bet within transaction to get latest state
      final currentBet = await transaction.getBet(bet.id);
      if (currentBet == null) {
        print('  Bet not found in transaction');
        return false;
      }

      // Re-validate window state within transaction
      final currentWindowState = WindowManager.getCurrentWindowStateWithValidation(currentBet);
      if (!currentWindowState.isExpired) {
        print('  Window has not ended yet (transaction check)');
        return false;
      }

      // Check if there was a check-in during this window using WindowManager
      final latestCheckIn = await transaction.getLatestCheckIn(bet.id);
      final hadCheckIn = latestCheckIn != null && 
          WindowManager.isWithinWindow(latestCheckIn.timestamp, currentBet.windowStart, currentBet.windowEnd);

      // If there was a check-in, just update the window times
      if (hadCheckIn) {
        print('  Window expired but had check-in, updating window times');
        final nextWindowStart = WindowManager.getNextWindowStart(currentBet.windowStart, currentBet.frequency);
        final nextWindowEnd = WindowManager.getWindowEnd(nextWindowStart, currentBet.frequency);
        final nextNextWindowStart = WindowManager.getNextWindowStart(nextWindowStart, currentBet.frequency);

        final updatedBet = currentBet.copyWith(
          windowStart: nextWindowStart,
          windowEnd: nextWindowEnd,
          nextWindowStart: nextNextWindowStart,
        );
        await transaction.updateBet(updatedBet);
        
        // Schedule reminder for the new window
        await _scheduleCheckInReminder(updatedBet);
        
        return true;
      }

      // If no check-in and no jokers left, mark as failed
      if (currentBet.jokerCount <= 0) {
        print('  Window expired, no check-in, and no jokers - marking as failed');
        final failedBet = currentBet.copyWith(
          status: BetStatus.failed,
          failedAt: now,
          completionCount: currentBet.completionCount,
          jokerCount: currentBet.jokerCount,
          rewardCount: currentBet.rewardCount,
          streakCount: currentBet.streakCount,
          windowStart: currentBet.windowStart,
          windowEnd: currentBet.windowEnd,
          nextWindowStart: currentBet.nextWindowStart,
        );
        await transaction.updateBet(failedBet);
        return true;
      }

      // If no check-in but has jokers, use a joker
      print('  Window expired, no check-in, but has jokers - using joker');
      final nextWindowStart = WindowManager.getNextWindowStart(currentBet.windowStart, currentBet.frequency);
      final nextWindowEnd = WindowManager.getWindowEnd(nextWindowStart, currentBet.frequency);
      final nextNextWindowStart = WindowManager.getNextWindowStart(nextWindowStart, currentBet.frequency);

      // Create a check-in record for the joker usage
      final checkIn = CheckIn(
        id: const Uuid().v4(),
        betId: currentBet.id,
        userId: currentBet.participantId!,  // We know participantId is non-null for active bets
        timestamp: now,
        status: CheckInStatus.joker,
        windowStart: currentBet.windowStart,
        windowEnd: currentBet.windowEnd,
      );

      // Save check-in to repository
      await transaction.addCheckIn(currentBet.id, checkIn);

      // Use a joker for the missed window and update window times
      final updatedBet = currentBet.copyWith(
        jokerCount: currentBet.jokerCount - 1,
        streakCount: 0,  // Reset streak when using joker
        windowStart: nextWindowStart,
        windowEnd: nextWindowEnd,
        nextWindowStart: nextNextWindowStart,
        completionCount: currentBet.completionCount,
        rewardCount: currentBet.rewardCount,
      );
      await transaction.updateBet(updatedBet);

      // Dismiss any pending notifications for this bet
      if (_notificationService != null) {
        try {
          await _notificationService.dismissNotificationsForBet(currentBet.id);
        } catch (e) {
          debugPrint('Warning: Failed to dismiss notifications for bet ${currentBet.id}: $e');
          // Don't fail the check-in if notification dismissal fails
        }
      }
      
      // Schedule reminder for the new window
      await _scheduleCheckInReminder(updatedBet);

      return true;
    });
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
      // Clear notifications when bet is completed
      if (_notificationService != null) {
        _notificationService.clearNotificationsForBet(bet.id).catchError((e) {
          debugPrint('Warning: Failed to clear notifications for completed bet ${bet.id}: $e');
        });
      }
      
      final completedBet = bet.copyWith(
        status: BetStatus.completed,
        completedAt: DateTime.now(),
        // Explicitly preserve all other fields
        streakCount: bet.streakCount,
        jokerCount: bet.jokerCount,
        completionCount: bet.completionCount,
        rewardCount: bet.rewardCount,
        windowStart: bet.windowStart,
        windowEnd: bet.windowEnd,
        nextWindowStart: bet.nextWindowStart,
        lastCheckIn: bet.lastCheckIn,
      );

      // Handle karma system integration for completed bet
      _handleBetCompletion(completedBet);

      return completedBet;
    }

    // Check if bet has failed
    if (bet.jokerCount < 0) {
      // Clear notifications when bet is failed
      if (_notificationService != null) {
        _notificationService.clearNotificationsForBet(bet.id).catchError((e) {
          debugPrint('Warning: Failed to clear notifications for failed bet ${bet.id}: $e');
        });
      }
      
      final failedBet = bet.copyWith(
        status: BetStatus.failed,
        failedAt: DateTime.now(),
        // Explicitly preserve all other fields
        streakCount: bet.streakCount,
        jokerCount: bet.jokerCount,
        completionCount: bet.completionCount,
        rewardCount: bet.rewardCount,
        windowStart: bet.windowStart,
        windowEnd: bet.windowEnd,
        nextWindowStart: bet.nextWindowStart,
        lastCheckIn: bet.lastCheckIn,
      );

      // Handle karma system integration for failed bet
      _handleBetFailure(failedBet);

      return failedBet;
    }

    return bet;
  }

  /// Handle karma system integration when a bet is completed
  void _handleBetCompletion(Bet completedBet) {
    if (_karmaService != null) {
      _karmaService.createRewardFulfillments(completedBet.id).catchError((e) {
        debugPrint('Warning: Failed to create reward fulfillments for completed bet ${completedBet.id}: $e');
        // Don't fail the bet completion if karma system fails
      });
    }
  }

  /// Handle karma system integration when a bet fails
  void _handleBetFailure(Bet failedBet) {
    if (_karmaService != null) {
      _karmaService.cancelRewardFulfillments(failedBet.id).catchError((e) {
        debugPrint('Warning: Failed to cancel reward fulfillments for failed bet ${failedBet.id}: $e');
        // Don't fail the bet failure if karma system fails
      });
    }
  }

  /// Perform a check-in for a bet
  /// 
  /// Throws [AppError] if:
  /// - Bet not found
  /// - Bet not active
  /// - User not a participant
  /// - Check-in window expired
  /// - Network error
  Future<CheckIn> performCheckIn(String betId, String userId) async {
    try {
      // Use transaction to ensure atomic updates
      return await _repository.runTransaction((transaction) async {
        // Get current bet state within transaction
        final bet = await transaction.getBet(betId);
        if (bet == null) {
          debugPrint('Check-in Error: Bet $betId not found');
          throw AppError.notFound('Bet not found');
        }

        // Validate bet state
        if (bet.status != BetStatus.active) {
          debugPrint('Check-in Error: Bet $betId is not active (status: ${bet.status})');
          throw AppError.state('Bet is not active');
        }

        // Validate participant
        if (bet.participantId != userId) {
          debugPrint('Check-in Error: User $userId is not participant of bet $betId (participant: ${bet.participantId})');
          throw AppError.permission('User is not a participant in this bet');
        }

        // Validate window using WindowManager
        final windowState = WindowManager.getCurrentWindowStateWithValidation(bet);
        if (!windowState.isActive) {
          debugPrint('Check-in Error: Window not active for bet $betId');
          debugPrint(windowState.debugMessage);
          
          // Special handling for DST transitions
          if (windowState.isDaylightSavingsTransition) {
            debugPrint('Check-in during DST transition - allowing with 5-minute grace period');
            const gracePeriod = Duration(minutes: 5);
            final now = DateTime.now().toUtc();
            if (now.difference(windowState.windowEnd) > gracePeriod) {
              throw AppError.state('Check-in window has expired (DST transition)');
            }
          } else if (windowState.isExpired) {
            // Check if we're within a small grace period after window end
            const gracePeriod = Duration(minutes: 2);
            final now = DateTime.now().toUtc();
            if (now.difference(windowState.windowEnd) > gracePeriod) {
              throw AppError.state('Check-in window has expired');
            } else {
              debugPrint('Check-in within grace period after window end');
            }
          } else {
            throw AppError.state('Check-in window has not started yet');
          }
        }

        // Check for existing check-in in this window
        final latestCheckIn = await transaction.getLatestCheckIn(betId);
        if (latestCheckIn != null && 
            WindowManager.isWithinWindow(latestCheckIn.timestamp, bet.windowStart, bet.windowEnd)) {
          debugPrint('Check-in Error: Already checked in for window');
          debugPrint('  Last check-in: ${latestCheckIn.timestamp}');
          debugPrint('  Window start: ${bet.windowStart}');
          debugPrint('  Window end: ${bet.windowEnd}');
          throw AppError.state('Already checked in for this window');
        }

        // Create check-in record
        final now = DateTime.now().toUtc();
        final checkIn = CheckIn(
          id: _uuid.v4(),
          betId: betId,
          userId: userId,
          timestamp: now,
          status: CheckInStatus.success,
          windowStart: bet.windowStart,
          windowEnd: bet.windowEnd,
        );

        // Calculate next window times
        final nextWindowStart = WindowManager.getNextWindowStart(bet.windowStart, bet.frequency);
        final nextWindowEnd = WindowManager.getWindowEnd(nextWindowStart, bet.frequency);
        final nextNextWindowStart = WindowManager.getNextWindowStart(nextWindowStart, bet.frequency);

        // Calculate new streak and joker count
        final newStreakCount = bet.streakCount + 1;
        final jokersToAward = _getJokersToAward(newStreakCount);
        final newJokerCount = min(3, bet.jokerCount + jokersToAward); // Cap at 3 jokers

        // Update bet state
        final updatedBet = bet.copyWith(
          windowStart: nextWindowStart,
          windowEnd: nextWindowEnd,
          nextWindowStart: nextNextWindowStart,
          lastCheckIn: now,
          completionCount: bet.completionCount + 1,
          streakCount: newStreakCount,
          jokerCount: newJokerCount,
        );

        // Save both check-in and updated bet atomically
        await transaction.addCheckIn(betId, checkIn);
        await transaction.updateBet(updatedBet);

        // Dismiss any pending notifications for this bet
        if (_notificationService != null) {
          try {
            await _notificationService.dismissNotificationsForBet(betId);
          } catch (e) {
            debugPrint('Warning: Failed to dismiss notifications for bet $betId: $e');
            // Don't fail the check-in if notification dismissal fails
          }
        }

        return checkIn;
      });
    } on FirebaseException catch (e) {
      debugPrint('Check-in Firebase Error: ${e.code} - ${e.message}');
      // Handle network errors
      if (e.code == 'unavailable' || e.code == 'deadline-exceeded') {
        // Queue for offline processing
        await _queueCheckInForOffline(betId, userId);
        throw AppError.network('Network error. Check-in will be processed when online.');
      }
      rethrow;
    } catch (e) {
      debugPrint('Check-in Error: $e');
      if (e is AppError) rethrow;
      throw AppError.unknown('Failed to perform check-in: $e');
    }
  }

  /// Queue a check-in for offline processing
  Future<void> _queueCheckInForOffline(String betId, String userId) async {
    final now = DateTime.now().toUtc();
    
    // Get current bet state
    final bet = await _repository.getBet(betId);
    if (bet == null) {
      throw AppError.notFound('Bet not found while queueing offline check-in');
    }

    // Create check-in record
    final checkIn = CheckIn(
      id: _uuid.v4(),
      betId: betId,
      userId: userId,
      timestamp: now,
      status: CheckInStatus.pending,
      windowStart: bet.windowStart,
      windowEnd: bet.windowEnd,
    );

    // Queue the action with retry information
    await _offlineQueue.addAction(
      type: 'check_in',
      data: {
        'betId': betId,
        'checkIn': checkIn.toJson(),
        'isWithinWindow': WindowManager.isWithinWindow(now, bet.windowStart, bet.windowEnd),
        'retryCount': 0,
        'lastRetry': now.toIso8601String(),
      },
    );
  }

  /// Process any pending offline check-ins
  Future<void> processOfflineCheckIns() async {
    await _offlineQueue.processPendingActions((action) async {
      if (action.type != 'check_in') return;

      final data = action.data;
      final betId = data['betId'] as String;
      final checkInData = data['checkIn'] as Map<String, dynamic>;
      final isWithinWindow = data['isWithinWindow'] as bool;
      final retryCount = (data['retryCount'] as int?) ?? 0;
      final lastRetry = DateTime.parse(data['lastRetry'] as String);

      // Check retry limits
      if (retryCount >= 3) {
        throw AppError.state('Maximum retry attempts exceeded for offline check-in');
      }

      // Check retry cooldown (5 minutes)
      if (DateTime.now().difference(lastRetry) < const Duration(minutes: 5)) {
        return; // Skip for now, will retry later
      }

      try {
        // Get current bet state
        final bet = await _repository.getBet(betId);
        if (bet == null) {
          throw AppError.notFound('Bet not found during offline processing');
        }

        // Create check-in from stored data
        final checkIn = CheckIn.fromJson(checkInData);

        // Only process if still within window or has jokers
        if (isWithinWindow || bet.jokerCount > 0) {
          await performCheckIn(betId, checkIn.userId);
        } else {
          throw AppError.state('Check-in window expired and no jokers available');
        }
      } catch (e) {
        // Update retry information
        await _offlineQueue.addAction(
          type: 'check_in',
          data: {
            ...data,
            'retryCount': retryCount + 1,
            'lastRetry': DateTime.now().toIso8601String(),
          },
        );
        rethrow;
      }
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

    // Save reward (no transaction, as BetTransaction does not support addReward)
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
  }) async {
    return _repository.getSocialFeed(
      userId: userId,
      page: page,
      limit: limit,
      userLocation: userLocation,
    );
  }

  /// Get social feed bets for infinite scroll
  /// 
  /// Returns a list of public active bets for infinite scroll, excluding user's own bets,
  /// with randomization based on visibility scores. Uses cursor-based loading for
  /// efficient infinite scroll implementation.
  /// 
  /// [userId] - Current user's ID to exclude their own bets
  /// [limit] - Number of bets to load (default: 3 for lightweight loading)
  /// [lastDocument] - DocumentSnapshot of the last bet from previous load (null for first load)
  /// [userLocation] - User's location for future filtering (default: "world")
  /// 
  /// Returns a map with 'bets' and 'lastDocument' for proper cursor-based pagination
  Future<Map<String, dynamic>> getSocialFeedInfinite({
    required String userId,
    int limit = 3,
    dynamic lastDocument,
    String userLocation = 'world',
  }) async {
    return _repository.getSocialFeedInfinite(
      userId: userId,
      limit: limit,
      lastDocument: lastDocument,
      userLocation: userLocation,
    );
  }

  /// Get a stream of active bets for a user
  /// @deprecated Use getActiveBetsStream instead
  Stream<List<Bet>> getActiveBets(String userId) async* {
    debugPrint('⚠️ Using deprecated getActiveBets');
    yield* getActiveBetsStream(userId);
  }

  /// Get a stream of active bets with window updates
  /// @deprecated Use getActiveBetsStream instead
  Stream<List<Bet>> getActiveBetsWithWindowUpdates() {
    debugPrint('⚠️ Using deprecated getActiveBetsWithWindowUpdates');
    return getActiveBetsStream(_userId);
  }

  /// Get a stream of active bets for a user
  Stream<List<Bet>> getActiveBetsStream(String userId) {
    debugPrint('🔄 [LifecycleService] Getting active bets stream for user $userId');
    debugPrint('🔄 [LifecycleService] Delegating to repository.getActiveBetsStream');
    return _repository.getActiveBetsStream(userId)
        .handleError((error) {
          debugPrint('❌ [LifecycleService] Error in active bets stream: $error');
          throw error;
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
  Future<Bet> joinBet(String inviteCode, String userId) async {
    debugPrint('''
🤝 Joining bet:
  Invite Code: $inviteCode
  User ID: $userId
''');

    // Validate invite code
    final validationError = Validation.validateInviteCode(inviteCode);
    if (validationError != null) {
      debugPrint('❌ Invalid invite code: $validationError');
      throw AppError.validation(validationError);
    }

    // Get bet by invite code
    final bet = await _repository.getBetByInviteCode(
      inviteCode,
      currentUserId: userId,
    );
    if (bet == null) {
      debugPrint('❌ Bet not found or invite code expired');
      throw AppError.notFound('Bet not found or invite code expired');
    }
    if (bet.isJoined) {
      debugPrint('❌ Bet already joined');
      throw AppError.state('Bet already joined');
    }

    debugPrint('''
📝 Found bet to join:
  ID: ${bet.id}
  Creator: ${bet.creatorId}
  Challenge: ${bet.challengeText}
  Status: ${bet.status}
''');

    final now = DateTime.now();
    // Set window times when the bet is joined
    final windowStart = now.toUtc();  // Window starts at join time
    final windowEnd = WindowManager.getWindowEnd(windowStart, bet.frequency);
    final nextWindowStart = WindowManager.getNextWindowStart(windowStart, bet.frequency);

    debugPrint('''
⏰ Setting window times for joined bet:
  Start: ${windowStart.toIso8601String()}
  End: ${windowEnd.toIso8601String()}
  Next: ${nextWindowStart.toIso8601String()}
  Type: Invite bet (join time)
''');

    // Update bet
    final updatedBet = bet.copyWith(
      participantId: userId,
      isJoined: true,
      status: BetStatus.active,  // Activate the bet when joined
      inviteCode: null,
      inviteCodeExpiry: null,
      windowStart: windowStart,
      windowEnd: windowEnd,
      nextWindowStart: nextWindowStart,
    );

    debugPrint('''
📝 Updated bet for joining:
  Status: ${updatedBet.status}
  Participant: ${updatedBet.participantId}
  Is Joined: ${updatedBet.isJoined}
  Invite Code: ${updatedBet.inviteCode ?? 'Cleared'}
''');

    // Save to Firestore
    await _repository.updateBet(updatedBet);

    // Schedule notification reminder for the joining user
    if (_notificationService != null) {
      try {
        await _notificationService.scheduleCheckInReminder(updatedBet, userId);
      } catch (e) {
        debugPrint('Warning: Failed to schedule notification for joined bet ${updatedBet.id}: $e');
        // Don't fail bet joining if notification scheduling fails
      }
    }

    // Create friendship between creator and participant if they're different users
    if (bet.creatorId != userId) {
      debugPrint('''
👥 Creating friendship:
  User 1: ${bet.creatorId}
  User 2: $userId
''');
      await _userRepository.createFriendship(bet.creatorId, userId);
    }

    debugPrint('✅ Bet joined successfully');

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

    // Use transaction for atomic update
    return _repository.runTransaction((transaction) async {
      // Re-fetch bet within transaction
      final currentBet = await transaction.getBet(betId);
      if (currentBet == null) {
        throw AppError.notFound('Bet not found during joker usage');
      }

      // Re-validate state within transaction
      if (currentBet.status != BetStatus.active) {
        throw AppError.state('Bet is no longer active');
      }
      if (currentBet.jokerCount <= 0) {
        throw AppError.state('No jokers remaining');
      }

      // Create check-in record for joker usage
      final now = DateTime.now().toUtc();
      final checkIn = CheckIn(
        id: _uuid.v4(),
        betId: betId,
        userId: userId,
        timestamp: now,
        status: CheckInStatus.joker,
        windowStart: currentBet.windowStart,
        windowEnd: currentBet.windowEnd,
      );

      // Calculate next window times
      final nextWindowStart = WindowManager.getNextWindowStart(currentBet.windowStart, currentBet.frequency);
      final nextWindowEnd = WindowManager.getWindowEnd(nextWindowStart, currentBet.frequency);
      final nextNextWindowStart = WindowManager.getNextWindowStart(nextWindowStart, currentBet.frequency);

      // Update bet state
      final updatedBet = currentBet.copyWith(
        jokerCount: currentBet.jokerCount - 1,
        streakCount: 0,  // Reset streak when using joker
        windowStart: nextWindowStart,
        windowEnd: nextWindowEnd,
        nextWindowStart: nextNextWindowStart,
        completionCount: currentBet.completionCount,
        rewardCount: currentBet.rewardCount,
      );

      // Check if bet is complete
      final finalBet = _updateBetStatus(updatedBet);

      // Save both check-in and updated bet atomically
      await transaction.addCheckIn(betId, checkIn);
      await transaction.updateBet(finalBet);

      return finalBet;
    });
  }

  /// Schedule the next window check based on active bets
  /// This is called when the app resumes from background
  Future<void> scheduleNextCheck() async {
    debugPrint('⏰ [LifecycleService] Scheduling next window check');
    try {
      // Cancel existing timer if any
      _windowCheckTimer?.cancel();
      
      // Get all active bets
      debugPrint('🔍 [LifecycleService] Getting active bets for window check');
      final activeBets = await _repository.getActiveBetsStream(_userId).first;
      debugPrint('📊 [LifecycleService] Found ${activeBets.length} active bets for window check');
      
      if (activeBets.isEmpty) {
        debugPrint('📭 [LifecycleService] No active bets, scheduling check in 5 minutes');
        _windowCheckTimer = Timer(const Duration(minutes: 5), () => _onTimerTick(Timer(Duration.zero, () {})));
        return;
      }

      // Find the next window that needs checking
      final now = DateTime.now();
      DateTime? nextCheck;
      
      for (final bet in activeBets) {
        debugPrint('⏳ [LifecycleService] Checking bet ${bet.id} - Window end: ${bet.windowEnd}');
        if (bet.windowEnd.isAfter(now) && (nextCheck == null || bet.windowEnd.isBefore(nextCheck))) {
          nextCheck = bet.windowEnd;
          debugPrint('🎯 [LifecycleService] Found earlier window end: $nextCheck');
        }
      }

      if (nextCheck != null) {
        final delay = nextCheck.difference(now);
        debugPrint('⏰ [LifecycleService] Scheduling next check in ${delay.inMinutes} minutes');
        _windowCheckTimer = Timer(delay, () => _onTimerTick(Timer(Duration.zero, () {})));
      } else {
        debugPrint('⏰ [LifecycleService] No future windows found, scheduling check in 5 minutes');
        _windowCheckTimer = Timer(const Duration(minutes: 5), () => _onTimerTick(Timer(Duration.zero, () {})));
      }
    } catch (e) {
      debugPrint('❌ [LifecycleService] Error scheduling next check: $e');
      // Schedule a retry in 5 minutes if there's an error
      _windowCheckTimer = Timer(const Duration(minutes: 5), () => _onTimerTick(Timer(Duration.zero, () {})));
    }
  }

  void _onTimerTick(Timer timer) {
    debugPrint('⏰ [LifecycleService] Window check timer tick');
    _checkActiveBets().then((_) {
      debugPrint('✅ [LifecycleService] Window check completed, scheduling next check');
      scheduleNextCheck();
    }).catchError((error) {
      debugPrint('❌ [LifecycleService] Error during window check: $error');
      // Schedule a retry in 5 minutes if there's an error
      _windowCheckTimer = Timer(const Duration(minutes: 5), () => _onTimerTick(Timer(Duration.zero, () {})));
    });
  }

  /// Check all active bets for window expiration
  Future<void> _checkActiveBets() async {
    debugPrint('🔍 [LifecycleService] Checking all active bets');
    try {
      final activeBets = await _repository.getActiveBetsStream(_userId).first;
      debugPrint('📊 [LifecycleService] Found ${activeBets.length} active bets to check');
      
      for (final bet in activeBets) {
        debugPrint('⏳ [LifecycleService] Checking bet ${bet.id} - Window end: ${bet.windowEnd}');
        final windowState = WindowManager.getCurrentWindowStateWithValidation(bet);
        if (windowState.isExpired) {
          debugPrint('⚠️ [LifecycleService] Found expired window for bet ${bet.id}, handling now');
          await WindowManager.handleWindowExpiration(bet, _repository);
        }
      }
    } catch (e) {
      debugPrint('❌ [LifecycleService] Error checking active bets: $e');
      rethrow;
    }
  }

  /// Cancel the window check timer
  /// This is called when the app goes to background
  void cancelWindowCheckTimer() {
    _windowCheckTimer?.cancel();
    _windowCheckTimer = null;
  }

  /// Get timer statistics
  Map<String, dynamic> getTimerStats() {
    return {
      'lastCheck': _lastTimerCheck?.toIso8601String(),
      'checkCount': _timerCheckCount,
      'isTimerActive': _windowCheckTimer?.isActive ?? false,
      'windowManagerStats': WindowManager.getMonitoringStats(),
    };
  }

  /// Dispose of resources
  void dispose() {
    debugPrint('''
🛑 Disposing BetLifecycleService:
  Timer Checks: $_timerCheckCount
  Last Check: ${_lastTimerCheck?.toIso8601String()}
  Timer Active: ${_windowCheckTimer?.isActive ?? false}
''');
    cancelWindowCheckTimer();
  }

  /// Schedule check-in reminder for a bet (called when bet becomes active or window transitions)
  Future<void> _scheduleCheckInReminder(Bet bet) async {
    if (_notificationService != null) {
      try {
        await _notificationService.scheduleCheckInReminder(bet, _userId);
        debugPrint('✅ Scheduled check-in reminder for bet ${bet.id}');
      } catch (e) {
        debugPrint('⚠️ Failed to schedule check-in reminder for bet ${bet.id}: $e');
      }
    }
  }
} 