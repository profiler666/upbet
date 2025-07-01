import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/error_handling.dart';
import '../models/bet.dart';
import '../models/reward.dart';
import '../models/check_in.dart';
import '../models/invite_code.dart';
import '../models/reward_fulfillment.dart';
import '../models/feed_bet_preview.dart';
import 'bet_repository.dart';
import 'package:flutter/foundation.dart';

/// Firestore implementation of BetRepository
/// Minimal implementation focused on core functionality
class FirestoreBetRepository implements BetRepository {
  final ApiClient _apiClient;
  final FirebaseFirestore _firestore;
  final String _collection = 'bets';
  final String _checkInsCollection = 'check_ins';
  final String _rewardsCollection = 'rewards';
  
  /// Create a new Firestore bet repository
  FirestoreBetRepository(this._apiClient) : _firestore = FirebaseFirestore.instance;

  /// Generate a new document ID
  String generateId() => _firestore.collection(_collection).doc().id;

  @override
  Future<Bet?> getBet(String id) async {
    try {
      final doc = await _apiClient.getDocument(_collection, id);
      if (!doc.exists) return null;
      return Bet.fromFirestore(doc);
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to get bet', e);
    }
  }

  @override
  Future<void> createBet(Bet bet) async {
    try {
      debugPrint('''
📝 Creating bet in Firestore:
  ID: ${bet.id}
  Creator: ${bet.creatorId}
  Participant: ${bet.participantId}
  Status: ${bet.status}
  Visibility: ${bet.visibility}
  Is Joined: ${bet.isJoined}
  Window Start: ${bet.windowStart}
  Window End: ${bet.windowEnd}
''');

      // Validate bet data
      if (bet.id.isEmpty) {
        throw AppError.validation('Bet ID cannot be empty');
      }
      if (bet.creatorId.isEmpty) {
        throw AppError.validation('Creator ID cannot be empty');
      }
      if (bet.challengeText.isEmpty) {
        throw AppError.validation('Challenge text cannot be empty');
      }

      // Use a transaction to ensure atomicity
      await runBetTransaction((transaction) async {
        // Check if bet already exists
        final docRef = _firestore.collection(_collection).doc(bet.id);
        final doc = await transaction.get(docRef);
        
        if (doc.exists) {
          throw AppError.state('A bet with this ID already exists');
        }

        // Create the bet document
        transaction.set(docRef, bet.toFirestore());

        // If this is an invite bet, create the invite code document
        if (bet.inviteCode != null && bet.inviteCodeExpiry != null) {
          final inviteCodeRef = _firestore.collection('invite_codes').doc(bet.inviteCode);
          final inviteCode = InviteCode(
            code: bet.inviteCode!,
            betId: bet.id,
            createdAt: DateTime.now(),
            expiresAt: bet.inviteCodeExpiry!,
          );
          transaction.set(inviteCodeRef, inviteCode.toFirestore());
        }
      });

      debugPrint('✅ Bet created successfully in Firestore');
    } on AppError {
      rethrow;
    } catch (e) {
      debugPrint('❌ Failed to create bet in Firestore: $e');
      throw AppError.network('Failed to create bet', e);
    }
  }

  /// Get a bet by invite code
  @override
  Future<Bet?> getBetByInviteCode(String code, {
    required String currentUserId,
    bool allowCreatorJoin = false,  // New parameter to allow creator to join
  }) async {
    try {
      // First check if the invite code exists and is valid
      final inviteCodeDoc = await _firestore
          .collection('invite_codes')
          .doc(code)
          .get();

      if (!inviteCodeDoc.exists) {
        throw AppError.notFound('Invite code not found. Please check the code and try again.');
      }

      final inviteCode = InviteCode.fromFirestore(inviteCodeDoc);
      
      // Check if invite code is expired
      if (inviteCode.isExpired) {
        throw AppError.state('Invite code has expired. Please request a new one.');
      }

      // Get the bet using the betId from the invite code
      final bet = await getBet(inviteCode.betId);
      
      if (bet == null) {
        throw AppError.notFound('Bet not found. The bet may have been deleted.');
      }

      // Verify the bet hasn't been joined yet
      if (bet.isJoined) {
        throw AppError.state('This bet has already been joined.');
      }

      // Only check creator if allowCreatorJoin is false
      if (!allowCreatorJoin && bet.creatorId == currentUserId) {
        throw AppError.permission('You cannot join a bet you created. Invite codes are for other participants only.');
      }

      return bet;
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to get bet by invite code. Please try again.', e);
    }
  }

