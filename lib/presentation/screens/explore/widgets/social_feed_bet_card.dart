import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/feed_bet_preview.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/models/reward.dart';
import 'package:betpot/domain/bet/services/reward_service.dart';
import 'package:betpot/domain/user/repositories/user_repository.dart';
import 'package:betpot/domain/bet/services/wishlist_service.dart';
import 'package:betpot/presentation/shared/buttons.dart';
import 'package:betpot/presentation/shared/wishlist_icon.dart';
import 'package:betpot/features/view_progress/presentation/widgets/reward_list.dart';
import 'package:betpot/domain/bet/models/reward_category.dart' as rc;
import 'package:betpot/domain/user/models/user.dart';
import 'package:betpot/presentation/shared/common.dart';
import 'package:go_router/go_router.dart';
import 'package:betpot/presentation/core/category_color_util.dart';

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

  List<Reward> _rewards = [];
  int _rewardIndex = 0;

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
      setState(() {
        _rewards = rewards;
        _initialReward = rewards.isNotEmpty ? rewards.first : null;
        _isLoadingReward = false;
        _rewardIndex = 0;
      });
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

  void _cycleReward(int direction) {
    if (_rewards.isEmpty) return;
    setState(() {
      _rewardIndex = (_rewardIndex + direction) % _rewards.length;
      if (_rewardIndex < 0) _rewardIndex += _rewards.length;
      _initialReward = _rewards[_rewardIndex];
    });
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
    final categoryColor = CategoryColorUtil.getPrimary(widget.bet.category);
    final categoryLight = CategoryColorUtil.getLight(widget.bet.category);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row 1: Avatar, Name, Category
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _isLoadingCreator
                        ? const CircleAvatar(radius: 24, backgroundColor: Colors.grey)
                        : Stack(
                            clipBehavior: Clip.none,
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundImage: NetworkImage(
                                  _creatorUser?.avatarUrl ?? 'https://ui-avatars.com/api/?name=User&background=random',
                                ),
                                backgroundColor: Colors.grey[200],
                              ),
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: KarmaPointsBadge(
                                  karmaPoints: _creatorUser?.karmaPoints ?? 0,
                                  size: 18,
                                ),
                              ),
                            ],
                          ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _creatorUser?.displayNameOrUsername ?? 'User',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: categoryLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        widget.bet.category.name.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: categoryColor,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Add minimum padding above the challenge title row
                const SizedBox(height: 10),
                // Row 2: Challenge title (left), Copy button (right), vertically centered in fixed height
                SizedBox(
                  height: 48, // enough for 2 lines of text
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            widget.bet.challengeText,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textHeightBehavior: const TextHeightBehavior(
                              applyHeightToFirstAscent: false,
                              applyHeightToLastDescent: true,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.colorScheme.surface,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Icon(
                              Icons.file_copy,
                              size: 18,
                              color: categoryColor,
                            ),
                          ),
                        ),
                        color: categoryColor,
                        onPressed: widget.onTryIt,
                        splashRadius: 20,
                      ),
                    ],
                  ),
                ),
                // Add minimum padding below the challenge title row
                const SizedBox(height: 10),
                // Row 3: Frequency (left), Completion ratio (right, bottom-aligned)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Icon(Icons.calendar_today, size: 16, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Text(
                      _getFrequencyDisplayName(widget.bet.frequency),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        '${widget.bet.completionCount}/${widget.bet.durationInWeeks * (widget.bet.frequency == BetFrequency.daily ? 7 : 1)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: categoryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Progress bar (full width)
                SizedBox(
                  width: double.infinity,
                  child: LinearProgressIndicator(
                    value: widget.bet.completionCount /
                        (widget.bet.durationInWeeks * (widget.bet.frequency == BetFrequency.daily ? 7 : 1)),
                    minHeight: 6,
                    backgroundColor: categoryLight,
                    valueColor: AlwaysStoppedAnimation<Color>(categoryColor),
                  ),
                ),
                const SizedBox(height: 18),
                // Rewards row
                Row(
                  children: [
                    Text(
                      'REWARDS',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      constraints: const BoxConstraints(minWidth: 28),
                      child: Text(
                        '${widget.bet.rewardCount}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      color: categoryColor,
                      onPressed: () {
                        context.push('/bet/${widget.bet.id}/rewards/add');
                      },
                      splashRadius: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Divider(height: 1, thickness: 0.7, color: theme.dividerColor.withOpacity(0.18)),
                // Add minimum padding above the reward preview row
                const SizedBox(height: 10),
                // Reward preview row: arrows, emoji, centered title
                _isLoadingReward
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : _rewards.isNotEmpty
                        ? Row(
                            children: [
                              if (_rewards.length > 1)
                                IconButton(
                                  icon: const Icon(Icons.chevron_left),
                                  onPressed: () => _cycleReward(-1),
                                  splashRadius: 20,
                                ),
                              if (_rewards.length == 1)
                                const SizedBox(width: 40),
                              Expanded(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Text(
                                      _getRewardCategoryEmoji(_initialReward!.category),
                                      style: const TextStyle(fontSize: 22),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        _initialReward!.title,
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 15,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_rewards.length > 1)
                                IconButton(
                                  icon: const Icon(Icons.chevron_right),
                                  onPressed: () => _cycleReward(1),
                                  splashRadius: 20,
                                ),
                              if (_rewards.length == 1)
                                const SizedBox(width: 40),
                            ],
                          )
                        : Text(
                            'No reward',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                // Add minimum padding below the reward preview row
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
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

  String _getRewardCategoryEmoji(rc.RewardCategory category) {
    switch (category) {
      case rc.RewardCategory.selfCare:
        return '🛁';
      case rc.RewardCategory.adventure:
        return '🏞️';
      case rc.RewardCategory.experience:
        return '🎟️';
      case rc.RewardCategory.lifestyle:
        return '🏡';
      case rc.RewardCategory.celebration:
        return '🎉';
      case rc.RewardCategory.cash:
        return '💸';
    }
  }
} 