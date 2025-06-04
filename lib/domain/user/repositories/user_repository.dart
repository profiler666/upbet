import '../../../core/utils/error_handling.dart';
import '../models/user.dart';
import '../models/friend.dart';
import '../../bet/models/bet.dart';

/// Repository interface for user operations
abstract class UserRepository {
  // User Profile Operations
  /// Create a new user profile
  /// 
  /// Throws [AppError] if:
  /// - User with same ID already exists
  /// - Required fields are missing
  Future<User> createUser(User user);

  /// Get a user profile by ID
  /// 
  /// Returns null if user not found
  Future<User?> getUser(String userId);

  /// Get multiple user profiles by their IDs
  /// 
  /// Returns only existing users, filters out non-existent ones
  Future<List<User>> getUsers(List<String> userIds);

  /// Update a user's profile
  /// 
  /// Throws [AppError] if:
  /// - User not found
  /// - Display name is invalid (if provided)
  /// - Not authorized to update this user
  Future<User> updateUser(
    String userId, {
    required String? displayName,
    String? photoUrl,
  });

  /// Delete a user and all their data
  /// 
  /// Throws [AppError] if:
  /// - User not found
  /// - Not authorized to delete this user
  Future<void> deleteUser(String userId);

  /// Search users by username or display name
  /// 
  /// Returns up to 20 matching users
  /// Case-insensitive search
  Future<List<User>> searchUsers(String query);

  /// Update a user's last active time
  /// 
  /// Throws [AppError] if:
  /// - User not found
  /// - Not authorized to update this user
  Future<void> updateLastActive(String userId);

  // Friend Operations
  /// Get a list of friends for the current user
  /// 
  /// Throws [AppError] if:
  /// - No user signed in
  Future<List<Friend>> getFriends();

  /// Get a list of pending friend requests for the current user
  /// 
  /// Throws [AppError] if:
  /// - No user signed in
  Future<List<Friend>> getPendingRequests();

  /// Send a friend request to another user
  /// 
  /// Throws [AppError] if:
  /// - No user signed in
  /// - Target user not found
  /// - Friendship already exists
  /// - Cannot send request to self
  Future<Friend> sendFriendRequest(String addresseeId);

  /// Accept a friend request
  /// 
  /// Throws [AppError] if:
  /// - No user signed in
  /// - Request not found
  /// - Not authorized to accept this request
  /// - Request is not pending
  Future<Friend> acceptFriendRequest(String requestId);

  /// Reject a friend request
  /// 
  /// Throws [AppError] if:
  /// - No user signed in
  /// - Request not found
  /// - Not authorized to reject this request
  /// - Request is not pending
  Future<Friend> rejectFriendRequest(String requestId);

  /// Remove a friend
  /// 
  /// Throws [AppError] if:
  /// - No user signed in
  /// - Friendship not found
  /// - Not authorized to remove this friendship
  Future<void> removeFriend(String friendId);

  /// Check if two users are friends
  /// 
  /// Returns true if both users exist and have an accepted friendship
  Future<bool> areFriends(String userId1, String userId2);

  // Bet Operations
  /// Get a user's bets
  /// 
  /// Returns:
  /// - Bets created by the user
  /// - Bets where user is a participant
  /// - Public bets
  /// 
  /// Sorted by creation date (newest first)
  Future<List<Bet>> getUserBets(String userId);

  // Validation Methods
  /// Validate a display name
  /// 
  /// Returns null if valid, error message if invalid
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

  /// Validate a username
  /// 
  /// Returns null if valid, error message if invalid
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
} 