  @override
  Future<void> updateBet(Bet bet) async {
    try {
      await _apiClient.updateDocument(
        _collection,
        bet.id,
        bet.toFirestore(),
      );
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to update bet', e);
    }
  }

  /// Delete a bet
  Future<void> deleteBet(String betId) async {
    try {
      await _firestore.collection(_collection).doc(betId).delete();
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to delete bet', e);
    }
  }

  @override
  Stream<List<Bet>> getActiveBets(String userId) {
    // Get all bets for the user and filter in memory to ensure we catch status changes
    return _firestore
        .collection(_collection)
        .where('participantId', isEqualTo: userId)
        .orderBy('windowEnd', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Bet.fromFirestore(doc))
            .where((bet) => bet.status == BetStatus.active)  // Filter active bets in memory
            .toList());
  }

  /// Get pending bets
  Future<List<Bet>> getPendingBets(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('participantId', isEqualTo: userId)
          .where('status', isEqualTo: BetStatus.pending.toString().split('.').last)
          .orderBy('createdAt', descending: true)
          .get();
      
      return snapshot.docs.map((doc) => Bet.fromFirestore(doc)).toList();
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to get pending bets', e);
    }
  }

  /// Get completed bets
  @override
  Stream<List<Bet>> getCompletedBets(String userId) {
    debugPrint('🔍 [FirestoreBetRepository] Getting completed bets for user $userId');
    
    // Get all bets for the user and filter in memory to ensure we catch status changes
    return _firestore
        .collection(_collection)
        .where('participantId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)  // Order by creation date instead of completedAt
        .snapshots()
        .map((snapshot) {
          final bets = snapshot.docs
              .map((doc) => Bet.fromFirestore(doc))
              .where((bet) => bet.status == BetStatus.completed)  // Filter completed bets in memory
              .toList();
          
          debugPrint('📥 [FirestoreBetRepository] Found ${bets.length} completed bets for user $userId');
          return bets;
        })
        .handleError((error) {
          debugPrint('❌ [FirestoreBetRepository] Error getting completed bets: $error');
          throw error;
        });
  }

  /// Get failed bets
  @override
  Stream<List<Bet>> getFailedBets(String userId) {
    debugPrint('🔍 [FirestoreBetRepository] Getting failed bets for user $userId');
    
    // Get all bets for the user and filter in memory to ensure we catch status changes
    return _firestore
        .collection(_collection)
        .where('participantId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)  // Order by creation date instead of failedAt
        .snapshots()
        .map((snapshot) {
          final bets = snapshot.docs
              .map((doc) => Bet.fromFirestore(doc))
              .where((bet) => bet.status == BetStatus.failed)  // Filter failed bets in memory
              .toList();
          
          debugPrint('📥 [FirestoreBetRepository] Found ${bets.length} failed bets for user $userId');
          return bets;
        })
        .handleError((error) {
          debugPrint('❌ [FirestoreBetRepository] Error getting failed bets: $error');
          throw error;
        });
  }

  /// Get public feed
  Future<List<Bet>> getPublicFeed({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('visibility', isEqualTo: BetVisibility.public.toString().split('.').last)
          .where('status', isEqualTo: BetStatus.active.toString().split('.').last)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();
      
      return snapshot.docs.map((doc) => Bet.fromFirestore(doc)).toList();
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to get public feed', e);
    }
  }

  /// Add a check-in
  @override
  Future<void> addCheckIn(String betId, CheckIn checkIn) async {
    try {
      await _apiClient.addDocument(
        _checkInsCollection,
        checkIn.toFirestore(),
      );
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to add check-in', e);
    }
  }

  /// Get latest check-in
  @override
  Future<CheckIn?> getLatestCheckIn(String betId) async {
    try {
      // First try to get the bet to verify it exists
      final bet = await getBet(betId);
      if (bet == null) {
        throw AppError.notFound('Bet not found');
      }

      try {
        final snapshot = await _firestore
            .collection(_checkInsCollection)
            .where('betId', isEqualTo: betId)
            .orderBy('timestamp', descending: true)
            .limit(1)
            .get();
        
        if (snapshot.docs.isEmpty) return null;
        return CheckIn.fromFirestore(snapshot.docs.first);
      } on FirebaseException catch (e) {
        if (e.code == 'failed-precondition') {
          // Index doesn't exist yet, try a simpler query
          final snapshot = await _firestore
              .collection(_checkInsCollection)
              .where('betId', isEqualTo: betId)
              .get();
          
          if (snapshot.docs.isEmpty) return null;
          
          // Sort in memory
          final sortedDocs = snapshot.docs.toList()
            ..sort((a, b) => (b.data()['timestamp'] as Timestamp)
                .compareTo(a.data()['timestamp'] as Timestamp));
          
          return CheckIn.fromFirestore(sortedDocs.first);
        }
        rethrow;
      }
    } on AppError {
      rethrow;
    } catch (e) {
      if (e is FirebaseException) {
        throw AppError.network('Failed to get latest check-in: ${e.message}', e);
      }
      throw AppError.network('Failed to get latest check-in', e);
    }
  }

  @override
  Future<void> addReward(String betId, Reward reward) async {
    try {
      final docRef = await _apiClient.addDocument(
        _rewardsCollection,
        reward.toFirestore(),
      );
      // Update reward with Firestore ID
      await _apiClient.updateDocument(
        _rewardsCollection,
        docRef.id,
        {'id': docRef.id},
      );
      
      // Get the bet to check if this is the initial reward
      final bet = await getBet(betId);
      if (bet == null) {
        throw AppError.notFound('Bet not found');
      }
      
      // Only increment reward count if this is not the initial reward
      // (initial reward is added by the creator during bet creation)
      if (reward.userId != bet.creatorId || reward.createdAt != bet.createdAt) {
        await _firestore.collection(_collection).doc(betId).update({
          'rewardCount': FieldValue.increment(1),
        });
      }
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to add reward', e);
    }
  }

  /// Get stream of bets
  Stream<Bet?> watchBet(String betId) {
    return _firestore
        .collection(_collection)
        .doc(betId)
        .snapshots()
        .map((doc) => doc.exists ? Bet.fromFirestore(doc) : null);
  }

  /// Get stream of bet check-ins
  @override
  Stream<List<CheckIn>> watchBetCheckIns(String betId) {
    return _firestore
        .collection(_checkInsCollection)
        .where('betId', isEqualTo: betId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CheckIn.fromFirestore(doc))
            .toList());
  }

  @override
  Stream<List<Reward>> getRewards(String betId) {
    return _firestore
        .collection(_rewardsCollection)
        .where('betId', isEqualTo: betId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Reward.fromFirestore(doc.data()))
            .toList());
  }

  /// Run a bet transaction
  Future<T> runBetTransaction<T>(Future<T> Function(Transaction) action) async {
    try {
      return await _firestore.runTransaction(action);
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to run bet transaction', e);
    }
  }

  /// Run a bet batch
  Future<void> runBetBatch(Future<void> Function(WriteBatch) action) async {
    try {
      final batch = _firestore.batch();
      await action(batch);
      await batch.commit();
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to run bet batch', e);
    }
  }

  @override
  Stream<List<Bet>> getPublicBets() {
    return _firestore
        .collection(_collection)
        .where('visibility', isEqualTo: BetVisibility.public.toString().split('.').last)
        .where('status', isEqualTo: BetStatus.active.toString().split('.').last)
        .where('isJoined', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Bet.fromFirestore(doc))
            .toList());
  }

  @override
  Future<List<Bet>> getSocialFeed({
    required String userId,
    int page = 0,
    int limit = 3,
    String userLocation = 'world',
  }) async {
    try {
      // Simple pagination for social feed
      // Use cursor-based pagination for better performance
      
      Query query = _firestore
          .collection(_collection)
          .where('visibility', isEqualTo: BetVisibility.public.toString().split('.').last)
          .where('status', isEqualTo: BetStatus.active.toString().split('.').last)
          .where('creatorId', isNotEqualTo: userId)
          .orderBy('creatorId') // Required for isNotEqualTo
          .orderBy('createdAt', descending: true)
          .limit(limit);

      final snapshot = await query.get();
      
      return snapshot.docs.map((doc) => Bet.fromFirestore(doc)).toList();
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to load social feed', e);
    }
  }

  @override
  Future<Map<String, dynamic>> getSocialFeedInfinite({
    required String userId,
    int limit = 3,
    dynamic lastDocument,
    String userLocation = 'world',
  }) async {
    try {
      debugPrint('🔍 [FirestoreBetRepository] Loading social feed for user $userId, limit: $limit');
      
      // Build query for public active bets, excluding user's own bets
      Query query = _firestore
          .collection(_collection)
          .where('visibility', isEqualTo: BetVisibility.public.toString().split('.').last)
          .where('status', isEqualTo: BetStatus.active.toString().split('.').last)
          .where('creatorId', isNotEqualTo: userId)
          .orderBy('creatorId') // Required for isNotEqualTo
          .orderBy('createdAt', descending: true)
          .limit(limit);

      // Add cursor for pagination
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
        debugPrint('🔍 [FirestoreBetRepository] Using cursor for pagination');
      } else {
        debugPrint('🔍 [FirestoreBetRepository] Initial load without cursor');
      }

      final snapshot = await query.get();
      debugPrint('📥 [FirestoreBetRepository] Retrieved ${snapshot.docs.length} documents from Firestore');
      
      final bets = snapshot.docs.map((doc) => FeedBetPreview.fromFirestore(doc)).toList();
      final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
      
      // Additional safeguard: ensure no duplicate bet IDs in the result
      final uniqueBets = <FeedBetPreview>[];
      final seenIds = <String>{};
      
      for (final bet in bets) {
        if (!seenIds.contains(bet.id)) {
          uniqueBets.add(bet);
          seenIds.add(bet.id);
        } else {
          debugPrint('⚠️ [FirestoreBetRepository] Duplicate bet ID detected and filtered: ${bet.id}');
        }
      }
      
      debugPrint('✅ [FirestoreBetRepository] Returning ${uniqueBets.length} unique bets');
      
      return {
        'bets': uniqueBets,
        'lastDocument': lastDoc,
      };
    } on AppError {
      rethrow;
    } catch (e) {
      debugPrint('❌ [FirestoreBetRepository] Error loading social feed: $e');
      throw AppError.network('Failed to load social feed', e);
    }
  }

  // Removed complex randomization algorithm for v1.0
  // Simple chronological ordering is sufficient for minimal, lightweight implementation

  @override
  Stream<Bet?> getBetStream(String betId) {
    return _firestore
        .collection(_collection)
        .doc(betId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) return null;
      return Bet.fromFirestore(snapshot);
    });
  }

  @override
  Future<Bet> joinBet(String betId, String userId) async {
    try {
      // Get and validate bet
      final doc = await _firestore.collection('bets').doc(betId).get();
      if (!doc.exists) {
        throw AppError.notFound('Bet not found');
      }

      final bet = Bet.fromFirestore(doc);
      if (bet.status != BetStatus.active) {
        throw AppError.state('Bet is not active');
      }
      throw AppError.state('Bet is already joined');
    
      // Update bet
      final updatedBet = bet.copyWith(
        participantId: userId,
        isJoined: true,
      );

      // Save to Firestore
      await _firestore
          .collection('bets')
          .doc(betId)
          .update(updatedBet.toFirestore());

      return updatedBet;
    } catch (e) {
      throw AppError.network(
        'Failed to join bet',
        e,
      );
    }
  }

  @override
  Future<void> forceRefreshBet(Bet bet) async {
    try {
      // Update the bet document with the same data to trigger a stream update
      await _firestore.collection(_collection).doc(bet.id).update(bet.toFirestore());
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to refresh bet', e);
    }
  }

  @override
  Stream<List<Bet>> getActiveBetsStream(String userId) {
    debugPrint('🔍 [FirestoreBetRepository] Getting active bets stream for user $userId');
    debugPrint('🔍 [FirestoreBetRepository] Querying bets collection with participantId=$userId and status=active');
    
    return _firestore
        .collection(_collection)
        .where('participantId', isEqualTo: userId)
        .where('status', isEqualTo: BetStatus.active.toString().split('.').last)
        .snapshots()
        .map((snapshot) {
          debugPrint('📥 [FirestoreBetRepository] Received ${snapshot.docs.length} active bets for user $userId');
          final bets = snapshot.docs
              .map((doc) => Bet.fromFirestore(doc))
              .toList();
          debugPrint('✅ [FirestoreBetRepository] Parsed ${bets.length} bets from Firestore');
          return bets;
        })
        .handleError((error) {
          debugPrint('❌ [FirestoreBetRepository] Error getting active bets stream: $error');
          throw error;
        });
  }

  @override
  Future<T> runTransaction<T>(Future<T> Function(BetTransaction transaction) action) async {
    return _firestore.runTransaction((firestoreTransaction) async {
      final transaction = _FirestoreBetTransaction(firestoreTransaction, _firestore.collection(_collection), _firestore.collection(_checkInsCollection));
      return action(transaction);
    });
  }

  @override
  Future<void> updateUserLastActive(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'lastActiveAt': FieldValue.serverTimestamp(),
      });
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to update user last active time', e);
    }
  }

  // Reward Fulfillment Methods
  @override
  Future<void> createRewardFulfillment(RewardFulfillment fulfillment) async {
    try {
      await _firestore
          .collection('reward_fulfillments')
          .doc(fulfillment.id)
          .set(fulfillment.toFirestore());
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to create reward fulfillment', e);
    }
  }

  @override
  Future<RewardFulfillment?> getRewardFulfillment(String fulfillmentId) async {
    try {
      final doc = await _firestore
          .collection('reward_fulfillments')
          .doc(fulfillmentId)
          .get();
      if (!doc.exists) return null;
      return RewardFulfillment.fromFirestore(doc);
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to get reward fulfillment', e);
    }
  }

  @override
  Stream<List<RewardFulfillment>> getRewardFulfillments(String betId) {
    return _firestore
        .collection('reward_fulfillments')
        .where('betId', isEqualTo: betId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RewardFulfillment.fromFirestore(doc))
            .toList());
  }

  @override
  Stream<List<RewardFulfillment>> getRewardFulfillmentsByRewarded(String rewardedId) {
    return _firestore
        .collection('reward_fulfillments')
        .where('rewardedId', isEqualTo: rewardedId)
        .where('status', isEqualTo: FulfillmentStatus.fulfilled.toString().split('.').last)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RewardFulfillment.fromFirestore(doc))
            .toList());
  }

  @override
  Stream<List<RewardFulfillment>> getRewardFulfillmentsByRewarder(String rewarderId) {
    return _firestore
        .collection('reward_fulfillments')
        .where('rewarderId', isEqualTo: rewarderId)
        .where('status', isEqualTo: FulfillmentStatus.pending.toString().split('.').last)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RewardFulfillment.fromFirestore(doc))
            .toList());
  }

  @override
  Future<void> updateRewardFulfillment(RewardFulfillment fulfillment) async {
    try {
      await _firestore
          .collection('reward_fulfillments')
          .doc(fulfillment.id)
          .update(fulfillment.toFirestore());
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to update reward fulfillment', e);
    }
  }
}

