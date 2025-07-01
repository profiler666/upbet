import 'package:betpot/domain/bet/models/wishlist_item.dart';
import 'package:betpot/domain/bet/models/reward_category.dart';

/// Repository interface for wishlist operations
abstract class WishlistRepository {
  /// Add an item to user's wishlist
  /// 
  /// Throws [AppError] if:
  /// - User not found
  /// - Item already exists in wishlist
  /// - Network error
  Future<void> addToWishlist(String userId, String title, RewardCategory category);

  /// Remove an item from user's wishlist
  /// 
  /// Throws [AppError] if:
  /// - Item not found
  /// - User not authorized
  /// - Network error
  Future<void> removeFromWishlist(String itemId);

  /// Get user's wishlist with pagination
  /// 
  /// Returns a list of wishlist items for the user, ordered by creation date (newest first)
  /// Supports filtering by category and pagination
  Future<List<WishlistItem>> getUserWishlist(
    String userId, {
    int page = 0,
    RewardCategory? filter,
  });

  /// Check if an item exists in user's wishlist
  /// 
  /// Returns true if the item exists, false otherwise
  Future<bool> isInWishlist(String userId, String title, RewardCategory category);

  /// Get total count of wishlist items for a user
  /// 
  /// Used for pagination calculations
  Future<int> getWishlistCount(String userId, {RewardCategory? filter});

  /// Stream user's wishlist for real-time updates
  /// 
  /// Returns a stream that emits the wishlist whenever it changes
  Stream<List<WishlistItem>> watchUserWishlist(
    String userId, {
    RewardCategory? filter,
  });

  /// Get a specific wishlist item by ID
  /// 
  /// Returns null if the item doesn't exist
  Future<WishlistItem?> getWishlistItem(String itemId);
} 