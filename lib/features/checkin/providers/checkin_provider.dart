import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/checkin_bet.dart';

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

      // Add auto-joker check-in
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

      // Update joker count
      await _firestore
          .collection('bets')
          .doc(betId)
          .update({
        'jokerCount': FieldValue.increment(-1),
      });

      return true;
    } catch (e) {
      _error = 'Failed to use joker: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> useJoker(String betId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        _error = 'Not signed in';
        return false;
      }

      final bet = _bets.firstWhere((b) => b.id == betId);
      if (!bet.isActive || bet.jokersLeft <= 0) {
        _error = 'Cannot use joker for this bet';
        return false;
      }

      // Add manual joker check-in
      await _firestore
          .collection('bets')
          .doc(betId)
          .collection('checkins')
          .add({
        'userId': user.uid,
        'timestamp': Timestamp.now(),
        'usedJoker': true,
        'autoUsed': false,
      });

      // Update joker count
      await _firestore
          .collection('bets')
          .doc(betId)
          .update({
        'jokerCount': FieldValue.increment(-1),
      });

      // Reload bets to get updated state
      await loadBets();
      return true;
    } catch (e) {
      _error = 'Failed to use joker: $e';
      notifyListeners();
      return false;
    }
  }
} 