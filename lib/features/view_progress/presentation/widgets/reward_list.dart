import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/reward.dart';
import 'package:betpot/domain/bet/models/reward_category.dart' as rc;
import 'package:betpot/domain/bet/services/reward_service.dart';
import 'package:betpot/domain/user/repositories/user_repository.dart';
import 'package:betpot/domain/user/models/user.dart';
import 'package:betpot/presentation/shared/common.dart';
import 'package:betpot/presentation/shared/cards.dart';

/// A widget that displays a list of rewards for a bet
/// Part of the view_progress atomic feature for viewing bet rewards
class RewardList extends StatelessWidget {
  final String betId;
  final RewardService _rewardService;
  final UserRepository _userRepository;
  final VoidCallback? onAddReward;

  const RewardList({
    super.key,
    required this.betId,
    required RewardService rewardService,
    required UserRepository userRepository,
    this.onAddReward,
  })  : _rewardService = rewardService,
        _userRepository = userRepository;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return StreamBuilder<List<Reward>>(
      stream: _rewardService.getRewards(betId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Failed to load rewards',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  snapshot.error.toString(),
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        if (!snapshot.hasData) {
          return const LoadingIndicator(
            message: 'Loading rewards...',
          );
        }

        final rewards = snapshot.data!;
        
        return Column(
          children: [
            // Add Reward button at the top
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FilledButton.icon(
                onPressed: onAddReward,
                icon: const Icon(Icons.add),
                label: const Text('Add Reward'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ),
            
            // Reward list or empty state
            if (rewards.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.card_giftcard_outlined,
                        size: 48,
                        color: theme.colorScheme.primary.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No Rewards Yet',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Be the first to add a reward to this bet!',
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: onAddReward,
                        icon: const Icon(Icons.add),
                        label: const Text('Add First Reward'),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: rewards.length,
                  itemBuilder: (context, index) {
                    final reward = rewards[index];
                    return FutureBuilder<User?>(
                      future: _userRepository.getUser(reward.userId),
                      builder: (context, userSnapshot) {
                        final user = userSnapshot.data;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: BetPotCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                BetPotCardHeader(
                                  title: reward.title,
                                  subtitle: reward.category.name,
                                  leading: Icon(
                                    _getCategoryIcon(reward.category),
                                    color: theme.colorScheme.secondary,
                                  ),
                                  trailing: Text(
                                    _formatDate(reward.createdAt),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ),
                                if (user != null) ...[
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 12,
                                        backgroundImage: user.photoUrl != null
                                            ? NetworkImage(user.photoUrl!)
                                            : null,
                                        child: user.photoUrl == null
                                            ? Text(
                                                user.displayName?[0].toUpperCase() ?? '?',
                                                style: theme.textTheme.bodySmall,
                                              )
                                            : null,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Added by ${user.displayName ?? 'Anonymous'}',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  IconData _getCategoryIcon(rc.RewardCategory category) {
    switch (category) {
      case rc.RewardCategory.selfCare:
        return Icons.spa;
      case rc.RewardCategory.adventure:
        return Icons.hiking;
      case rc.RewardCategory.experience:
        return Icons.explore;
      case rc.RewardCategory.lifestyle:
        return Icons.home;
      case rc.RewardCategory.celebration:
        return Icons.celebration;
      case rc.RewardCategory.cash:
        return Icons.attach_money;
      default:
        return Icons.card_giftcard;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '${weeks}w ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '${months}mo ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '${years}y ago';
    }
  }
} 