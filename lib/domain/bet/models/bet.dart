import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/validation.dart';

/// Frequency of bet check-ins
enum BetFrequency {
  /// Daily check-ins
  daily,

  /// Weekly check-ins
  weekly,
}

/// Category of bet
enum BetCategory {
  /// Routine and habits
  routine,

  /// Nutrition and diet
  nutrition,

  /// Wellness and fitness
  wellness,

  /// Finances and money
  finances,

  /// Creativity and learning
  creativity,
}

/// Visibility of bet
enum BetVisibility {
  /// Public bet (visible to all)
  public,

  /// Private bet (visible only to creator/participant)
  private,
}

/// Status of bet
enum BetStatus {
  /// Bet is waiting for a participant
  pending,

  /// Bet is active and being tracked
  active,

  /// Bet was completed successfully
  completed,

  /// Bet was failed
  failed,
}

/// Represents a bet in the app
class Bet {
  /// Unique identifier
  final String id;

  /// ID of the user who created the bet
  final String creatorId;

  /// ID of the user who is participating in the bet
  /// Null for invite bets, set to userId for self-bets
  final String? participantId;

  /// The challenge text describing the bet
  final String challengeText;

  /// Category of the bet
  final BetCategory category;

  /// Frequency of check-ins
  final BetFrequency frequency;

  /// Duration of the bet in weeks
  final int durationInWeeks;

  /// Current status of the bet
  final BetStatus status;

  /// Visibility of the bet
  final BetVisibility visibility;

  /// When the bet was activated
  final DateTime activatedAt;

  /// When the bet was created
  final DateTime createdAt;

  /// When the bet was completed
  final DateTime? completedAt;

  /// When the bet was failed
  final DateTime? failedAt;

  /// Current streak count
  final int streakCount;

  /// Number of successful check-ins (excluding jokers)
  final int completionCount;

  /// Number of jokers remaining
  final int jokerCount;

  /// When the last check-in was performed
  final DateTime? lastCheckIn;

  /// Number of rewards
  final int rewardCount;

  /// Whether the bet has been joined
  final bool isJoined;

  /// Start of current time window
  final DateTime windowStart;

  /// End of current time window
  final DateTime windowEnd;

  /// Start of next time window
  final DateTime nextWindowStart;

  /// Invite code for joining
  final String? inviteCode;

  /// When the invite code expires
  final DateTime? inviteCodeExpiry;

  /// Visibility score for feed algorithm (default: 1)
  /// Higher scores increase probability of appearing in feeds
  final double visibilityScore;

  /// Location for feed filtering (default: "world")
  /// Used for future location-based feed filtering
  final String location;

  /// Create a new instance of Bet
  const Bet({
    required this.id,
    required this.creatorId,
    this.participantId,
    required this.challengeText,
    required this.category,
    required this.frequency,
    required this.durationInWeeks,
    required this.status,
    required this.visibility,
    required this.activatedAt,
    required this.createdAt,
    this.completedAt,
    this.failedAt,
    required this.streakCount,
    required this.completionCount,
    required this.jokerCount,
    this.lastCheckIn,
    required this.rewardCount,
    required this.isJoined,
    required this.windowStart,
    required this.windowEnd,
    required this.nextWindowStart,
    this.inviteCode,
    this.inviteCodeExpiry,
    this.visibilityScore = 1.0,
    this.location = 'world',
  });

