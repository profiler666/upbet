import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../utils/error_handling.dart';

/// Utility class for cleaning up test data in Firebase
/// Use this only in development/testing environments
/// NOTE: User deletion is not included for safety - delete users manually in Firebase
class FirebaseCleanup {
  final FirebaseFirestore _firestore;
  final firebase_auth.FirebaseAuth _auth;

  FirebaseCleanup({
    FirebaseFirestore? firestore,
    firebase_auth.FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? firebase_auth.FirebaseAuth.instance;

  /// Delete all test bets from the bets collection
  /// WARNING: This will delete ALL bets in the collection
  Future<void> deleteAllBets() async {
    try {
      final snapshot = await _firestore.collection('bets').get();
      
      if (snapshot.docs.isEmpty) {
        print('No bets to delete');
        return;
      }

      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      
      await batch.commit();
      print('Deleted ${snapshot.docs.length} bets');
    } catch (e) {
      throw AppError.network('Failed to delete bets: $e');
    }
  }

  /// Delete all test rewards from the rewards collection
  /// WARNING: This will delete ALL rewards in the collection
  Future<void> deleteAllRewards() async {
    try {
      final snapshot = await _firestore.collection('rewards').get();
      
      if (snapshot.docs.isEmpty) {
        print('No rewards to delete');
        return;
      }

      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      
      await batch.commit();
      print('Deleted ${snapshot.docs.length} rewards');
    } catch (e) {
      throw AppError.network('Failed to delete rewards: $e');
    }
  }

  /// Delete all test friendships from the friends collection
  /// WARNING: This will delete ALL friendships in the collection
  Future<void> deleteAllFriendships() async {
    try {
      final snapshot = await _firestore.collection('friends').get();
      
      if (snapshot.docs.isEmpty) {
        print('No friendships to delete');
        return;
      }

      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      
      await batch.commit();
      print('Deleted ${snapshot.docs.length} friendships');
    } catch (e) {
      throw AppError.network('Failed to delete friendships: $e');
    }
  }

  /// Delete all test check-ins from the check_ins collection
  /// WARNING: This will delete ALL check-ins in the collection
  Future<void> deleteAllCheckIns() async {
    try {
      final snapshot = await _firestore.collection('check_ins').get();
      
      if (snapshot.docs.isEmpty) {
        print('No check-ins to delete');
        return;
      }

      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      
      await batch.commit();
      print('Deleted ${snapshot.docs.length} check-ins');
    } catch (e) {
      throw AppError.network('Failed to delete check-ins: $e');
    }
  }

  /// Clean up all test data (bets, rewards, friendships, check-ins)
  /// SAFE: Does not delete users - delete users manually in Firebase
  /// WARNING: This will delete all app data but preserve user accounts
  Future<void> cleanupAllTestData() async {
    try {
      print('Starting cleanup of test data (preserving users)...');
      
      // Delete data in order (dependencies first)
      await deleteAllCheckIns();
      await deleteAllRewards();
      await deleteAllFriendships();
      await deleteAllBets();
      
      print('Cleanup completed successfully! Users preserved.');
      print('Note: Delete users manually in Firebase if needed.');
    } catch (e) {
      throw AppError.network('Failed to cleanup test data: $e');
    }
  }

  /// Get a summary of current data in Firebase
  Future<Map<String, int>> getDataSummary() async {
    try {
      final usersSnapshot = await _firestore.collection('users').get();
      final betsSnapshot = await _firestore.collection('bets').get();
      final rewardsSnapshot = await _firestore.collection('rewards').get();
      final friendsSnapshot = await _firestore.collection('friends').get();
      final checkInsSnapshot = await _firestore.collection('check_ins').get();

      return {
        'users': usersSnapshot.docs.length,
        'bets': betsSnapshot.docs.length,
        'rewards': rewardsSnapshot.docs.length,
        'friendships': friendsSnapshot.docs.length,
        'check_ins': checkInsSnapshot.docs.length,
      };
    } catch (e) {
      throw AppError.network('Failed to get data summary: $e');
    }
  }
} 