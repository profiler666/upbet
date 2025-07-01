import 'package:betpot/core/utils/error_handling.dart';
import 'package:betpot/domain/bet/models/wishlist_item.dart';
import 'package:betpot/domain/bet/models/reward_category.dart';
import 'package:betpot/domain/bet/repositories/wishlist_repository.dart';

/// Service for managing user wishlists
class WishlistService {
  final WishlistRepository _repository;

  WishlistService({required WishlistRepository repository})
      : _repository = repository;

  /// Add a reward to user's wishlist
  /// 
  /// Validates input and handles business logic
  Future<void> addToWishlist(String userId, String title, RewardCategory category) async {
    // Validate inputs
    final titleError = _validateWishlistTitle(title);
    if (titleError != null) {
      throw AppError.validation(titleError);
    }

    if (userId.isEmpty) {
      throw AppError.validation('User ID is required');
    }

    await _repository.addToWishlist(userId, title.trim(), category);
  }

  /// Remove an item from user's wishlist
  /// 
  /// Validates permissions and handles business logic
  Future<void> removeFromWishlist(String itemId, String userId) async {
    if (itemId.isEmpty) {
      throw AppError.validation('Item ID is required');
    }

    if (userId.isEmpty) {
      throw AppError.validation('User ID is required');
    }

    // Verify the item belongs to the user
    final item = await _repository.getWishlistItem(itemId);
    if (item == null) {
      throw AppError.notFound('Wishlist item not found');
    }

    if (item.userId != userId) {
      throw AppError.permission('You can only remove your own wishlist items');
    }

    await _repository.removeFromWishlist(itemId);
  }

  /// Get user's wishlist with pagination and filtering
  /// 
  /// Returns paginated list of wishlist items
  Future<List<WishlistItem>> getUserWishlist(
    String userId, {
    int page = 0,
    RewardCategory? filter,
  }) async {
    if (userId.isEmpty) {
      throw AppError.validation('User ID is required');
    }

    if (page < 0) {
      throw AppError.validation('Page number must be non-negative');
    }

    return await _repository.getUserWishlist(
      userId,
      page: page,
      filter: filter,
    );
  }

  /// Check if a reward is in user's wishlist
  /// 
  /// Returns true if the item exists in the user's wishlist
  Future<bool> isInWishlist(String userId, String title, RewardCategory category) async {
    if (userId.isEmpty) {
      throw AppError.validation('User ID is required');
    }

    final titleError = _validateWishlistTitle(title);
    if (titleError != null) {
      throw AppError.validation(titleError);
    }

    return await _repository.isInWishlist(userId, title.trim(), category);
  }

  /// Get total count of wishlist items for pagination
  /// 
  /// Returns the total number of items matching the filter
  Future<int> getWishlistCount(String userId, {RewardCategory? filter}) async {
    if (userId.isEmpty) {
      throw AppError.validation('User ID is required');
    }

    return await _repository.getWishlistCount(userId, filter: filter);
  }

  /// Stream user's wishlist for real-time updates
  /// 
  /// Returns a stream that emits the wishlist whenever it changes
  Stream<List<WishlistItem>> watchUserWishlist(
    String userId, {
    RewardCategory? filter,
  }) {
    if (userId.isEmpty) {
      throw AppError.validation('User ID is required');
    }

    return _repository.watchUserWishlist(userId, filter: filter);
  }

  /// Get a specific wishlist item
  /// 
  /// Returns the wishlist item or null if not found
  Future<WishlistItem?> getWishlistItem(String itemId) async {
    if (itemId.isEmpty) {
      throw AppError.validation('Item ID is required');
    }

    return await _repository.getWishlistItem(itemId);
  }

  /// Validate wishlist item title
  /// 
  /// Returns error message if invalid, null if valid
  String? _validateWishlistTitle(String? title) {
    if (title == null || title.isEmpty) {
      return 'Reward title is required';
    }

    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      return 'Reward title cannot be empty';
    }

    if (trimmedTitle.length < 3) {
      return 'Reward title must be at least 3 characters';
    }

    if (trimmedTitle.length > 100) {
      return 'Reward title must be at most 100 characters';
    }

    if (trimmedTitle.split('\n').length > 2) {
      return 'Reward title must be at most 2 lines';
    }

    return null;
  }
} 