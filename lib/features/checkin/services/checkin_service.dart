import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/checkin_record.dart';
import '../utils/checkin_window_utils.dart';

class CheckinService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Add a check-in record
  Future<void> addCheckin({
    required String betId,
    required bool usedJoker,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    // Get current window status
    final windowStatus = await getCurrentWindowStatus(betId);
    if (!windowStatus['isActive'] && !usedJoker) {
      throw Exception('Check-in window is closed');
    }

    if (windowStatus['hasCheckedIn']) {
      throw Exception('Already checked in for this window');
    }

    final checkinRef = _firestore.collection('checkins').doc();
    final checkin = CheckinRecord(
      id: checkinRef.id,
      betId: betId,
      userId: user.uid,
      timestamp: Timestamp.now(),
      usedJoker: usedJoker,
    );

    // Get current streak and joker info
    final betDoc = await _firestore.collection('bets').doc(betId).get();
    final betData = betDoc.data() as Map<String, dynamic>;
    final checkins = await _getCheckinsForBet(betId);
    final jokerCount = await getAvailableJokers();
    
    // Calculate new streak - reset to 0 if joker was used
    final newStreak = usedJoker ? 0 : (windowStatus['streak'] as int) + 1;
    
    // Calculate jokers earned (only if not using a joker)
    final jokersEarned = !usedJoker && newStreak > 0 && newStreak % 7 == 0 ? 1 : 0;

    // Write to Firestore in a transaction
    await _firestore.runTransaction((transaction) async {
      // Add check-in record
      transaction.set(checkinRef, checkin.toMap());

      // Update bet's checkins array and streak
      transaction.update(_firestore.collection('bets').doc(betId), {
        'checkins': FieldValue.arrayUnion([checkinRef.id]),
        'streakCount': newStreak,
      });

      // Update jokers if used
      if (usedJoker) {
        transaction.update(_firestore.collection('users').doc(user.uid), {
          'jokers': FieldValue.increment(-1),
        });
      }

      // Award new joker if earned
      if (jokersEarned > 0) {
        transaction.update(_firestore.collection('users').doc(user.uid), {
          'jokers': FieldValue.increment(jokersEarned),
        });
      }
    });
  }

  // Process window end for a bet
  Future<void> processWindowEnd(String betId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final betDoc = await _firestore.collection('bets').doc(betId).get();
    if (!betDoc.exists) return;

    final betData = betDoc.data() as Map<String, dynamic>;
    if (betData['status'] != 'active') return;

    final windowStatus = await getCurrentWindowStatus(betId);
    if (windowStatus['hasCheckedIn']) return;

    final jokerCount = await getAvailableJokers();
    if (jokerCount > 0) {
      // Auto-use joker
      await addCheckin(betId: betId, usedJoker: true);
    } else {
      // Mark bet as failed
      await _firestore.collection('bets').doc(betId).update({
        'status': 'failed',
      });
    }
  }

  // Get all check-ins for a bet
  Future<List<CheckinRecord>> _getCheckinsForBet(String betId) async {
    final checkinsSnapshot = await _firestore
        .collection('checkins')
        .where('betId', isEqualTo: betId)
        .orderBy('timestamp', descending: true)
        .get();

    return checkinsSnapshot.docs
        .map((doc) => CheckinRecord.fromMap(doc.data()))
        .toList();
  }

  // Get user's available jokers
  Future<int> getAvailableJokers() async {
    final user = _auth.currentUser;
    if (user == null) return 0;

    final userDoc = await _firestore.collection('users').doc(user.uid).get();
    return (userDoc.data()?['jokers'] as int?) ?? 0;
  }

  // Get check-in status for current window
  Future<Map<String, dynamic>> getCurrentWindowStatus(String betId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final betDoc = await _firestore.collection('bets').doc(betId).get();
    if (!betDoc.exists) throw Exception('Bet not found');

    final betData = betDoc.data() as Map<String, dynamic>;
    if (betData['status'] != 'active') {
      return {
        'isActive': false,
        'hasCheckedIn': false,
        'timeUntilEnd': Duration.zero,
        'streak': 0,
      };
    }
    
    final checkins = await _getCheckinsForBet(betId);
    final startDate = betData['startDate'] as Timestamp;
    final frequency = betData['frequency'] as String;
    final jokerCount = await getAvailableJokers();
    final now = DateTime.now();

    final windowStart = CheckinWindowUtils.currentWindowStart(
      startDate: startDate,
      frequency: frequency,
      now: now,
    );
    final windowEnd = CheckinWindowUtils.currentWindowEnd(
      startDate: startDate,
      frequency: frequency,
      now: now,
    );
    final isActive = CheckinWindowUtils.isCurrentWindowActive(
      startDate: startDate,
      frequency: frequency,
      now: now,
    );
    final hasCheckedIn = CheckinWindowUtils.hasCheckedInForCurrentWindow(
      checkins: checkins.map((c) => c.toMap()).toList(),
      startDate: startDate,
      frequency: frequency,
      now: now,
    );
    final timeUntilEnd = CheckinWindowUtils.timeUntilWindowEnd(
      startDate: startDate,
      frequency: frequency,
      now: now,
    );
    final streakInfo = CheckinWindowUtils.calculateStreakAndJokers(
      checkins: checkins.map((c) => c.toMap()).toList(),
      startDate: startDate,
      frequency: frequency,
      now: now,
      jokerCount: jokerCount,
    );

    return {
      'windowStart': windowStart,
      'windowEnd': windowEnd,
      'isActive': isActive,
      'hasCheckedIn': hasCheckedIn,
      'timeUntilEnd': timeUntilEnd,
      'streak': streakInfo['streak'],
      'jokersEarned': streakInfo['jokersEarned'],
    };
  }

  // Get all active bets for the current user
  Future<List<Map<String, dynamic>>> getActiveBets() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final betsSnapshot = await _firestore
        .collection('bets')
        .where('status', isEqualTo: 'active')
        .where('participants', arrayContains: user.uid)
        .get();

    final bets = <Map<String, dynamic>>[];
    for (final doc in betsSnapshot.docs) {
      final data = doc.data();
      final checkins = await _getCheckinsForBet(doc.id);
      final windowStatus = await getCurrentWindowStatus(doc.id);
      
      bets.add({
        'id': doc.id,
        'challengeText': data['challengeText'] as String,
        'category': data['category'] as String,
        'nextCheckinTime': _formatNextCheckinTime(windowStatus),
        'streak': windowStatus['streak'] as int,
        'hasCheckedIn': windowStatus['hasCheckedIn'] as bool,
        'isWindowActive': windowStatus['isActive'] as bool,
      });
    }

    return bets;
  }

  String _formatNextCheckinTime(Map<String, dynamic> windowStatus) {
    final timeUntilEnd = windowStatus['timeUntilEnd'] as Duration;
    if (timeUntilEnd.isNegative) return 'Window ended';
    
    final hours = timeUntilEnd.inHours;
    final minutes = timeUntilEnd.inMinutes.remainder(60);
    final seconds = timeUntilEnd.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '$hours hours, $minutes minutes';
    } else if (minutes > 0) {
      return '$minutes minutes, $seconds seconds';
    } else {
      return '$seconds seconds';
    }
  }
} 