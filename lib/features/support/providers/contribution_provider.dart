import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:betpot/shared/models/reward_contribution.dart';
import 'package:betpot/core/config/app_config.dart';

class ContributionProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  bool _isLoading = false;
  String? _error;
  
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> addContribution({
    required String betPotId,
    required String type,
    required dynamic value,
    required int quantity,
  }) async {
    if (_isLoading) return false;
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = _auth.currentUser;
      if (user == null) {
        _error = 'Not signed in';
        return false;
      }

      // Validate contribution
      if (type == 'monetary') {
        final amount = (value as num).toDouble();
        if (amount < AppConfig.minMonetaryContribution || amount > AppConfig.maxMonetaryContribution) {
          _error = 'Monetary contribution must be between \$${AppConfig.minMonetaryContribution} and \$${AppConfig.maxMonetaryContribution}';
          return false;
        }
      }

      // Get bet to check if it's active
      final betDoc = await _firestore.collection('bets').doc(betPotId).get();
      if (!betDoc.exists) {
        _error = 'Bet not found';
        return false;
      }

      final betData = betDoc.data() as Map<String, dynamic>;
      if (betData['status'] != 'active') {
        _error = 'Cannot contribute to inactive bet';
        return false;
      }

      // Create contribution
      final contribution = RewardContribution(
        id: _firestore.collection('contributions').doc().id,
        betPotId: betPotId,
        userId: user.uid,
        type: type,
        value: value,
        quantity: quantity,
        timestamp: DateTime.now(),
      );

      // Add contribution
      await _firestore
          .collection('contributions')
          .doc(contribution.id)
          .set(contribution.toFirestore());

      // Update bet totals
      final updates = <String, dynamic>{};
      if (type == 'monetary') {
        updates['piggyBankTotal'] = FieldValue.increment((value as num).toDouble());
      } else {
        updates['giftBoxCount'] = FieldValue.increment(quantity);
      }

      await _firestore
          .collection('bets')
          .doc(betPotId)
          .update(updates);

      return true;
    } catch (e) {
      _error = 'Failed to add contribution: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<RewardContribution>> getContributionsForBet(String betPotId) async {
    try {
      final snapshot = await _firestore
          .collection('contributions')
          .where('betPotId', isEqualTo: betPotId)
          .orderBy('timestamp', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => RewardContribution.fromFirestore(doc.data()))
          .toList();
    } catch (e) {
      _error = 'Failed to load contributions: $e';
      return [];
    }
  }

  Future<Map<String, List<RewardContribution>>> getContributionsByUser(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('contributions')
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .get();

      final contributions = snapshot.docs
          .map((doc) => RewardContribution.fromFirestore(doc.data()))
          .toList();

      final Map<String, List<RewardContribution>> result = {};
      for (final contribution in contributions) {
        result.putIfAbsent(contribution.betPotId, () => []).add(contribution);
      }
      
      return result;
    } catch (e) {
      _error = 'Failed to group contributions: $e';
      return {};
    }
  }
} 