import 'package:cloud_firestore/cloud_firestore.dart';

/// Check-in status enum
enum CheckInStatus {
  /// Check-in was successful (within time window)
  success,

  /// Check-in used a joker (outside time window)
  joker,

  /// Check-in is pending offline processing
  pending,
}

/// Check-in model representing a check-in for a bet
class CheckIn {
  /// Unique identifier
  final String id;

  /// ID of the bet this check-in belongs to
  final String betId;

  /// ID of the user who performed the check-in
  final String userId;

  /// When the check-in was performed
  final DateTime timestamp;

  /// Status of the check-in
  final CheckInStatus status;

  /// Start of the time window
  final DateTime windowStart;

  /// End of the time window
  final DateTime windowEnd;

  /// Create a new instance of CheckIn
  const CheckIn({
    required this.id,
    required this.betId,
    required this.userId,
    required this.timestamp,
    required this.status,
    required this.windowStart,
    required this.windowEnd,
  });

  /// Create a CheckIn from a Firestore document
  factory CheckIn.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CheckIn(
      id: doc.id,
      betId: data['betId'] as String? ?? '',
      userId: data['userId'] as String? ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: CheckInStatus.values.firstWhere(
        (e) => e.toString().split('.').last == data['status'],
        orElse: () => CheckInStatus.success,
      ),
      windowStart: (data['windowStart'] as Timestamp?)?.toDate() ?? DateTime.now(),
      windowEnd: (data['windowEnd'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(days: 1)),
    );
  }

  /// Convert to Firestore data
  Map<String, dynamic> toFirestore() {
    return {
      'betId': betId,
      'userId': userId,
      'timestamp': Timestamp.fromDate(timestamp),
      'status': status.toString().split('.').last,
      'windowStart': Timestamp.fromDate(windowStart),
      'windowEnd': Timestamp.fromDate(windowEnd),
    };
  }

  /// Create a copy of this CheckIn with some fields replaced
  CheckIn copyWith({
    String? id,
    String? betId,
    String? userId,
    DateTime? timestamp,
    CheckInStatus? status,
    DateTime? windowStart,
    DateTime? windowEnd,
  }) {
    return CheckIn(
      id: id ?? this.id,
      betId: betId ?? this.betId,
      userId: userId ?? this.userId,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      windowStart: windowStart ?? this.windowStart,
      windowEnd: windowEnd ?? this.windowEnd,
    );
  }

  /// Check if check-in was successful
  bool get isSuccessful => status == CheckInStatus.success;

  /// Check if check-in used a joker
  bool get usedJoker => status == CheckInStatus.joker;

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'betId': betId,
      'userId': userId,
      'timestamp': timestamp.toUtc().millisecondsSinceEpoch,
      'status': status.toString(),
      'windowStart': windowStart.toUtc().millisecondsSinceEpoch,
      'windowEnd': windowEnd.toUtc().millisecondsSinceEpoch,
    };
  }

  /// Create from JSON
  factory CheckIn.fromJson(Map<String, dynamic> json) {
    return CheckIn(
      id: json['id'] as String,
      betId: json['betId'] as String,
      userId: json['userId'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int).toUtc(),
      status: CheckInStatus.values.firstWhere(
        (e) => e.toString() == json['status'] as String,
      ),
      windowStart: DateTime.fromMillisecondsSinceEpoch(json['windowStart'] as int).toUtc(),
      windowEnd: DateTime.fromMillisecondsSinceEpoch(json['windowEnd'] as int).toUtc(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CheckIn &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          betId == other.betId &&
          userId == other.userId &&
          timestamp == other.timestamp &&
          status == other.status &&
          windowStart == other.windowStart &&
          windowEnd == other.windowEnd;

  @override
  int get hashCode =>
      id.hashCode ^
      betId.hashCode ^
      userId.hashCode ^
      timestamp.hashCode ^
      status.hashCode ^
      windowStart.hashCode ^
      windowEnd.hashCode;
} 