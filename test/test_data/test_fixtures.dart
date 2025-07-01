import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/models/reward.dart';
import 'package:betpot/domain/bet/models/check_in.dart';
import 'package:betpot/core/utils/date_utils.dart';
import 'package:betpot/domain/bet/models/reward_category.dart' as rc;

/// Test fixtures for BetPot app testing
class TestFixtures {
  static final DateTime _now = DateTime.now().toUtc();
  static const String _testUserId = 'test_user_1';
  static const String _testFriendId = 'test_user_2';

  /// Create a test bet with optional overrides
  static Bet createTestBet({
    String? id,
    String? creatorId,
    String? participantId,
    String? challengeText,
    BetCategory? category,
    BetFrequency? frequency,
    int? durationInWeeks,
    BetStatus? status,
    BetVisibility? visibility,
    DateTime? createdAt,
    DateTime? activatedAt,
    int? streakCount,
    int? jokerCount,
    int? rewardCount,
    String? inviteCode,
    DateTime? inviteCodeExpiry,
    bool? isJoined,
  }) {
    final now = createdAt ?? _now;
    final windowStart = activatedAt ?? now;
    final windowDuration = (frequency ?? BetFrequency.daily) == BetFrequency.daily 
        ? const Duration(days: 1) 
        : const Duration(days: 7);
    final windowEnd = DateUtils.calculateWindowEnd(windowStart, windowDuration);
    final nextWindowStart = DateUtils.calculateNextWindowStart(windowEnd, windowDuration);

    return Bet(
      id: id ?? 'test_bet_1',
      creatorId: creatorId ?? _testUserId,
      participantId: participantId ?? _testUserId,
      challengeText: challengeText ?? 'Test challenge',
      category: category ?? BetCategory.routine,
      frequency: frequency ?? BetFrequency.daily,
      durationInWeeks: durationInWeeks ?? 1,
      status: status ?? BetStatus.active,
      visibility: visibility ?? BetVisibility.public,
      activatedAt: activatedAt ?? now,
      createdAt: now,
      completedAt: status == BetStatus.completed ? now : null,
      failedAt: status == BetStatus.failed ? now : null,
      streakCount: streakCount ?? 0,
      completionCount: 0,
      jokerCount: jokerCount ?? 0,
      lastCheckIn: null,
      rewardCount: rewardCount ?? 1,
      inviteCode: inviteCode,
      inviteCodeExpiry: inviteCodeExpiry,
      isJoined: isJoined ?? true,
      windowStart: windowStart,
      windowEnd: windowEnd,
      nextWindowStart: nextWindowStart,
    );
  }

  /// Create a test reward with optional overrides
  static Reward createTestReward({
    String? id,
    String? betId,
    String? userId,
    String? title,
    rc.RewardCategory? category,
    DateTime? createdAt,
  }) {
    return Reward(
      id: id ?? 'test_reward_1',
      betId: betId ?? 'test_bet_1',
      userId: userId ?? _testUserId,
      title: title ?? 'Test reward',
      description: 'Test reward description',
      category: category ?? rc.RewardCategory.selfCare,
      createdAt: createdAt ?? _now,
    );
  }

  /// Create a test check-in with optional overrides
  static CheckIn createTestCheckIn({
    String? id,
    String? betId,
    String? userId,
    DateTime? timestamp,
    CheckInStatus? status,
    DateTime? windowStart,
    DateTime? windowEnd,
  }) {
    final now = timestamp ?? _now;
    final windowStartTime = windowStart ?? now;
    final windowEndTime = windowEnd ?? DateUtils.calculateWindowEnd(windowStartTime, const Duration(days: 1));

    return CheckIn(
      id: id ?? 'test_checkin_1',
      betId: betId ?? 'test_bet_1',
      userId: userId ?? _testUserId,
      timestamp: now,
      status: status ?? CheckInStatus.success,
      windowStart: windowStartTime,
      windowEnd: windowEndTime,
    );
  }

  /// Create a list of test bets for different scenarios
  static List<Bet> createTestBets() {
    final now = _now;
    return [
      // Active daily bet
      createTestBet(
        id: 'active_daily_1',
        challengeText: 'Daily meditation',
        category: BetCategory.wellness,
        frequency: BetFrequency.daily,
        streakCount: 3,
        jokerCount: 2,
      ),
      // Active weekly bet
      createTestBet(
        id: 'active_weekly_1',
        challengeText: 'Weekly workout',
        category: BetCategory.routine,
        frequency: BetFrequency.weekly,
        streakCount: 2,
        jokerCount: 1,
      ),
      // Pending bet with invite code
      createTestBet(
        id: 'pending_1',
        challengeText: 'Learn to code',
        category: BetCategory.creativity,
        status: BetStatus.pending,
        inviteCode: 'HAPPY-PANDA-123',
        inviteCodeExpiry: now.add(const Duration(hours: 48)),
        isJoined: false,
      ),
      // Completed bet
      createTestBet(
        id: 'completed_1',
        challengeText: 'Read daily',
        category: BetCategory.creativity,
        status: BetStatus.completed,
        streakCount: 7,
        jokerCount: 0,
      ),
      // Failed bet
      createTestBet(
        id: 'failed_1',
        challengeText: 'No sweets',
        category: BetCategory.nutrition,
        status: BetStatus.failed,
        streakCount: 0,
        jokerCount: -1,
      ),
    ];
  }

  /// Create a list of test rewards for a bet
  static List<Reward> createTestRewards(String betId) {
    return [
      createTestReward(
        id: 'reward_1',
        betId: betId,
        title: 'Movie night',
        category: rc.RewardCategory.experience,
      ),
      createTestReward(
        id: 'reward_2',
        betId: betId,
        title: 'Spa day',
        category: rc.RewardCategory.selfCare,
      ),
      createTestReward(
        id: 'reward_3',
        betId: betId,
        title: 'New book',
        category: rc.RewardCategory.lifestyle,
      ),
    ];
  }

  /// Create a list of test check-ins for a bet
  static List<CheckIn> createTestCheckIns(String betId) {
    final now = _now;
    return [
      createTestCheckIn(
        id: 'checkin_1',
        betId: betId,
        timestamp: now.subtract(const Duration(days: 3)),
        status: CheckInStatus.success,
      ),
      createTestCheckIn(
        id: 'checkin_2',
        betId: betId,
        timestamp: now.subtract(const Duration(days: 2)),
        status: CheckInStatus.joker,
      ),
      createTestCheckIn(
        id: 'checkin_3',
        betId: betId,
        timestamp: now.subtract(const Duration(days: 1)),
        status: CheckInStatus.success,
      ),
    ];
  }
} 