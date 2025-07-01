import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/services/reward_service.dart';
import 'package:betpot/domain/bet/services/wishlist_service.dart';
import 'package:betpot/domain/user/repositories/user_repository.dart';
import 'package:betpot/domain/bet/models/reward_category.dart' as rc;
import 'package:betpot/features/view_progress/presentation/widgets/reward_list.dart';

/// A specialized card widget for displaying bets in friend profile screen
/// Includes an "Add Reward" button for active bets
class FriendBetCard extends StatelessWidget {
  final Bet bet;
  final VoidCallback? onTap;
  final RewardService rewardService;
  final UserRepository userRepository;
  final String currentUserId;
  final VoidCallback? onRewardAdded;

  const FriendBetCard({
    super.key,
    required this.bet,
    this.onTap,
    required this.rewardService,
    required this.userRepository,
    required this.currentUserId,
    this.onRewardAdded,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Debug print to verify this widget is being used
    print('🎯 [FriendBetCard] Building card for bet: ${bet.id} with status: ${bet.status}');
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with category icon
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(bet.category).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _getCategoryIcon(bet.category),
                        color: _getCategoryColor(bet.category),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bet.category.name.toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            bet.frequency.name,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Challenge text
                Text(
                  bet.challengeText,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Progress bar
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progress',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '${bet.completionCount}/${bet.durationInWeeks * (bet.frequency == BetFrequency.daily ? 7 : 1)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: bet.durationInWeeks * (bet.frequency == BetFrequency.daily ? 7 : 1) > 0
                          ? bet.completionCount / (bet.durationInWeeks * (bet.frequency == BetFrequency.daily ? 7 : 1))
                          : 0.0,
                      backgroundColor: theme.colorScheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        bet.status == BetStatus.completed
                            ? Colors.green
                            : bet.status == BetStatus.failed
                                ? Colors.red
                                : theme.colorScheme.primary,
                      ),
                      minHeight: 8,
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Rewards row
                Row(
                  children: [
                    // Rewards (tappable)
                    GestureDetector(
                      onTap: () => _showRewardList(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.card_giftcard,
                              size: 16,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${bet.rewardCount}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const Spacer(),
                    
                    // Add Reward button for active bets
                    if (bet.status == BetStatus.active) ...[
                      Builder(
                        builder: (context) {
                          print('🎯 [FriendBetCard] Rendering Add Reward button for active bet: ${bet.id}');
                          return const SizedBox.shrink();
                        },
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          print('🎯 [FriendBetCard] Add Reward button tapped for bet: ${bet.id}');
                          _showAddRewardDialog(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text(
                          'Add Reward',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(BetCategory category) {
    switch (category) {
      case BetCategory.routine:
        return Colors.blue;
      case BetCategory.nutrition:
        return Colors.green;
      case BetCategory.wellness:
        return Colors.pink;
      case BetCategory.finances:
        return Colors.orange;
      case BetCategory.creativity:
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(BetCategory category) {
    switch (category) {
      case BetCategory.routine:
        return Icons.repeat;
      case BetCategory.nutrition:
        return Icons.restaurant;
      case BetCategory.wellness:
        return Icons.favorite;
      case BetCategory.finances:
        return Icons.attach_money;
      case BetCategory.creativity:
        return Icons.palette;
      default:
        return Icons.help_outline;
    }
  }

  void _showAddRewardDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _AddRewardDialog(
        betId: bet.id,
        userId: currentUserId,
        rewardService: rewardService,
        userRepository: userRepository,
        onRewardAdded: onRewardAdded,
      ),
    );
  }

  void _showRewardList(BuildContext context) {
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
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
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
            // Reward list
            Expanded(
              child: RewardList(
                betId: bet.id,
                rewardService: rewardService,
                userRepository: userRepository,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A minimal dialog for adding rewards
class _AddRewardDialog extends StatefulWidget {
  final String betId;
  final String userId;
  final RewardService rewardService;
  final UserRepository userRepository;
  final VoidCallback? onRewardAdded;

  const _AddRewardDialog({
    required this.betId,
    required this.userId,
    required this.rewardService,
    required this.userRepository,
    this.onRewardAdded,
  });

  @override
  State<_AddRewardDialog> createState() => _AddRewardDialogState();
}

class _AddRewardDialogState extends State<_AddRewardDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  rc.RewardCategory _selectedCategory = rc.RewardCategory.selfCare;
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _showWishlistSelection() async {
    final wishlistService = Provider.of<WishlistService>(context, listen: false);
    
    try {
      final items = await wishlistService.getUserWishlist(widget.userId, page: 0);
      
      if (!mounted) return;
      
      if (items.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your wishlist is empty. Add some rewards first!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      // Show a simple selection dialog
      final selectedItem = await showDialog<dynamic>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Select from Wishlist'),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return ListTile(
                  title: Text(item.title),
                  subtitle: Text(item.category.name.toUpperCase()),
                  onTap: () => Navigator.of(context).pop(item),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );

      if (selectedItem != null && mounted) {
        // Update the form with the selected wishlist item
        setState(() {
          _titleController.text = selectedItem.title;
          _selectedCategory = selectedItem.category;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading wishlist: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _submitReward() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      await widget.rewardService.addReward(
        betId: widget.betId,
        userId: widget.userId,
        title: _titleController.text,
        description: '', // Empty description for minimal UX
        category: _selectedCategory,
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reward added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        if (widget.onRewardAdded != null) {
          widget.onRewardAdded!();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            Icons.add_circle_outline,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 8),
          const Text('Add Reward'),
        ],
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Wishlist button
            OutlinedButton.icon(
              onPressed: _showWishlistSelection,
              icon: const Icon(Icons.favorite),
              label: const Text('Select from Wishlist'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 16),
            
            // Reward title
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Reward Title',
                hintText: 'e.g., Coffee treat, Movie night',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a reward title';
                }
                if (value.trim().length < 3) {
                  return 'Title must be at least 3 characters';
                }
                if (value.trim().length > 50) {
                  return 'Title must be less than 50 characters';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 16),
            
            // Category dropdown
            DropdownButtonFormField<rc.RewardCategory>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: rc.RewardCategory.values.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Row(
                    children: [
                      Icon(_getCategoryIcon(category), size: 20),
                      const SizedBox(width: 8),
                      Text(category.name),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCategory = value);
                }
              },
            ),
            
            // Error display
            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: theme.colorScheme.error,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submitReward,
          child: _isSubmitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Add Reward'),
        ),
      ],
    );
  }

  IconData _getCategoryIcon(rc.RewardCategory category) {
    switch (category) {
      case rc.RewardCategory.selfCare:
        return Icons.spa;
      case rc.RewardCategory.experience:
        return Icons.explore;
      case rc.RewardCategory.lifestyle:
        return Icons.home;
      case rc.RewardCategory.celebration:
        return Icons.celebration;
      case rc.RewardCategory.adventure:
        return Icons.hiking;
      case rc.RewardCategory.cash:
        return Icons.attach_money;
      default:
        return Icons.card_giftcard;
    }
  }
} 