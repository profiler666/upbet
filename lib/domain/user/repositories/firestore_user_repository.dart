import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../bet/models/bet.dart';
import '../models/friend.dart';
import '../models/user.dart';
import 'user_repository.dart';
import '../../../core/utils/error_handling.dart';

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

      // Get all accepted friendships where user is either requester or addressee
      final requesterSnapshot = await _firestore
          .collection('friends')
          .where('status', isEqualTo: FriendStatus.accepted.name)
          .where('requesterId', isEqualTo: currentUser.uid)
          .get();

      final addresseeSnapshot = await _firestore
          .collection('friends')
          .where('status', isEqualTo: FriendStatus.accepted.name)
          .where('addresseeId', isEqualTo: currentUser.uid)
          .get();

      // Combine and deduplicate results
      final allDocs = {...requesterSnapshot.docs, ...addresseeSnapshot.docs};
      return allDocs.map((doc) => Friend.fromFirestore(doc)).toList();
    } catch (e) {
      throw AppError.network(
        'Failed to get friends',
        e,
      );
    }
  }

  @override
  Future<List<Friend>> getPendingRequests() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw AppError.permission('No user signed in');
      }

      // Get all pending friend requests where user is the addressee
      final snapshot = await _firestore
          .collection('friends')
          .where('status', isEqualTo: FriendStatus.pending.name)
          .where('addresseeId', isEqualTo: currentUser.uid)
          .get();

      return snapshot.docs.map((doc) => Friend.fromFirestore(doc)).toList();
    } catch (e) {
      throw AppError.network(
        'Failed to get pending requests',
        e,
      );
    }
  }

  @override
  Future<Friend> sendFriendRequest(String addresseeId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw AppError.permission('No user signed in');
      }

      // Check if friendship already exists
      final requesterSnapshot = await _firestore
          .collection('friends')
          .where('requesterId', isEqualTo: currentUser.uid)
          .where('addresseeId', isEqualTo: addresseeId)
          .get();

      final addresseeSnapshot = await _firestore
          .collection('friends')
          .where('requesterId', isEqualTo: addresseeId)
          .where('addresseeId', isEqualTo: currentUser.uid)
          .get();

      if (requesterSnapshot.docs.isNotEmpty || addresseeSnapshot.docs.isNotEmpty) {
        throw AppError.state('Friendship already exists');
      }

      // Create friend request
      final now = DateTime.now();
      final friend = Friend(
        id: '${currentUser.uid}_$addresseeId',
        requesterId: currentUser.uid,
        addresseeId: addresseeId,
        status: FriendStatus.pending,
        createdAt: now,
        updatedAt: now,
      );

      await _firestore
          .collection('friends')
          .doc(friend.id)
          .set(friend.toFirestore());

      return friend;
    } catch (e) {
      throw AppError.network(
        'Failed to send friend request',
        e,
      );
    }
  }

  @override
  Future<Friend> acceptFriendRequest(String requestId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw AppError.permission('No user signed in');
      }

      // Get and validate friend request
      final doc = await _firestore.collection('friends').doc(requestId).get();
      if (!doc.exists) {
        throw AppError.notFound('Friend request not found');
      }

      final friend = Friend.fromFirestore(doc);
      if (friend.addresseeId != currentUser.uid) {
        throw AppError.permission('Not authorized to accept this request');
      }
      if (friend.status != FriendStatus.pending) {
        throw AppError.state('Friend request is not pending');
      }

      // Update friend request
      final now = DateTime.now();
      final updatedFriend = friend.copyWith(
        status: FriendStatus.accepted,
        updatedAt: now,
      );

      await _firestore
          .collection('friends')
          .doc(requestId)
          .update(updatedFriend.toFirestore());

      return updatedFriend;
    } catch (e) {
      throw AppError.network(
        'Failed to accept friend request',
        e,
      );
    }
  }

  @override
  Future<Friend> rejectFriendRequest(String requestId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw AppError.permission('No user signed in');
      }

      // Get and validate friend request
      final doc = await _firestore.collection('friends').doc(requestId).get();
      if (!doc.exists) {
        throw AppError.notFound('Friend request not found');
      }

      final friend = Friend.fromFirestore(doc);
      if (friend.addresseeId != currentUser.uid) {
        throw AppError.permission('Not authorized to reject this request');
      }
      if (friend.status != FriendStatus.pending) {
        throw AppError.state('Friend request is not pending');
      }

      // Update friend request
      final now = DateTime.now();
      final updatedFriend = friend.copyWith(
        status: FriendStatus.rejected,
        updatedAt: now,
      );

      await _firestore
          .collection('friends')
          .doc(requestId)
          .update(updatedFriend.toFirestore());

      return updatedFriend;
    } catch (e) {
      throw AppError.network(
        'Failed to reject friend request',
        e,
      );
    }
  }

  @override
  Future<void> removeFriend(String friendId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw AppError.permission('No user signed in');
      }

      // Get and validate friendship
      final doc = await _firestore.collection('friends').doc(friendId).get();
      if (!doc.exists) {
        throw AppError.notFound('Friendship not found');
      }

      final friend = Friend.fromFirestore(doc);
      if (friend.requesterId != currentUser.uid &&
          friend.addresseeId != currentUser.uid) {
        throw AppError.permission('Not authorized to remove this friendship');
      }

      // Delete friendship
      await _firestore.collection('friends').doc(friendId).delete();
    } catch (e) {
      throw AppError.network(
        'Failed to remove friend',
        e,
      );
    }
  }

  @override
  Future<bool> areFriends(String userId1, String userId2) async {
    try {
      // Check if friendship exists and is accepted
      final requesterSnapshot = await _firestore
          .collection('friends')
          .where('status', isEqualTo: FriendStatus.accepted.name)
          .where('requesterId', isEqualTo: userId1)
          .where('addresseeId', isEqualTo: userId2)
          .limit(1)
          .get();

      if (requesterSnapshot.docs.isNotEmpty) return true;

      final addresseeSnapshot = await _firestore
          .collection('friends')
          .where('status', isEqualTo: FriendStatus.accepted.name)
          .where('requesterId', isEqualTo: userId2)
          .where('addresseeId', isEqualTo: userId1)
          .limit(1)
          .get();

      return addresseeSnapshot.docs.isNotEmpty;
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
  Future<List<Bet>> getUserBets(String userId) async {
    try {
      // Get bets where user is either creator or participant
      // Only include public bets or bets where the user is involved
      final creatorSnapshot = await _firestore
          .collection('bets')
          .where('creatorId', isEqualTo: userId)
          .get();

      final participantSnapshot = await _firestore
          .collection('bets')
          .where('participantId', isEqualTo: userId)
          .get();

      final publicSnapshot = await _firestore
          .collection('bets')
          .where('visibility', isEqualTo: BetVisibility.public.toString().split('.').last)
          .get();

      // Combine and deduplicate bets
      final allBets = {
        ...creatorSnapshot.docs.map((doc) => Bet.fromFirestore(doc)),
        ...participantSnapshot.docs.map((doc) => Bet.fromFirestore(doc)),
        ...publicSnapshot.docs.map((doc) => Bet.fromFirestore(doc)),
      };

      // Sort by creation date (newest first)
      return allBets.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      throw AppError.network(
        'Failed to get user bets',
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