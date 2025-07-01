import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:betpot/core/utils/error_handling.dart';
import 'package:betpot/domain/bet/models/wishlist_item.dart';
import 'package:betpot/domain/bet/models/reward_category.dart';
import 'package:betpot/domain/bet/repositories/wishlist_repository.dart';

/// Firestore implementation of WishlistRepository
class FirestoreWishlistRepository implements WishlistRepository {
  final FirebaseFirestore _firestore;
  static const int _pageSize = 20;

  FirestoreWishlistRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _wishlists =>
      _firestore.collection('wishlists');

  @override
  Future<void> addToWishlist(String userId, String title, RewardCategory category) async {
    try {
      // Check if item already exists
      final existingQuery = await _wishlists
          .where('userId', isEqualTo: userId)
          .where('title', isEqualTo: title)
          .where('category', isEqualTo: category.name)
          .get();

      if (existingQuery.docs.isNotEmpty) {
        throw AppError.state('This reward is already in your wishlist');
      }

      // Create new wishlist item
      final item = WishlistItem(
        id: const Uuid().v4(),
        userId: userId,
        title: title,
        category: category,
        createdAt: DateTime.now(),
      );

      await _wishlists.doc(item.id).set(item.toFirestore());
    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError.handleFirebaseError(e);
    }
  }

  @override
  Future<void> removeFromWishlist(String itemId) async {
    try {
      final doc = await _wishlists.doc(itemId).get();
      if (!doc.exists) {
        throw AppError.notFound('Wishlist item not found');
      }

      await _wishlists.doc(itemId).delete();
    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError.handleFirebaseError(e);
    }
  }

  @override
  Future<List<WishlistItem>> getUserWishlist(
    String userId, {
    int page = 0,
    RewardCategory? filter,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _wishlists
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true);

      if (filter != null) {
        query = query.where('category', isEqualTo: filter.name);
      }

      // For pagination, we need to get all results and slice them
      // This is not ideal for large datasets, but Firestore doesn't support offset
      final snapshot = await query.get();
      final allDocs = snapshot.docs
          .map((doc) => WishlistItem.fromFirestore(doc.data()))
          .toList();

      final startIndex = page * _pageSize;
      final endIndex = startIndex + _pageSize;
      
      if (startIndex >= allDocs.length) {
        return [];
      }

      return allDocs.sublist(startIndex, endIndex > allDocs.length ? allDocs.length : endIndex);
    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError.handleFirebaseError(e);
    }
  }

  @override
  Future<bool> isInWishlist(String userId, String title, RewardCategory category) async {
    try {
      final query = await _wishlists
          .where('userId', isEqualTo: userId)
          .where('title', isEqualTo: title)
          .where('category', isEqualTo: category.name)
          .limit(1)
          .get();

      return query.docs.isNotEmpty;
    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError.handleFirebaseError(e);
    }
  }

  @override
  Future<int> getWishlistCount(String userId, {RewardCategory? filter}) async {
    try {
      Query<Map<String, dynamic>> query = _wishlists.where('userId', isEqualTo: userId);

      if (filter != null) {
        query = query.where('category', isEqualTo: filter.name);
      }

      final snapshot = await query.get();
      return snapshot.docs.length;
    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError.handleFirebaseError(e);
    }
  }

  @override
  Stream<List<WishlistItem>> watchUserWishlist(
    String userId, {
    RewardCategory? filter,
  }) {
    try {
      Query<Map<String, dynamic>> query = _wishlists
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true);

      if (filter != null) {
        query = query.where('category', isEqualTo: filter.name);
      }

      return query.snapshots().map((snapshot) => snapshot.docs
          .map((doc) => WishlistItem.fromFirestore(doc.data()))
          .toList());
    } catch (e) {
      throw AppError.handleFirebaseError(e);
    }
  }

  @override
  Future<WishlistItem?> getWishlistItem(String itemId) async {
    try {
      final doc = await _wishlists.doc(itemId).get();
      if (!doc.exists) return null;
      return WishlistItem.fromFirestore(doc.data()!);
    } catch (e) {
      if (e is AppError) rethrow;
      throw AppError.handleFirebaseError(e);
    }
  }
} 