import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../bet/models/bet.dart';
import '../models/friend.dart';
import '../models/user.dart';
import 'user_repository.dart';
import '../../../core/utils/error_handling.dart';
import 'package:uuid/uuid.dart';

/// Firebase implementation of UserRepository
class FirestoreUserRepository implements UserRepository {
  final FirebaseFirestore _firestore;
  final firebase_auth.FirebaseAuth _auth;

  /// Create a new instance of FirestoreUserRepository
  FirestoreUserRepository({
    FirebaseFirestore? firestore,
    firebase_auth.FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? firebase_auth.FirebaseAuth.instance;

  @override
  Future<User?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists) return null;
      return User.fromFirestore(doc);
    } catch (e) {
      throw AppError.network(
        'Failed to get user',
        e,
      );
    }
  }

  @override
  Future<List<User>> getUsers(List<String> userIds) async {
    try {
      if (userIds.isEmpty) return [];

      // Get all users in parallel
      final docs = await Future.wait(
        userIds.map((id) => _firestore.collection('users').doc(id).get()),
      );

      // Convert to User objects, filtering out non-existent users
      return docs
          .where((doc) => doc.exists)
          .map((doc) => User.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw AppError.network(
        'Failed to get users',
        e,
      );
    }
  }

  @override
  Future<List<User>> searchUsers(String query) async {
    try {
      if (query.isEmpty) return [];

      // Search by username (case-insensitive)
      final usernameQuery = await _firestore
          .collection('users')
          .where('username', isGreaterThanOrEqualTo: query.toLowerCase())
          .where('username', isLessThanOrEqualTo: '${query.toLowerCase()}\uf8ff')
          .limit(10)
          .get();

      // Search by display name (case-insensitive)
      final displayNameQuery = await _firestore
          .collection('users')
          .where('displayName', isGreaterThanOrEqualTo: query)
          .where('displayName', isLessThanOrEqualTo: '$query\uf8ff')
          .limit(10)
          .get();

      // Combine and deduplicate results
      final allDocs = {...usernameQuery.docs, ...displayNameQuery.docs};
      return allDocs.map((doc) => User.fromFirestore(doc)).toList();
    } catch (e) {
      throw AppError.network(
        'Failed to search users',
        e,
      );
    }
  }

  @override
  Future<List<Friend>> getFriends() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw AppError.permission('No user signed in');
      }

      // Get all friendships where user is either userId1 or userId2
      final snapshot1 = await _firestore
          .collection('friends')
          .where('userId1', isEqualTo: currentUser.uid)
          .get();

      final snapshot2 = await _firestore
          .collection('friends')
          .where('userId2', isEqualTo: currentUser.uid)
          .get();

      return [
        ...snapshot1.docs.map((doc) => Friend.fromFirestore(doc)),
        ...snapshot2.docs.map((doc) => Friend.fromFirestore(doc)),
      ];
    } catch (e) {
      throw AppError.network(
        'Failed to get friends',
        e,
      );
    }
  }

  @override
  Future<Friend> createFriendship(String userId1, String userId2) async {
    try {
      // Ensure userId1 is lexicographically smaller to maintain consistency
      final (u1, u2) = userId1.compareTo(userId2) < 0 
          ? (userId1, userId2) 
          : (userId2, userId1);

      // Check if friendship already exists
      final snapshot = await _firestore
          .collection('friends')
          .where('userId1', isEqualTo: u1)
          .where('userId2', isEqualTo: u2)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        throw AppError.state('Friendship already exists');
      }

      // Create new friendship
      final now = DateTime.now();
      final friend = Friend(
        id: const Uuid().v4(),
        userId1: u1,
        userId2: u2,
        createdAt: now,
      );

      await _firestore
          .collection('friends')
          .doc(friend.id)
          .set(friend.toFirestore());

      return friend;
    } catch (e) {
      throw AppError.network(
        'Failed to create friendship',
        e,
      );
    }
  }

  @override
  Future<bool> areFriends(String userId1, String userId2) async {
    try {
      // Ensure userId1 is lexicographically smaller to maintain consistency
      final (u1, u2) = userId1.compareTo(userId2) < 0 
          ? (userId1, userId2) 
          : (userId2, userId1);

      // Check if friendship exists
      final snapshot = await _firestore
          .collection('friends')
          .where('userId1', isEqualTo: u1)
          .where('userId2', isEqualTo: u2)
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      throw AppError.network(
        'Failed to check friendship status',
        e,
      );
    }
  }

  @override
  Future<User> updateUser(
    String userId, {
    required String? displayName,
    String? photoUrl,
    int? karmaPoints,
  }) async {
    try {
      // Validate inputs
      final displayNameError = validateDisplayName(displayName);
      if (displayNameError != null) {
        throw AppError.validation(displayNameError);
      }

      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw AppError.permission('No user signed in');
      }
      if (currentUser.uid != userId) {
        throw AppError.permission('Not authorized to update this user');
      }

      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) {
        throw AppError.notFound('User not found');
      }

      final user = User.fromFirestore(userDoc);
      final updatedUser = user.copyWith(
        displayName: displayName ?? user.displayName,
        photoUrl: photoUrl ?? user.photoUrl,
        karmaPoints: karmaPoints ?? user.karmaPoints,
        updatedAt: DateTime.now(),
      );

      await _firestore
          .collection('users')
          .doc(userId)
          .update(updatedUser.toFirestore());

      return updatedUser;
    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError.network(
        'Failed to update user',
        e,
      );
    }
  }

  @override
  Future<void> updateFCMToken(String userId, String? fcmToken) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw AppError.permission('No user signed in');
      }
      if (currentUser.uid != userId) {
        throw AppError.permission('Not authorized to update this user');
      }

      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) {
        throw AppError.notFound('User not found');
      }

      // Update only the FCM token field
      final updateData = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      if (fcmToken != null) {
        updateData['fcmToken'] = fcmToken;
      } else {
        // Remove FCM token if null
        updateData['fcmToken'] = FieldValue.delete();
      }

      await _firestore
          .collection('users')
          .doc(userId)
          .update(updateData);
          
      print('🔔 [FirestoreUserRepository] FCM token updated for user $userId');
    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError.network(
        'Failed to update FCM token',
        e,
      );
    }
  }

  @override
  Future<List<Bet>> getUserBets(String userId) async {
    try {
      // Get bets where user is either creator or participant
      final creatorSnapshot = await _firestore
          .collection('bets')
          .where('creatorId', isEqualTo: userId)
          .get();

      final participantSnapshot = await _firestore
          .collection('bets')
          .where('participantId', isEqualTo: userId)
          .get();

      // Combine bets where the user is involved
      final userBets = {
        ...creatorSnapshot.docs.map((doc) => Bet.fromFirestore(doc)),
        ...participantSnapshot.docs.map((doc) => Bet.fromFirestore(doc)),
      };

      // Get current user ID for visibility filtering
      final currentUserId = _auth.currentUser?.uid;
      
      // Filter based on visibility rules
      final filteredBets = userBets.where((bet) {
        // Always show public bets
        if (bet.visibility == BetVisibility.public) {
          return true;
        }
        
        // For private bets, only show if current user is the creator or participant
        if (bet.visibility == BetVisibility.private) {
          return currentUserId != null && 
                 (bet.creatorId == currentUserId || bet.participantId == currentUserId);
        }
        
        return false;
      }).toList();

      // Sort by creation date (newest first)
      return filteredBets..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      throw AppError.network(
        'Failed to get user bets',
        e,
      );
    }
  }

  @override
  Future<List<Bet>> getUserParticipantBets(String userId) async {
    try {
      // Get bets where user is the participant (not the creator)
      final participantSnapshot = await _firestore
          .collection('bets')
          .where('participantId', isEqualTo: userId)
          .get();

      final bets = participantSnapshot.docs
          .map((doc) => Bet.fromFirestore(doc))
          .toList();

      // Filter based on visibility rules
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) {
        // If no user is signed in, only show public bets
        return bets
            .where((bet) => bet.visibility == BetVisibility.public)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }

      // Filter bets based on visibility and current user's involvement
      final filteredBets = bets.where((bet) {
        // Always show public bets
        if (bet.visibility == BetVisibility.public) {
          return true;
        }
        
        // For private bets, only show if current user is the creator or participant
        if (bet.visibility == BetVisibility.private) {
          return bet.creatorId == currentUserId || bet.participantId == currentUserId;
        }
        
        return false;
      }).toList();

      // Sort by creation date (newest first)
      return filteredBets..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      throw AppError.network(
        'Failed to get user participant bets',
        e,
      );
    }
  }

  @override
  Future<User> createUser(User user) async {
    try {
      // Validate inputs
      final usernameError = validateUsername(user.username);
      if (usernameError != null) {
        throw AppError.validation(usernameError);
      }
      final displayNameError = validateDisplayName(user.displayName);
      if (displayNameError != null) {
        throw AppError.validation(displayNameError);
      }

      // Check if user already exists
      final existingUser = await getUser(user.id);
      if (existingUser != null) {
        throw AppError.state('User already exists');
      }

      // Create user document
      await _firestore.collection('users').doc(user.id).set(user.toFirestore());
      return user;
    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError.network(
        'Failed to create user',
        e,
      );
    }
  }

  @override
  Future<void> deleteUser(String userId) async {
    try {
      // Delete user document
      await _firestore.collection('users').doc(userId).delete();

      // Delete user's friendships
      final friendships = await _firestore
          .collection('friends')
          .where('requesterId', isEqualTo: userId)
          .get();
      final friendships2 = await _firestore
          .collection('friends')
          .where('addresseeId', isEqualTo: userId)
          .get();

      // Delete all friendships in a batch
      final batch = _firestore.batch();
      for (final doc in [...friendships.docs, ...friendships2.docs]) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw AppError.network(
        'Failed to delete user',
        e,
      );
    }
  }

  @override
  String? validateDisplayName(String? displayName) {
    if (displayName == null) return null;
    if (displayName.length < 3) {
      return 'Display name must be at least 3 characters';
    }
    if (displayName.length > 20) {
      return 'Display name must be at most 20 characters';
    }
    return null;
  }

  @override
  String? validateUsername(String? username) {
    if (username == null) return null;
    if (username.length < 3) {
      return 'Username must be at least 3 characters';
    }
    if (username.length > 15) {
      return 'Username must be at most 15 characters';
    }
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username)) {
      return 'Username can only contain letters, numbers, and underscores';
    }
    return null;
  }

  @override
  Future<void> updateLastActive(String userId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw AppError.permission('No user signed in');
      }
      if (currentUser.uid != userId) {
        throw AppError.permission('Not authorized to update this user');
      }

      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) {
        throw AppError.notFound('User not found');
      }

      await _firestore.collection('users').doc(userId).update({
        'lastActive': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError.network(
        'Failed to update last active time',
        e,
      );
    }
  }
} 