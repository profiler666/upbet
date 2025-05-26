import 'package:cloud_firestore/cloud_firestore.dart';

class BetPreview {
  final String id;
  final String creatorId;
  final String creatorName;
  final String challengeText;
  final String category;
  final String frequency;
  final Timestamp startDate;
  final Timestamp endDate;
  final double piggyBankTotal;
  final int giftBoxCount;
  final int participantCount;
  final bool isPublic;
  final String status; // 'active', 'completed', 'failed'

  BetPreview({
    required this.id,
    required this.creatorId,
    required this.creatorName,
    required this.challengeText,
    required this.category,
    required this.frequency,
    required this.startDate,
    required this.endDate,
    required this.piggyBankTotal,
    required this.giftBoxCount,
    required this.participantCount,
    required this.isPublic,
    required this.status,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'creatorId': creatorId,
    'creatorName': creatorName,
    'challengeText': challengeText,
    'category': category,
    'frequency': frequency,
    'startDate': startDate,
    'endDate': endDate,
    'piggyBankTotal': piggyBankTotal,
    'giftBoxCount': giftBoxCount,
    'participantCount': participantCount,
    'isPublic': isPublic,
    'status': status,
  };

  factory BetPreview.fromMap(Map<String, dynamic> map) => BetPreview(
    id: map['id'] as String,
    creatorId: map['creatorId'] as String,
    creatorName: map['creatorName'] as String? ?? 'Anonymous',
    challengeText: map['challengeText'] as String,
    category: map['category'] as String,
    frequency: map['frequency'] as String,
    startDate: map['startDate'] as Timestamp,
    endDate: map['endDate'] as Timestamp,
    piggyBankTotal: (map['piggyBankTotal'] as num).toDouble(),
    giftBoxCount: map['giftBoxCount'] as int,
    participantCount: map['participantCount'] as int? ?? 1,
    isPublic: map['isPublic'] as bool? ?? true,
    status: map['status'] as String,
  );

  BetPreview copyWith({
    String? id,
    String? creatorId,
    String? creatorName,
    String? challengeText,
    String? category,
    String? frequency,
    Timestamp? startDate,
    Timestamp? endDate,
    double? piggyBankTotal,
    int? giftBoxCount,
    int? participantCount,
    bool? isPublic,
    String? status,
  }) => BetPreview(
    id: id ?? this.id,
    creatorId: creatorId ?? this.creatorId,
    creatorName: creatorName ?? this.creatorName,
    challengeText: challengeText ?? this.challengeText,
    category: category ?? this.category,
    frequency: frequency ?? this.frequency,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    piggyBankTotal: piggyBankTotal ?? this.piggyBankTotal,
    giftBoxCount: giftBoxCount ?? this.giftBoxCount,
    participantCount: participantCount ?? this.participantCount,
    isPublic: isPublic ?? this.isPublic,
    status: status ?? this.status,
  );
} 