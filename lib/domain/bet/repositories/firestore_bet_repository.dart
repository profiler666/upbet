import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/error_handling.dart';
import '../../../core/utils/invite_code_generator.dart';
import '../models/bet.dart';
import '../models/reward.dart';
import '../models/check_in.dart';
import '../models/invite_code.dart';
import '../../../core/utils/firestore_utils.dart';
import '../../../core/config/app_config.dart';
import 'bet_repository.dart';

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
      final docRef = await _apiClient.addDocument(
        _collection,
        bet.toFirestore(),
      );
      // Update bet with Firestore ID
      await _apiClient.updateDocument(
        _collection,
        docRef.id,
        {'id': docRef.id},
      );
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to create bet', e);
    }
  }

  /// Get a bet by invite code
  Future<Bet?> getBetByInviteCode(String code) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('inviteCode', isEqualTo: code)
          .where('inviteCodeExpiry', isGreaterThan: Timestamp.now())
          .limit(1)
          .get();
      
      if (snapshot.docs.isEmpty) return null;
      return Bet.fromFirestore(snapshot.docs.first);
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to get bet by invite code', e);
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
    return _firestore
        .collection(_collection)
        .where('participantId', isEqualTo: userId)
        .where('status', isEqualTo: BetStatus.active.toString().split('.').last)
        .orderBy('windowEnd', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Bet.fromFirestore(doc))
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
  Future<List<Bet>> getCompletedBets(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('participantId', isEqualTo: userId)
          .where('status', isEqualTo: BetStatus.completed.toString().split('.').last)
          .orderBy('completedAt', descending: true)
          .get();
      
      return snapshot.docs.map((doc) => Bet.fromFirestore(doc)).toList();
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to get completed bets', e);
    }
  }

  /// Get failed bets
  Future<List<Bet>> getFailedBets(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('participantId', isEqualTo: userId)
          .where('status', isEqualTo: BetStatus.failed.toString().split('.').last)
          .orderBy('failedAt', descending: true)
          .get();
      
      return snapshot.docs.map((doc) => Bet.fromFirestore(doc)).toList();
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError.network('Failed to get failed bets', e);
    }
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
  Future<CheckIn?> getLatestCheckIn(String betId) async {
    try {
      final snapshot = await _firestore
          .collection(_checkInsCollection)
          .where('betId', isEqualTo: betId)
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();
      
      if (snapshot.docs.isEmpty) return null;
      return CheckIn.fromFirestore(snapshot.docs.first);
    } on AppError {
      rethrow;
    } catch (e) {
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
      // Increment reward count on bet
      await _firestore.collection(_collection).doc(betId).update({
        'rewardCount': FieldValue.increment(1),
      });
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
            .map((doc) => Reward.fromFirestore(doc.data() as Map<String, dynamic>))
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
} 