/// Implementation of BetTransaction for Firestore
class _FirestoreBetTransaction implements BetTransaction {
  final Transaction _transaction;
  final CollectionReference<Map<String, dynamic>> _bets;
  final CollectionReference<Map<String, dynamic>> _checkIns;

  _FirestoreBetTransaction(
    this._transaction,
    this._bets,
    this._checkIns,
  );

  @override
  Future<Bet?> getBet(String betId) async {
    final doc = await _transaction.get(_bets.doc(betId));
    if (!doc.exists) return null;
    return Bet.fromFirestore(doc);
  }

  @override
  Future<CheckIn?> getLatestCheckIn(String betId) async {
    // Get the latest check-in document ID first
    final querySnapshot = await _checkIns
      .where('betId', isEqualTo: betId)
      .orderBy('timestamp', descending: true)
      .limit(1)
      .get();
    
    if (querySnapshot.docs.isEmpty) return null;
    
    // Then get the document within the transaction
    final doc = await _transaction.get(_checkIns.doc(querySnapshot.docs.first.id));
    if (!doc.exists) return null;
    return CheckIn.fromFirestore(doc);
  }

  @override
  Future<void> addCheckIn(String betId, CheckIn checkIn) async {
    _transaction.set(
      _checkIns.doc(checkIn.id),
      checkIn.toFirestore(),
    );
  }

  @override
  Future<void> updateBet(Bet bet) async {
    _transaction.update(
      _bets.doc(bet.id),
      bet.toFirestore(),
    );
  }
} 