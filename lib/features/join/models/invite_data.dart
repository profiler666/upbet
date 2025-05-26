import 'package:cloud_firestore/cloud_firestore.dart';

class InviteData {
  final String betId;
  final String inviteCode;
  final String creatorId;
  final String challengeText;
  final String category;
  final String frequency;
  final Timestamp startDate;
  final Timestamp endDate;
  final double piggyBankTotal;
  final int giftBoxCount;
  final String status; // 'pending', 'accepted', 'declined'

  InviteData({
    required this.betId,
    required this.inviteCode,
    required this.creatorId,
    required this.challengeText,
    required this.category,
    required this.frequency,
    required this.startDate,
    required this.endDate,
    required this.piggyBankTotal,
    required this.giftBoxCount,
    this.status = 'pending',
  });

  Map<String, dynamic> toMap() => {
    'betId': betId,
    'inviteCode': inviteCode,
    'creatorId': creatorId,
    'challengeText': challengeText,
    'category': category,
    'frequency': frequency,
    'startDate': startDate,
    'endDate': endDate,
    'piggyBankTotal': piggyBankTotal,
    'giftBoxCount': giftBoxCount,
    'status': status,
  };

  factory InviteData.fromMap(Map<String, dynamic> map) => InviteData(
    betId: map['betId'] as String,
    inviteCode: map['inviteCode'] as String,
    creatorId: map['creatorId'] as String,
    challengeText: map['challengeText'] as String,
    category: map['category'] as String,
    frequency: map['frequency'] as String,
    startDate: map['startDate'] as Timestamp,
    endDate: map['endDate'] as Timestamp,
    piggyBankTotal: (map['piggyBankTotal'] as num).toDouble(),
    giftBoxCount: map['giftBoxCount'] as int,
    status: map['status'] as String? ?? 'pending',
  );

  InviteData copyWith({
    String? betId,
    String? inviteCode,
    String? creatorId,
    String? challengeText,
    String? category,
    String? frequency,
    Timestamp? startDate,
    Timestamp? endDate,
    double? piggyBankTotal,
    int? giftBoxCount,
    String? status,
  }) => InviteData(
    betId: betId ?? this.betId,
    inviteCode: inviteCode ?? this.inviteCode,
    creatorId: creatorId ?? this.creatorId,
    challengeText: challengeText ?? this.challengeText,
    category: category ?? this.category,
    frequency: frequency ?? this.frequency,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    piggyBankTotal: piggyBankTotal ?? this.piggyBankTotal,
    giftBoxCount: giftBoxCount ?? this.giftBoxCount,
    status: status ?? this.status,
  );
} 