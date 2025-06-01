import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../bet/models/bet.dart';
import '../models/friend.dart';
import '../repositories/user_repository.dart';
import '../../../core/utils/error_handling.dart';

/// Service for managing friend-related operations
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
  Future<List<Friend>> getFriends() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw AppError.permission('User not authenticated');
    }
    return _repository.getFriends();
  }

  /// Get pending friend requests for the current user
  Future<List<Friend>> getPendingRequests() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw AppError.permission('User not authenticated');
    }
    return _repository.getPendingRequests();
  }

  /// Send a friend request to another user
  Future<Friend> sendFriendRequest(String addresseeId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw AppError.permission('User not authenticated');
    }

    if (currentUser.uid == addresseeId) {
      throw AppError.validation('Cannot send friend request to yourself');
    }

    // Check if users are already friends
    final areAlreadyFriends = await _repository.areFriends(
      currentUser.uid,
      addresseeId,
    );
    if (areAlreadyFriends) {
      throw AppError.state('Users are already friends');
    }

    return _repository.sendFriendRequest(addresseeId);
  }

  /// Accept a friend request
  Future<Friend> acceptFriendRequest(String requestId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw AppError.permission('User not authenticated');
    }

    // Get the request to validate it
    final requests = await _repository.getPendingRequests();
    final request = requests.firstWhere(
      (r) => r.id == requestId,
      orElse: () => throw AppError.notFound('Friend request not found'),
    );

    if (request.addresseeId != currentUser.uid) {
      throw AppError.permission('Not authorized to accept this request');
    }

    return _repository.acceptFriendRequest(requestId);
  }

  /// Reject a friend request
  Future<Friend> rejectFriendRequest(String requestId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw AppError.permission('User not authenticated');
    }

    // Get the request to validate it
    final requests = await _repository.getPendingRequests();
    final request = requests.firstWhere(
      (r) => r.id == requestId,
      orElse: () => throw AppError.notFound('Friend request not found'),
    );

    if (request.addresseeId != currentUser.uid) {
      throw AppError.permission('Not authorized to reject this request');
    }

    return _repository.rejectFriendRequest(requestId);
  }

  /// Remove a friend
  Future<void> removeFriend(String friendId) async {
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
      throw AppError.state('Users are not friends');
    }

    await _repository.removeFriend(friendId);
  }

  /// Check if two users are friends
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

  /// Get a friend's active bets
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

    // Get friend's bets and filter for active ones
    final bets = await _repository.getUserBets(friendId);
    return bets.where((bet) => bet.status == BetStatus.active).toList();
  }
} 