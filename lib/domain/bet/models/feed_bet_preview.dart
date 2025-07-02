import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:betpot/domain/bet/models/bet.dart';

/// Lightweight model for bet previews in social feed
/// Contains only essential data needed for feed display
/// Reduces data transfer and improves performance
class FeedBetPreview {
  final String id;
  final String challengeText;
  final BetCategory category;
  final BetFrequency frequency;
  final int durationInWeeks;
  final int rewardCount;
  final String creatorId;
  final DateTime createdAt;
  final double visibilityScore;
  final String location;
  final int completionCount;

  const FeedBetPreview({
    required this.id,
    required this.challengeText,
    required this.category,
    required this.frequency,
    required this.durationInWeeks,
    required this.rewardCount,
    required this.creatorId,
    required this.createdAt,
    this.visibilityScore = 1.0,
    this.location = 'world',
    this.completionCount = 0,
  });

  /// Create from Firestore document
  factory FeedBetPreview.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return FeedBetPreview(
      id: doc.id,
      challengeText: data['challengeText'] ?? '',
      category: BetCategory.values.firstWhere(
        (e) => e.name == data['category'],
        orElse: () => BetCategory.routine,
      ),
      frequency: BetFrequency.values.firstWhere(
        (e) => e.name == data['frequency'],
        orElse: () => BetFrequency.daily,
      ),
      durationInWeeks: data['durationInWeeks'] ?? 1,
      rewardCount: data['rewardCount'] ?? 0,
      creatorId: data['creatorId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      visibilityScore: (data['visibilityScore'] ?? 1.0).toDouble(),
      location: data['location'] ?? 'world',
      completionCount: data['completionCount'] ?? 0,
    );
  }

  /// Convert to Firestore data
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'challengeText': challengeText,
      'category': category.name,
      'frequency': frequency.name,
      'durationInWeeks': durationInWeeks,
      'rewardCount': rewardCount,
      'creatorId': creatorId,
      'createdAt': Timestamp.fromDate(createdAt),
      'visibilityScore': visibilityScore,
      'location': location,
      'completionCount': completionCount,
    };
  }

  /// Create a copy with modified fields
  FeedBetPreview copyWith({
    String? id,
    String? challengeText,
    BetCategory? category,
    BetFrequency? frequency,
    int? durationInWeeks,
    int? rewardCount,
    String? creatorId,
    DateTime? createdAt,
    double? visibilityScore,
    String? location,
    int? completionCount,
  }) {
    return FeedBetPreview(
      id: id ?? this.id,
      challengeText: challengeText ?? this.challengeText,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      durationInWeeks: durationInWeeks ?? this.durationInWeeks,
      rewardCount: rewardCount ?? this.rewardCount,
      creatorId: creatorId ?? this.creatorId,
      createdAt: createdAt ?? this.createdAt,
      visibilityScore: visibilityScore ?? this.visibilityScore,
      location: location ?? this.location,
      completionCount: completionCount ?? this.completionCount,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FeedBetPreview &&
        other.id == id &&
        other.challengeText == challengeText &&
        other.category == category &&
        other.frequency == frequency &&
        other.durationInWeeks == durationInWeeks &&
        other.rewardCount == rewardCount &&
        other.creatorId == creatorId &&
        other.createdAt == createdAt &&
        other.visibilityScore == visibilityScore &&
        other.location == location &&
        other.completionCount == completionCount;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      challengeText,
      category,
      frequency,
      durationInWeeks,
      rewardCount,
      creatorId,
      createdAt,
      visibilityScore,
      location,
      completionCount,
    );
  }

  @override
  String toString() {
    return 'FeedBetPreview(id: $id, challengeText: $challengeText, category: $category, frequency: $frequency, durationInWeeks: $durationInWeeks, rewardCount: $rewardCount, creatorId: $creatorId, createdAt: $createdAt, visibilityScore: $visibilityScore, location: $location, completionCount: $completionCount)';
  }
} 