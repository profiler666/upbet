import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../bet/models/bet.dart';
import '../models/friend.dart';
import '../repositories/user_repository.dart';
import '../../../core/utils/error_handling.dart';

/// Service for managing friend-related operations
/// 
/// In BetPot v1.0, friendships are:
/// 1. Created automatically when users join each other's bets
/// 2. Permanent and cannot be manually removed
/// 3. Stored as a single record per user pair
class FriendService {
  final UserRepository _repository;
  final firebase_auth.FirebaseAuth _auth;

  /// Create a new instance of FriendService
  FriendService({
    required UserRepository repository,
    firebase_auth.FirebaseAuth? auth,
  })  : _repository = repository,
        _auth = auth ?? firebase_auth.FirebaseAuth.instance;

  /// Get the current user's friends
  /// 
  /// Returns a list of all friendships where the current user is either userId1 or userId2
  Future<List<Friend>> getFriends() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw AppError.permission('User not authenticated');
    }
    return _repository.getFriends();
  }

  /// Create a permanent friendship between two users
  /// 
  /// This is called automatically when a user joins another user's bet.
  /// The user IDs are stored in lexicographical order for consistency.
  /// 
  /// Throws [AppError] if:
  /// - Either user is not authenticated
  /// - Users are already friends
  /// - Users are the same person (self-friendship)
  /// - Network error occurs
  Future<Friend> createFriendship(String userId1, String userId2) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw AppError.permission('User not authenticated');
    }

    // Prevent self-friendships
    if (userId1 == userId2) {
      throw AppError.validation('Cannot create friendship with yourself');
    }

    // Only allow creating friendships if the current user is one of the users
    if (currentUser.uid != userId1 && currentUser.uid != userId2) {
      throw AppError.permission('Not authorized to create this friendship');
    }

    // Check if users are already friends
    final areAlreadyFriends = await _repository.areFriends(userId1, userId2);
    if (areAlreadyFriends) {
      throw AppError.state('Users are already friends');
    }

    return _repository.createFriendship(userId1, userId2);
  }

  /// Check if two users are friends
  /// 
  /// Returns true if a friendship exists between the users.
  /// The user IDs are compared in lexicographical order.
  /// 
  /// Throws [AppError] if:
  /// - Current user is not authenticated
  /// - Current user is not one of the users being checked
  Future<bool> areFriends(String userId1, String userId2) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw AppError.permission('User not authenticated');
    }

    // Only allow checking if the current user is one of the users
    if (currentUser.uid != userId1 && currentUser.uid != userId2) {
      throw AppError.permission('Not authorized to check this friendship');
    }

    return _repository.areFriends(userId1, userId2);
  }

  /// Get a friend's active participant bets
  /// 
  /// Returns a list of active bets where the specified friend is the participant.
  /// Only works if the current user is friends with the specified user.
  /// 
  /// Throws [AppError] if:
  /// - Current user is not authenticated
  /// - Current user is not friends with the specified user
  Future<List<Bet>> getFriendBets(String friendId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw AppError.permission('User not authenticated');
    }

    // Check if users are friends
    final areFriends = await _repository.areFriends(
      currentUser.uid,
      friendId,
    );
    if (!areFriends) {
      throw AppError.permission('Not authorized to view friend\'s bets');
    }

    // Get friend's participant bets and filter for active ones
    final bets = await _repository.getUserParticipantBets(friendId);
    return bets.where((bet) => bet.status == BetStatus.active).toList();
  }
} 