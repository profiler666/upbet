import 'package:flutter/material.dart';
import '../../core/services/image_asset_service.dart';
import '../../domain/bet/models/bet_category.dart';
import '../../domain/bet/models/reward_category.dart';

/// Reusable widget for displaying challenge images with fallback
class ChallengeImageWidget extends StatelessWidget {
  final String challengeId;
  final BetCategory category;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;
  final BorderRadius? borderRadius;

  const ChallengeImageWidget({
    super.key,
    required this.challengeId,
    required this.category,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: ImageAssetServiceProvider.instance.getChallengeImage(
        challengeId: challengeId,
        category: category,
        width: width,
        height: height,
        fit: fit,
        placeholder: placeholder,
        errorWidget: errorWidget,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingPlaceholder();
        }
        
        if (snapshot.hasError || !snapshot.hasData) {
          return _buildErrorPlaceholder();
        }
        
        return ClipRRect(
          borderRadius: borderRadius ?? BorderRadius.circular(8),
          child: snapshot.data!,
        );
      },
    );
  }

  Widget _buildLoadingPlaceholder() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: borderRadius ?? BorderRadius.circular(8),
      ),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorPlaceholder() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: borderRadius ?? BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.image,
        color: Colors.grey[400],
        size: 32,
      ),
    );
  }
}

/// Reusable widget for displaying reward images with fallback
class RewardImageWidget extends StatelessWidget {
  final String rewardId;
  final RewardCategory category;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;
  final BorderRadius? borderRadius;

  const RewardImageWidget({
    super.key,
    required this.rewardId,
    required this.category,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: ImageAssetServiceProvider.instance.getRewardImage(
        rewardId: rewardId,
        category: category,
        width: width,
        height: height,
        fit: fit,
        placeholder: placeholder,
        errorWidget: errorWidget,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingPlaceholder();
        }
        
        if (snapshot.hasError || !snapshot.hasData) {
          return _buildErrorPlaceholder();
        }
        
        return ClipRRect(
          borderRadius: borderRadius ?? BorderRadius.circular(8),
          child: snapshot.data!,
        );
      },
    );
  }

  Widget _buildLoadingPlaceholder() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: borderRadius ?? BorderRadius.circular(8),
      ),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorPlaceholder() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: borderRadius ?? BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.image,
        color: Colors.grey[400],
        size: 32,
      ),
    );
  }
}

/// Widget for displaying category images (local assets only)
class CategoryImageWidget extends StatelessWidget {
  final BetCategory? betCategory;
  final RewardCategory? rewardCategory;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const CategoryImageWidget({
    super.key,
    this.betCategory,
    this.rewardCategory,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  }) : assert(betCategory != null || rewardCategory != null);

  @override
  Widget build(BuildContext context) {
    final imagePath = betCategory != null
        ? ImageAssetService.getBetCategoryImage(betCategory!)
        : ImageAssetService.getRewardCategoryImage(rewardCategory!);

    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(8),
      child: Image.asset(
        imagePath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: borderRadius ?? BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.image,
              color: Colors.grey[400],
              size: 32,
            ),
          );
        },
      ),
    );
  }
}

/// Widget for displaying user avatars
class AvatarImageWidget extends StatelessWidget {
  final String avatarName;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const AvatarImageWidget({
    super.key,
    required this.avatarName,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(width != null ? width! / 2 : 20),
      child: Image.asset(
        'assets/images/avatars/$avatarName.png',
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: borderRadius ?? BorderRadius.circular(width != null ? width! / 2 : 20),
            ),
            child: Icon(
              Icons.person,
              color: Colors.grey[400],
              size: width != null ? width! * 0.5 : 20,
            ),
          );
        },
      ),
    );
  }
}

/// Example usage widget showing how to use all image widgets
class ImageAssetExampleWidget extends StatelessWidget {
  const ImageAssetExampleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Asset Examples'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Challenge Images',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            // Challenge image with remote fallback
            ChallengeImageWidget(
              challengeId: 'challenge_123',
              category: BetCategory.routine,
              width: 200,
              height: 150,
            ),
            const SizedBox(height: 16),
            
            // Reward image with remote fallback
            const Text(
              'Reward Images',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            RewardImageWidget(
              rewardId: 'reward_456',
              category: RewardCategory.selfCare,
              width: 200,
              height: 150,
            ),
            const SizedBox(height: 16),
            
            // Category images (local only)
            const Text(
              'Category Images',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                CategoryImageWidget(
                  betCategory: BetCategory.routine,
                  width: 100,
                  height: 100,
                ),
                const SizedBox(width: 16),
                CategoryImageWidget(
                  rewardCategory: RewardCategory.selfCare,
                  width: 100,
                  height: 100,
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Avatar images
            const Text(
              'Avatar Images',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                AvatarImageWidget(
                  avatarName: 'binkly',
                  width: 60,
                  height: 60,
                ),
                const SizedBox(width: 16),
                AvatarImageWidget(
                  avatarName: 'biscuit',
                  width: 60,
                  height: 60,
                ),
                const SizedBox(width: 16),
                AvatarImageWidget(
                  avatarName: 'cheddar',
                  width: 60,
                  height: 60,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
} 