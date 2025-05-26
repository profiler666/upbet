import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import '../models/bet_creation_dto.dart';
import '../models/bet_creation_validation.dart';
import '../models/bet_creation_mode.dart';
import '../../../shared/models/reward_contribution.dart';
import '../../../shared/utils/invite_code_generator.dart';

@injectable
class BetCreationService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  BetCreationService(this._firestore, this._auth);

  /// Creates a new bet in Firestore
  Future<String> createBet(BetCreationDTO dto) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User must be signed in to create a bet');
    }

    // Validate the bet creation data
    final validationError = BetCreationValidation.validateBetCreation(dto);
    if (validationError != null) {
      throw Exception(validationError);
    }

    // Generate invite code if needed
    String? inviteCode;
    if (!dto.isSelf) {
      inviteCode = InviteCodeGenerator.generate();
    }

    // Create the bet document
    final betRef = _firestore.collection('bets').doc();
    final now = DateTime.now();
    final endDate = now.add(Duration(days: dto.durationInDays));
    
    final betData = {
      ...dto.toFirestore(),
      'id': betRef.id,
      'creatorId': user.uid,
      'participantId': dto.isSelf ? user.uid : '',
      'status': dto.isSelf ? 'active' : 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'streakCount': 0,
      'jokerCount': 0,
      'startDate': dto.isSelf ? now : null, // Only set start date for self-bets
      'endDate': endDate,
      if (inviteCode != null) 'inviteCode': inviteCode,
    };

    // Add contributions
    final contributions = dto.contributions.map((c) {
      return c.copyWith(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        betPotId: betRef.id,
        userId: user.uid,
      );
    }).toList();

    // Write to Firestore in a transaction
    await _firestore.runTransaction((transaction) async {
      // Create the bet document
      transaction.set(betRef, betData);

      // Add contributions
      for (final contribution in contributions) {
        final contributionRef = _firestore
            .collection('bets')
            .doc(betRef.id)
            .collection('contributions')
            .doc(contribution.id);
        transaction.set(contributionRef, contribution.toFirestore());
      }
    });

    return betRef.id;
  }

  /// Gets an existing bet by ID
  Future<BetCreationDTO> getBet(String betId) async {
    final betDoc = await _firestore.collection('bets').doc(betId).get();
    if (!betDoc.exists) {
      throw Exception('Bet not found');
    }

    final contributionsSnapshot = await _firestore
        .collection('bets')
        .doc(betId)
        .collection('contributions')
        .get();

    final contributions = contributionsSnapshot.docs
        .map((doc) => RewardContribution.fromFirestore(doc.data()))
        .toList();

    final betData = betDoc.data()!;
    return BetCreationDTO.fromFirestore({
      ...betData,
      'contributions': contributions,
    });
  }

  /// Updates an existing bet
  Future<void> updateBet(String betId, BetCreationDTO dto) async {
    // Validate the bet creation data
    final validationError = BetCreationValidation.validateBetCreation(dto);
    if (validationError != null) {
      throw Exception(validationError);
    }

    // Update the bet document
    final betRef = _firestore.collection('bets').doc(betId);
    final betData = {
      ...dto.toFirestore(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await betRef.update(betData);
  }

  /// Deletes a bet and its contributions
  Future<void> deleteBet(String betId) async {
    // Delete in a transaction to ensure atomicity
    await _firestore.runTransaction((transaction) async {
      // Delete all contributions
      final contributionsSnapshot = await _firestore
          .collection('bets')
          .doc(betId)
          .collection('contributions')
          .get();

      for (final doc in contributionsSnapshot.docs) {
        transaction.delete(doc.reference);
      }

      // Delete the bet document
      transaction.delete(_firestore.collection('bets').doc(betId));
    });
  }

  /// Copies an existing bet
  Future<String> copyBet(String betId) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User must be signed in to copy a bet');
    }

    try {
      // Get the source bet
      final existingBet = await getBet(betId);
      
      // Create a new bet with copied data
      final newBet = existingBet.copyWith(
        contributions: [], // Don't copy contributions
        isSelf: true, // Default to self for copied bets
        invitedUserId: null,
        mode: BetCreationMode.copy,
      );

      return await createBet(newBet);
    } catch (e) {
      throw Exception('Failed to copy bet: $e');
    }
  }
} 