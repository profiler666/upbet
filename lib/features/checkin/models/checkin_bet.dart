import 'package:cloud_firestore/cloud_firestore.dart';

class CheckinBet {
  final String id;
  final String challengeText;
  final String category;
  final String frequency;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime actualStartDate; // When the bet actually started (creation or acceptance)
  final int durationInWeeks;
  final int streakCount;
  final int jokerCount;
  final int piggyBankTotal;
  final int giftBoxCount;
  final String status;
  final DateTime? lastCheckIn;
  final DateTime currentWindowStart;
  final DateTime currentWindowEnd;
  final bool hasCheckedIn;
  final bool isFailed;
  final int jokersLeft;
  final double progressPercent;
  final bool isBetOnSelf;
  final String? participantId;

  CheckinBet({
    required this.id,
    required this.challengeText,
    required this.category,
    required this.frequency,
    required this.startDate,
    required this.endDate,
    required this.actualStartDate,
    required this.durationInWeeks,
    required this.streakCount,
    required this.jokerCount,
    required this.piggyBankTotal,
    required this.giftBoxCount,
    required this.status,
    this.lastCheckIn,
    required this.currentWindowStart,
    required this.currentWindowEnd,
    required this.hasCheckedIn,
    required this.isFailed,
    required this.jokersLeft,
    required this.progressPercent,
    required this.isBetOnSelf,
    this.participantId,
  });

  factory CheckinBet.fromFirestore(DocumentSnapshot doc, List<Map<String, dynamic>> checkins) {
    final data = doc.data() as Map<String, dynamic>;
    final now = DateTime.now().toUtc();
    final startDate = (data['startDate'] as Timestamp).toDate().toUtc();
    final endDate = (data['endDate'] as Timestamp).toDate().toUtc();
    final actualStartDate = (data['actualStartDate'] as Timestamp).toDate().toUtc();
    final frequency = data['frequency'] as String;
    final isBetOnSelf = data['isBetOnSelf'] as bool;
    
    // Calculate current window based on actual start date
    final currentWindowStart = _calculateWindowStart(actualStartDate, frequency, now);
    final currentWindowEnd = _calculateWindowEnd(currentWindowStart, frequency);
    
    // Calculate check-in status
    final hasCheckedIn = checkins.any((c) {
      final t = (c['timestamp'] as Timestamp).toDate().toUtc();
      return t.isAfter(currentWindowStart) && t.isBefore(currentWindowEnd);
    });

    // Calculate progress and failure status
    final totalWindows = _calculateTotalWindows(actualStartDate, endDate, frequency);
    final progressPercent = (checkins.length / totalWindows * 100.0).clamp(0.0, 100.0);
    
    // Calculate jokers and failure status
    int jokersLeft = data['jokerCount'] ?? 0;
    bool isFailed = false;
    
    // Check past windows
    DateTime windowStart = actualStartDate;
    while (windowStart.isBefore(now)) {
      final windowEnd = _calculateWindowEnd(windowStart, frequency);
      if (windowEnd.isAfter(now)) break;
      
      final checkedIn = checkins.any((c) {
        final t = (c['timestamp'] as Timestamp).toDate().toUtc();
        return t.isAfter(windowStart) && t.isBefore(windowEnd);
      });
      
      if (!checkedIn) {
        if (jokersLeft > 0) {
          jokersLeft--;
          // Add auto-joker check-in
          checkins.add({
            'timestamp': Timestamp.fromDate(windowEnd),
            'usedJoker': true,
            'autoUsed': true,
          });
        } else {
          isFailed = true;
          break;
        }
      }
      windowStart = windowEnd;
    }

    return CheckinBet(
      id: doc.id,
      challengeText: data['challengeText'] as String,
      category: data['category'] as String,
      frequency: frequency,
      startDate: startDate,
      endDate: endDate,
      actualStartDate: actualStartDate,
      durationInWeeks: data['durationInWeeks'] as int,
      streakCount: data['streakCount'] ?? 0,
      jokerCount: data['jokerCount'] ?? 0,
      piggyBankTotal: data['piggyBankTotal'] ?? 0,
      giftBoxCount: data['giftBoxCount'] ?? 0,
      status: data['status'] as String,
      lastCheckIn: checkins.isNotEmpty 
          ? (checkins.last['timestamp'] as Timestamp).toDate().toUtc()
          : null,
      currentWindowStart: currentWindowStart,
      currentWindowEnd: currentWindowEnd,
      hasCheckedIn: hasCheckedIn,
      isFailed: isFailed,
      jokersLeft: jokersLeft,
      progressPercent: progressPercent,
      isBetOnSelf: isBetOnSelf,
      participantId: data['participantId'] as String?,
    );
  }

  static DateTime _calculateWindowStart(DateTime startDate, String frequency, DateTime now) {
    final duration = _getDurationForFrequency(frequency);
    final diff = now.difference(startDate);
    final windowIndex = diff.inSeconds ~/ duration.inSeconds;
    return startDate.add(duration * windowIndex);
  }

  static DateTime _calculateWindowEnd(DateTime windowStart, String frequency) {
    return windowStart.add(_getDurationForFrequency(frequency));
  }

  static Duration _getDurationForFrequency(String frequency) {
    switch (frequency) {
      case 'Weekly':
        return const Duration(days: 7);
      case 'Every Minute':
        return const Duration(minutes: 1);
      default: // Daily
        return const Duration(days: 1);
    }
  }

  static int _calculateTotalWindows(DateTime startDate, DateTime endDate, String frequency) {
    final duration = _getDurationForFrequency(frequency);
    return endDate.difference(startDate).inSeconds ~/ duration.inSeconds;
  }

  bool get isActive => status == 'active' && !isFailed;
  bool get isMissed => !hasCheckedIn && currentWindowEnd.isBefore(DateTime.now().toUtc());
  Duration get timeLeft => currentWindowEnd.difference(DateTime.now().toUtc());
  bool get canCheckIn => isActive && !hasCheckedIn && !isFailed && !isMissed;
  
  // Format time left for display
  String get formattedTimeLeft {
    final duration = timeLeft;
    if (duration.isNegative) return 'Missed';
    
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (frequency == 'Every Minute') {
      return '${minutes}m ${seconds}s';
    } else if (days > 0) {
      return '${days}d ${hours}h';
    } else if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }
} 