  /// Create a Bet from a Firestore document
  factory Bet.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Bet(
      id: doc.id,
      creatorId: data['creatorId'] as String? ?? '',
      participantId: data['participantId'] as String?,
      challengeText: data['challengeText'] as String? ?? 'Unknown Challenge',
      category: BetCategory.values.firstWhere(
        (e) => e.toString().split('.').last == data['category'],
        orElse: () => BetCategory.routine,
      ),
      frequency: BetFrequency.values.firstWhere(
        (e) => e.toString().split('.').last == data['frequency'],
        orElse: () => BetFrequency.daily,
      ),
      durationInWeeks: data['durationInWeeks'] as int? ?? 1,
      status: BetStatus.values.firstWhere(
        (e) => e.toString().split('.').last == data['status'],
        orElse: () => BetStatus.pending,
      ),
      visibility: BetVisibility.values.firstWhere(
        (e) => e.toString().split('.').last == data['visibility'],
        orElse: () => BetVisibility.private,
      ),
      activatedAt: (data['activatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      failedAt: (data['failedAt'] as Timestamp?)?.toDate(),
      streakCount: data['streakCount'] as int? ?? 0,
      completionCount: data['completionCount'] as int? ?? 0,
      jokerCount: data['jokerCount'] as int? ?? 0,
      lastCheckIn: (data['lastCheckIn'] as Timestamp?)?.toDate(),
      rewardCount: data['rewardCount'] as int? ?? 0,
      isJoined: data['isJoined'] as bool? ?? false,
      windowStart: (data['windowStart'] as Timestamp?)?.toDate() ?? DateTime.now(),
      windowEnd: (data['windowEnd'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(days: 1)),
      nextWindowStart: (data['nextWindowStart'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(days: 1)),
      inviteCode: data['inviteCode'] as String?,
      inviteCodeExpiry: (data['inviteCodeExpiry'] as Timestamp?)?.toDate(),
      visibilityScore: data['visibilityScore'] as double? ?? 1.0,
      location: data['location'] as String? ?? 'world',
    );
  }

  /// Convert to Firestore data
  Map<String, dynamic> toFirestore() {
    return {
      'creatorId': creatorId,
      'participantId': participantId,
      'challengeText': challengeText,
      'category': category.toString().split('.').last,
      'frequency': frequency.toString().split('.').last,
      'durationInWeeks': durationInWeeks,
      'status': status.toString().split('.').last,
      'visibility': visibility.toString().split('.').last,
      'activatedAt': Timestamp.fromDate(activatedAt),
      'createdAt': Timestamp.fromDate(createdAt),
      if (completedAt != null) 'completedAt': Timestamp.fromDate(completedAt!),
      if (failedAt != null) 'failedAt': Timestamp.fromDate(failedAt!),
      'streakCount': streakCount,
      'completionCount': completionCount,
      'jokerCount': jokerCount,
      if (lastCheckIn != null) 'lastCheckIn': Timestamp.fromDate(lastCheckIn!),
      'rewardCount': rewardCount,
      'isJoined': isJoined,
      'windowStart': Timestamp.fromDate(windowStart),
      'windowEnd': Timestamp.fromDate(windowEnd),
      'nextWindowStart': Timestamp.fromDate(nextWindowStart),
      if (inviteCode != null) 'inviteCode': inviteCode,
      if (inviteCodeExpiry != null) 'inviteCodeExpiry': Timestamp.fromDate(inviteCodeExpiry!),
      'visibilityScore': visibilityScore,
      'location': location,
    };
  }

  /// Create a copy of this Bet with some fields replaced
  Bet copyWith({
    String? id,
    String? creatorId,
    String? participantId,
    String? challengeText,
    BetCategory? category,
    BetFrequency? frequency,
    int? durationInWeeks,
    BetStatus? status,
    BetVisibility? visibility,
    DateTime? activatedAt,
    DateTime? createdAt,
    DateTime? completedAt,
    DateTime? failedAt,
    int? streakCount,
    int? completionCount,
    int? jokerCount,
    DateTime? lastCheckIn,
    int? rewardCount,
    bool? isJoined,
    DateTime? windowStart,
    DateTime? windowEnd,
    DateTime? nextWindowStart,
    String? inviteCode,
    DateTime? inviteCodeExpiry,
    double? visibilityScore,
    String? location,
  }) {
    return Bet(
      id: id ?? this.id,
      creatorId: creatorId ?? this.creatorId,
      participantId: participantId ?? this.participantId,
      challengeText: challengeText ?? this.challengeText,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      durationInWeeks: durationInWeeks ?? this.durationInWeeks,
      status: status ?? this.status,
      visibility: visibility ?? this.visibility,
      activatedAt: activatedAt ?? this.activatedAt,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      failedAt: failedAt ?? this.failedAt,
      streakCount: streakCount ?? this.streakCount,
      completionCount: completionCount ?? this.completionCount,
      jokerCount: jokerCount ?? this.jokerCount,
      lastCheckIn: lastCheckIn ?? this.lastCheckIn,
      rewardCount: rewardCount ?? this.rewardCount,
      isJoined: isJoined ?? this.isJoined,
      windowStart: windowStart ?? this.windowStart,
      windowEnd: windowEnd ?? this.windowEnd,
      nextWindowStart: nextWindowStart ?? this.nextWindowStart,
      inviteCode: inviteCode ?? this.inviteCode,
      inviteCodeExpiry: inviteCodeExpiry ?? this.inviteCodeExpiry,
      visibilityScore: visibilityScore ?? this.visibilityScore,
      location: location ?? this.location,
    );
  }

  /// Validate bet inputs
  static void validate({
    required String challengeText,
    required BetCategory category,
    required BetFrequency frequency,
    required int durationInWeeks,
    required BetVisibility visibility,
    required int rewardCount,
    required int jokerCount,
  }) {
    // Validate challenge text
    Validation.throwIfInvalid(Validation.validateChallengeText(challengeText));

    // Validate duration
    Validation.throwIfInvalid(Validation.validateDuration(durationInWeeks));

    // Validate reward count
    Validation.throwIfInvalid(Validation.validateRewardCount(rewardCount));

    // Validate joker count
    Validation.throwIfInvalid(Validation.validateJokerCount(jokerCount));
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Bet &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          creatorId == other.creatorId &&
          participantId == other.participantId &&
          challengeText == other.challengeText &&
          category == other.category &&
          frequency == other.frequency &&
          durationInWeeks == other.durationInWeeks &&
          status == other.status &&
          visibility == other.visibility &&
          activatedAt == other.activatedAt &&
          createdAt == other.createdAt &&
          completedAt == other.completedAt &&
          failedAt == other.failedAt &&
          streakCount == other.streakCount &&
          completionCount == other.completionCount &&
          jokerCount == other.jokerCount &&
          lastCheckIn == other.lastCheckIn &&
          rewardCount == other.rewardCount &&
          isJoined == other.isJoined &&
          windowStart == other.windowStart &&
          windowEnd == other.windowEnd &&
          nextWindowStart == other.nextWindowStart &&
          inviteCode == other.inviteCode &&
          inviteCodeExpiry == other.inviteCodeExpiry &&
          visibilityScore == other.visibilityScore &&
          location == other.location;

  @override
  int get hashCode =>
      id.hashCode ^
      creatorId.hashCode ^
      participantId.hashCode ^
      challengeText.hashCode ^
      category.hashCode ^
      frequency.hashCode ^
      durationInWeeks.hashCode ^
      status.hashCode ^
      visibility.hashCode ^
      activatedAt.hashCode ^
      createdAt.hashCode ^
      completedAt.hashCode ^
      failedAt.hashCode ^
      streakCount.hashCode ^
      completionCount.hashCode ^
      jokerCount.hashCode ^
      lastCheckIn.hashCode ^
      rewardCount.hashCode ^
      isJoined.hashCode ^
      windowStart.hashCode ^
      windowEnd.hashCode ^
      nextWindowStart.hashCode ^
      inviteCode.hashCode ^
      inviteCodeExpiry.hashCode ^
      visibilityScore.hashCode ^
      location.hashCode;

  /// Get the total number of windows for this bet
  int get totalWindows {
    switch (frequency) {
      case BetFrequency.daily:
        return durationInWeeks * 7;  // 7 days per week
      case BetFrequency.weekly:
        return durationInWeeks;  // 1 window per week
    }
  }
} 