import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/models/checkin_bet.dart';

class CheckinProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  List<CheckinBet> _bets = [];
  bool _isLoading = false;
  String? _error;
  
  List<CheckinBet> get bets => _bets;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  // Get bets that need checking in
  List<CheckinBet> get activeBets => _bets.where((bet) => bet.isActive && !bet.isMissed).toList();
  
  // Get missed bets (not yet failed, can be saved with jokers)
  List<CheckinBet> get missedBets => _bets.where((bet) => bet.isActive && bet.isMissed && bet.jokersLeft > 0).toList();
  
  // Get failed bets
  List<CheckinBet> get failedBets => _bets.where((bet) => bet.isFailed || (bet.isMissed && bet.jokersLeft <= 0)).toList();
  
  // Get completed bets
  List<CheckinBet> get completedBets => _bets.where((bet) => bet.status == 'completed').toList();

  // Create a new bet
  Future<bool> createBet({
    required String challengeText,
    required String category,
    required String frequency,
    required int durationInWeeks,
    required bool isBetOnSelf,
    String? participantId,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        _error = 'Not signed in';
        return false;
      }

      final now = DateTime.now().toUtc();
      final endDate = now.add(Duration(days: durationInWeeks * 7));
      
      // For self-bets, start immediately. For friend bets, start when accepted
      final actualStartDate = isBetOnSelf ? now : null;

      final betRef = await _firestore.collection('bets').add({
        'creatorId': user.uid,
        'participantId': isBetOnSelf ? user.uid : participantId,
        'challengeText': challengeText,
        'category': category,
        'frequency': frequency,
        'startDate': now,
        'endDate': endDate,
        'actualStartDate': actualStartDate,
        'durationInWeeks': durationInWeeks,
        'status': isBetOnSelf ? 'active' : 'pending',
        'isBetOnSelf': isBetOnSelf,
        'streakCount': 0,
        'jokerCount': 0,
        'piggyBankTotal': 0,
        'giftBoxCount': 0,
        'createdAt': now,
      });

      // If it's a self-bet, create the first check-in window
      if (isBetOnSelf) {
        await _createCheckInWindow(betRef.id, now);
      }

      await loadBets();
      return true;
    } catch (e) {
      _error = 'Failed to create bet: $e';
      notifyListeners();
      return false;
    }
  }

  // Accept a friend bet
  Future<bool> acceptBet(String betId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        _error = 'Not signed in';
        return false;
      }

      final betRef = _firestore.collection('bets').doc(betId);
      final betDoc = await betRef.get();
      
      if (!betDoc.exists) {
        _error = 'Bet not found';
        return false;
      }

      final data = betDoc.data()!;
      if (data['participantId'] != user.uid) {
        _error = 'Not authorized to accept this bet';
        return false;
      }

      final now = DateTime.now().toUtc();
      final startDate = (data['startDate'] as Timestamp).toDate().toUtc();
      final durationInWeeks = data['durationInWeeks'] as int;
      final endDate = now.add(Duration(days: durationInWeeks * 7));

      await betRef.update({
        'status': 'active',
        'actualStartDate': now,
        'endDate': endDate,
      });

      // Create the first check-in window
      await _createCheckInWindow(betId, now);

      await loadBets();
      return true;
    } catch (e) {
      _error = 'Failed to accept bet: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> loadBets() async {
    if (_isLoading) return;
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = _auth.currentUser;
      if (user == null) {
        _error = 'Not signed in';
        return;
      }

      // Get bets where user is either creator or participant
      final betsSnapshot = await _firestore
          .collection('bets')
          .where(Filter.or(
            Filter('creatorId', isEqualTo: user.uid),
            Filter('participantId', isEqualTo: user.uid),
          ))
          .orderBy('startDate', descending: false)
          .get();

      _bets = await Future.wait(
        betsSnapshot.docs.map((doc) async {
          final checkinsSnapshot = await doc.reference
              .collection('checkins')
              .where('userId', isEqualTo: user.uid)
              .get();
          
          final checkins = checkinsSnapshot.docs
              .map((d) => d.data())
              .toList();
          
          return CheckinBet.fromFirestore(doc, checkins);
        }),
      );

      // Process any overdue bets that need joker auto-usage
      await _processOverdueBets();
    } catch (e) {
      _error = 'Failed to load bets: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _processOverdueBets() async {
    final user = _auth.currentUser;
    if (user == null) return;

    for (final bet in _bets) {
      if (bet.isActive && bet.isMissed && bet.jokersLeft > 0) {
        await _autoUseJoker(bet.id);
      } else if (bet.isActive && bet.isMissed && bet.jokersLeft <= 0) {
        // Mark bet as failed if no jokers left
        await _firestore
            .collection('bets')
            .doc(bet.id)
            .update({
          'status': 'failed',
        });
      }
    }
  }

  Future<bool> checkIn(String betId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        _error = 'Not signed in';
        return false;
      }

      final bet = _bets.firstWhere((b) => b.id == betId);
      if (!bet.canCheckIn) {
        _error = 'Cannot check in for this bet';
        return false;
      }

      // Add check-in
      await _firestore
          .collection('bets')
          .doc(betId)
          .collection('checkins')
          .add({
        'userId': user.uid,
        'timestamp': Timestamp.now(),
        'usedJoker': false,
        'autoUsed': false,
      });

      // Update streak
      await _firestore
          .collection('bets')
          .doc(betId)
          .update({
        'streakCount': FieldValue.increment(1),
      });

      // Reload bets to get updated state
      await loadBets();
      return true;
    } catch (e) {
      _error = 'Failed to check in: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> _autoUseJoker(String betId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        _error = 'Not signed in';
        return false;
      }

      final bet = _bets.firstWhere((b) => b.id == betId);
      if (bet.jokersLeft <= 0) {
        _error = 'No jokers left';
        return false;
      }

      // Add check-in with auto-used joker
      await _firestore
          .collection('bets')
          .doc(betId)
          .collection('checkins')
          .add({
        'userId': user.uid,
        'timestamp': Timestamp.now(),
        'usedJoker': true,
        'autoUsed': true,
      });

      // Update joker count and reset streak
      await _firestore
          .collection('bets')
          .doc(betId)
          .update({
        'jokerCount': FieldValue.increment(-1),
        'streakCount': 0, // Reset streak when joker is used
      });

      // Reload bets to get updated state
      await loadBets();
      return true;
    } catch (e) {
      _error = 'Failed to auto-use joker: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> _createCheckInWindow(String betId, DateTime startTime) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      // Create the first check-in window
      await _firestore
          .collection('bets')
          .doc(betId)
          .collection('checkins')
          .add({
        'userId': user.uid,
        'timestamp': Timestamp.fromDate(startTime),
        'windowStart': true,
      });
    } catch (e) {
      _error = 'Failed to create check-in window: $e';
      notifyListeners();
    }
  }
} 