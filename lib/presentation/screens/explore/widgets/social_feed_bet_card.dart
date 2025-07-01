import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/feed_bet_preview.dart';
import 'package:betpot/domain/bet/models/bet_category.dart';
import 'package:betpot/domain/bet/models/bet_frequency.dart';
import 'package:betpot/domain/bet/models/reward.dart';
import 'package:betpot/domain/bet/services/reward_service.dart';
import 'package:betpot/domain/user/repositories/user_repository.dart';
import 'package:betpot/domain/bet/services/wishlist_service.dart';
import 'package:betpot/presentation/shared/buttons.dart';
import 'package:betpot/presentation/shared/wishlist_icon.dart';
import 'package:betpot/features/view_progress/presentation/widgets/reward_list.dart';
import 'package:betpot/domain/bet/models/reward_category.dart' as rc;
import 'package:betpot/domain/user/models/user.dart';

/// Optimized social feed bet card with better UX
/// Single card design with improved spacing and text handling
class SocialFeedBetCard extends StatefulWidget {
  final FeedBetPreview bet;
  final RewardService rewardService;
  final UserRepository userRepository;
  final WishlistService wishlistService;
  final String currentUserId;
  final VoidCallback onTryIt;

  const SocialFeedBetCard({
    super.key,
    required this.bet,
    required this.rewardService,
    required this.userRepository,
    required this.wishlistService,
    required this.currentUserId,
    required this.onTryIt,
  });

  @override
  State<SocialFeedBetCard> createState() => _SocialFeedBetCardState();
}

class _SocialFeedBetCardState extends State<SocialFeedBetCard> {
  Reward? _initialReward;
  bool _isLoadingReward = true;
  bool _isInWishlist = false;
  bool _isCheckingWishlist = true;

  // New: Creator user profile
  User? _creatorUser;
  bool _isLoadingCreator = true;

  @override
  void initState() {
    super.initState();
    _loadCreatorUser();
    _loadInitialReward();
    _checkWishlistStatus();
  }

  Future<void> _loadCreatorUser() async {
    setState(() { _isLoadingCreator = true; });
    try {
      final user = await widget.userRepository.getUser(widget.bet.creatorId);
      setState(() {
        _creatorUser = user;
        _isLoadingCreator = false;
      });
    } catch (e) {
      setState(() { _isLoadingCreator = false; });
    }
  }

  Future<void> _loadInitialReward() async {
    try {
      final rewards = await widget.rewardService.getRewards(widget.bet.id).first;
      if (rewards.isNotEmpty) {
        setState(() {
          _initialReward = rewards.first;
          _isLoadingReward = false;
        });
      } else {
        setState(() {
          _isLoadingReward = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingReward = false;
      });
    }
  }

  Future<void> _checkWishlistStatus() async {
    if (_initialReward == null) return;
    
    try {
      final isInWishlist = await widget.wishlistService.isInWishlist(
        widget.currentUserId,
        _initialReward!.title,
        _initialReward!.category,
      );
      setState(() {
        _isInWishlist = isInWishlist;
        _isCheckingWishlist = false;
      });
    } catch (e) {
      setState(() {
        _isCheckingWishlist = false;
      });
    }
  }

  Future<void> _toggleWishlist() async {
    if (_initialReward == null || _isCheckingWishlist) return;

    try {
      await widget.wishlistService.addToWishlist(
        widget.currentUserId,
        _initialReward!.title,
        _initialReward!.category,
      );
      
      setState(() {
        _isInWishlist = !_isInWishlist;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update wishlist: $e')),
        );
      }
    }
  }

  void _showRewardList() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Icon(
                    Icons.card_giftcard,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Reward Pot',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RewardList(
                betId: widget.bet.id,
                rewardService: widget.rewardService,
                userRepository: widget.userRepository,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // New: Avatar and display name at the top
              Center(
                child: _isLoadingCreator
                    ? const CircleAvatar(radius: 24, backgroundColor: Colors.grey)
                    : CircleAvatar(
                        radius: 24,
                        backgroundImage: NetworkImage(
                          _creatorUser?.avatarUrl ?? 'https://ui-avatars.com/api/?name=User&background=random',
                        ),
                        backgroundColor: Colors.grey[200],
                      ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  _creatorUser?.displayNameOrUsername ?? 'User',
                  style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 8),
              // Challenge section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.bet.challengeText,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_getFrequencyDisplayName(widget.bet.frequency)} • ${widget.bet.durationInWeeks} week${widget.bet.durationInWeeks > 1 ? 's' : ''}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Pot section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondaryContainer.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.card_giftcard,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${widget.bet.rewardCount} in pot',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _showRewardList,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.visibility, size: 16),
                          const SizedBox(width: 4),
                          Text('View', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Initial Reward section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.tertiaryContainer.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _isLoadingReward
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : _initialReward != null
                        ? Row(
                            children: [
                              Icon(
                                Icons.star,
                                size: 16,
                                color: theme.colorScheme.secondary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _initialReward!.title,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 12,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Container(
                                      margin: const EdgeInsets.only(top: 2),
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.secondaryContainer,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        _getRewardCategoryDisplayName(_initialReward!.category),
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          color: theme.colorScheme.onSecondaryContainer,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!_isCheckingWishlist)
                                GestureDetector(
                                  onTap: _toggleWishlist,
                                  child: WishlistIcon(
                                    title: _initialReward!.title,
                                    category: _initialReward!.category,
                                    size: 16,
                                  ),
                                ),
                            ],
                          )
                        : Text(
                            'No reward',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
              ),
              const SizedBox(height: 10),
              // Actions section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 38,
                  child: BetPotButton.primary(
                    onPressed: widget.onTryIt,
                    child: Text(
                      'Try it',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getCategoryDisplayName(BetCategory category) {
    switch (category) {
      case BetCategory.routine:
        return 'Routine';
      case BetCategory.nutrition:
        return 'Nutrition';
      case BetCategory.wellness:
        return 'Wellness';
      case BetCategory.finances:
        return 'Finances';
      case BetCategory.creativity:
        return 'Creativity';
    }
  }

  String _getFrequencyDisplayName(BetFrequency frequency) {
    switch (frequency) {
      case BetFrequency.daily:
        return 'Daily';
      case BetFrequency.weekly:
        return 'Weekly';
    }
  }

  String _getRewardCategoryDisplayName(rc.RewardCategory category) {
    switch (category) {
      case rc.RewardCategory.selfCare:
        return 'Self Care';
      case rc.RewardCategory.adventure:
        return 'Adventure';
      case rc.RewardCategory.experience:
        return 'Experience';
      case rc.RewardCategory.lifestyle:
        return 'Lifestyle';
      case rc.RewardCategory.celebration:
        return 'Celebration';
      case rc.RewardCategory.cash:
        return 'Cash';
    }
  }
} 