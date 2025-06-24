import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:path_provider/path_provider.dart';
import '../utils/error_handling.dart';
import '../../domain/bet/models/bet_category.dart';
import '../../domain/bet/models/reward_category.dart';

/// Service for managing all image assets in BetPot
/// Handles local assets, remote assets, caching, and optimization
class ImageAssetService {
  // Cache configuration
  static const int _maxCacheSize = 100 * 1024 * 1024; // 100MB
  static const Duration _cacheExpiry = Duration(days: 30);

  /// Get local category image for bet categories
  static String getBetCategoryImage(BetCategory category) {
    return 'assets/images/categories/bet/${category.name}.png';
  }

  /// Get local category image for reward categories
  static String getRewardCategoryImage(RewardCategory category) {
    return 'assets/images/categories/reward/${category.name}.png';
  }

  /// Get challenge-specific image with fallback to category image
  Future<Widget> getChallengeImage({
    required String challengeId,
    required BetCategory category,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Widget? errorWidget,
  }) async {
    try {
      // Try to get challenge-specific image from remote storage
      final challengeImageUrl = await _getChallengeImageUrl(challengeId);
      
      if (challengeImageUrl != null) {
        return CachedNetworkImage(
          imageUrl: challengeImageUrl,
          width: width,
          height: height,
          fit: fit,
          placeholder: (context, url) => 
              placeholder ?? _buildCategoryPlaceholder(category),
          errorWidget: (context, url, error) => 
              errorWidget ?? _buildCategoryPlaceholder(category),
          memCacheWidth: width?.toInt(),
          memCacheHeight: height?.toInt(),
        );
      }
    } catch (e) {
      // Fallback to category image on error
    }

    // Fallback to category image
    return Image.asset(
      getBetCategoryImage(category),
      width: width,
      height: height,
      fit: fit,
    );
  }

  /// Get reward-specific image with fallback to category image
  Future<Widget> getRewardImage({
    required String rewardId,
    required RewardCategory category,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Widget? errorWidget,
  }) async {
    try {
      // Try to get reward-specific image from remote storage
      final rewardImageUrl = await _getRewardImageUrl(rewardId);
      
      if (rewardImageUrl != null) {
        return CachedNetworkImage(
          imageUrl: rewardImageUrl,
          width: width,
          height: height,
          fit: fit,
          placeholder: (context, url) => 
              placeholder ?? _buildCategoryPlaceholder(category),
          errorWidget: (context, url, error) => 
              errorWidget ?? _buildCategoryPlaceholder(category),
          memCacheWidth: width?.toInt(),
          memCacheHeight: height?.toInt(),
        );
      }
    } catch (e) {
      // Fallback to category image on error
    }

    // Fallback to category image
    return Image.asset(
      getRewardCategoryImage(category),
      width: width,
      height: height,
      fit: fit,
    );
  }

  /// Upload challenge image (placeholder for future Firebase Storage implementation)
  Future<String> uploadChallengeImage({
    required String challengeId,
    required File imageFile,
    required String userId,
  }) async {
    // TODO: Implement Firebase Storage upload
    // For now, return a placeholder URL
    throw AppError.network('Image upload not yet implemented');
  }

  /// Upload reward image (placeholder for future Firebase Storage implementation)
  Future<String> uploadRewardImage({
    required String rewardId,
    required File imageFile,
    required String userId,
  }) async {
    // TODO: Implement Firebase Storage upload
    // For now, return a placeholder URL
    throw AppError.network('Image upload not yet implemented');
  }

  /// Delete challenge image (placeholder for future Firebase Storage implementation)
  Future<void> deleteChallengeImage(String challengeId) async {
    // TODO: Implement Firebase Storage deletion
    throw AppError.network('Image deletion not yet implemented');
  }

  /// Delete reward image (placeholder for future Firebase Storage implementation)
  Future<void> deleteRewardImage(String rewardId) async {
    // TODO: Implement Firebase Storage deletion
    throw AppError.network('Image deletion not yet implemented');
  }

  /// Clear image cache
  Future<void> clearCache() async {
    try {
      final cacheDir = await getTemporaryDirectory();
      final imageCacheDir = Directory('${cacheDir.path}/image_cache');
      if (await imageCacheDir.exists()) {
        await imageCacheDir.delete(recursive: true);
      }
    } catch (e) {
      // Cache clearing is not critical, just log the error
      debugPrint('Failed to clear image cache: $e');
    }
  }

  /// Get cache size
  Future<int> getCacheSize() async {
    try {
      final cacheDir = await getTemporaryDirectory();
      final imageCacheDir = Directory('${cacheDir.path}/image_cache');
      if (!await imageCacheDir.exists()) return 0;

      int totalSize = 0;
      await for (final file in imageCacheDir.list(recursive: true)) {
        if (file is File) {
          totalSize += await file.length();
        }
      }
      return totalSize;
    } catch (e) {
      return 0;
    }
  }

  // Private helper methods

  Future<String?> _getChallengeImageUrl(String challengeId) async {
    // TODO: Implement Firebase Storage retrieval
    // For now, return null to trigger fallback to category image
    return null;
  }

  Future<String?> _getRewardImageUrl(String rewardId) async {
    // TODO: Implement Firebase Storage retrieval
    // For now, return null to trigger fallback to category image
    return null;
  }

  Widget _buildCategoryPlaceholder(dynamic category) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.image,
        color: Colors.grey[400],
        size: 32,
      ),
    );
  }
}

/// Provider for ImageAssetService
class ImageAssetServiceProvider {
  static final ImageAssetService _instance = ImageAssetService();
  
  static ImageAssetService get instance => _instance;
} 