import 'package:cloud_firestore/cloud_firestore.dart';

class CheckinRecord {
  final String id;
  final String betId;
  final String userId;
  final Timestamp timestamp;
  final bool usedJoker;
  final bool inGracePeriod;

  CheckinRecord({
    required this.id,
    required this.betId,
    required this.userId,
    required this.timestamp,
    this.usedJoker = false,
    this.inGracePeriod = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'betId': betId,
    'userId': userId,
    'timestamp': timestamp,
    'usedJoker': usedJoker,
    'inGracePeriod': inGracePeriod,
  };

  factory CheckinRecord.fromMap(Map<String, dynamic> map) => CheckinRecord(
    id: map['id'] as String,
    betId: map['betId'] as String,
    userId: map['userId'] as String,
    timestamp: map['timestamp'] as Timestamp,
    usedJoker: map['usedJoker'] as bool? ?? false,
    inGracePeriod: map['inGracePeriod'] as bool? ?? false,
  );

  CheckinRecord copyWith({
    String? id,
    String? betId,
    String? userId,
    Timestamp? timestamp,
    bool? usedJoker,
    bool? inGracePeriod,
  }) => CheckinRecord(
    id: id ?? this.id,
    betId: betId ?? this.betId,
    userId: userId ?? this.userId,
    timestamp: timestamp ?? this.timestamp,
    usedJoker: usedJoker ?? this.usedJoker,
    inGracePeriod: inGracePeriod ?? this.inGracePeriod,
  );
} 