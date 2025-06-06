import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/reward.dart';
import 'package:betpot/domain/bet/models/reward_category.dart' as rc;
import 'package:betpot/domain/bet/services/reward_service.dart';
import 'package:betpot/domain/user/repositories/user_repository.dart';
import 'package:betpot/domain/user/models/user.dart';
import 'package:betpot/presentation/shared/common.dart';
import 'package:betpot/presentation/shared/cards.dart';
import 'package:intl/intl.dart';

/// A widget that displays a list of rewards for a bet
/// Part of the view_progress atomic feature for viewing bet rewards
class RewardList extends StatelessWidget {
  final String betId;
  final RewardService _rewardService;
  final UserRepository _userRepository;
  final VoidCallback? onAddReward;
  final bool isCompact;

  const RewardList({
    super.key,
    required this.betId,
    required RewardService rewardService,
    required UserRepository userRepository,
    this.onAddReward,
    this.isCompact = false,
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
        
        if (rewards.isEmpty) {
          return _EmptyRewardList(
            onAddReward: onAddReward,
            isCompact: isCompact,
          );
        }

        return ListView.separated(
          padding: EdgeInsets.fromLTRB(
            16,
            isCompact ? 8 : 16,
            16,
            isCompact ? 8 : 16,
          ),
          itemCount: rewards.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final reward = rewards[index];
            return _RewardListItem(
              reward: reward,
              onAddReward: onAddReward,
              isCompact: isCompact,
            );
          },
        );
      },
    );
  }
}

class _EmptyRewardList extends StatelessWidget {
  final VoidCallback? onAddReward;
  final bool isCompact;

  const _EmptyRewardList({
    required this.onAddReward,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (isCompact) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.card_giftcard_outlined,
              size: 32,
              color: theme.colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 12),
            Text(
              'No rewards yet',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (onAddReward != null) ...[
              const SizedBox(height: 12),
              FilledButton(
                onPressed: onAddReward,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 18),
                    const SizedBox(width: 8),
                    const Text('Add Reward'),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Center(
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
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (onAddReward != null) ...[
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onAddReward,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add),
                  const SizedBox(width: 8),
                  const Text('Add First Reward'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RewardListItem extends StatelessWidget {
  final Reward reward;
  final VoidCallback? onAddReward;
  final bool isCompact;

  const _RewardListItem({
    required this.reward,
    required this.onAddReward,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userRepository = (context.findAncestorWidgetOfExactType<RewardList>() as RewardList)._userRepository;

    if (isCompact) {
      return InkWell(
        onTap: onAddReward,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                _getCategoryIcon(reward.category),
                size: 20,
                color: _getCategoryColor(reward.category, theme),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reward.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      reward.category.name,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (onAddReward != null)
                Icon(
                  Icons.add_circle_outline,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
            ],
          ),
        ),
      );
    }

    return BetPotCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getCategoryColor(reward.category, theme).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getCategoryIcon(reward.category),
                  size: 20,
                  color: _getCategoryColor(reward.category, theme),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reward.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      reward.category.name,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    FutureBuilder(
                      future: userRepository.getUser(reward.userId),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const SizedBox(height: 16, width: 16, child: SizedBox.shrink());
                        }
                        if (snapshot.hasData && snapshot.data != null) {
                          final user = snapshot.data!;
                          return Padding(
                            padding: const EdgeInsets.only(top: 2.0),
                            child: Text(
                              'Added by ${user.displayName}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
                                fontStyle: FontStyle.italic,
                                fontSize: 12,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                ),
              ),
              Text(
                _formatDate(reward.createdAt),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (onAddReward != null) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FilledButton(
                  onPressed: onAddReward,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, size: 18),
                      const SizedBox(width: 8),
                      const Text('Add Reward'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

IconData _getCategoryIcon(rc.RewardCategory category) {
  switch (category) {
    case rc.RewardCategory.selfCare:
      return Icons.spa;
    case rc.RewardCategory.adventure:
      return Icons.hiking;
    case rc.RewardCategory.experience:
      return Icons.local_activity;
    case rc.RewardCategory.lifestyle:
      return Icons.home;
    case rc.RewardCategory.celebration:
      return Icons.celebration;
    case rc.RewardCategory.cash:
      return Icons.attach_money;
  }
}

Color _getCategoryColor(rc.RewardCategory category, ThemeData theme) {
  switch (category) {
    case rc.RewardCategory.selfCare:
      return theme.colorScheme.primary;
    case rc.RewardCategory.adventure:
      return theme.colorScheme.tertiary;
    case rc.RewardCategory.experience:
      return theme.colorScheme.secondary;
    case rc.RewardCategory.lifestyle:
      return theme.colorScheme.error;
    case rc.RewardCategory.celebration:
      return theme.colorScheme.primary;
    case rc.RewardCategory.cash:
      return theme.colorScheme.outline;
  }
}

String _formatDate(DateTime date) {
  final now = DateTime.now();
  final difference = now.difference(date);

  if (difference.inDays == 0) {
    if (difference.inHours == 0) {
      if (difference.inMinutes == 0) {
        return 'Just now';
      }
      return '${difference.inMinutes}m ago';
    }
    return '${difference.inHours}h ago';
  }

  if (difference.inDays < 7) {
    return '${difference.inDays}d ago';
  }

  if (date.year == now.year) {
    return DateFormat('MMM d').format(date);
  }

  return DateFormat('MMM d, y').format(date);
} 