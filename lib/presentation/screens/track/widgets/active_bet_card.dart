import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/presentation/shared/cards.dart';
import 'package:betpot/core/utils/date_utils.dart' as date_utils;
import 'package:betpot/features/view_progress/presentation/widgets/reward_list.dart';
import 'package:betpot/domain/bet/services/reward_service.dart';
import 'package:betpot/domain/user/repositories/user_repository.dart';
import 'package:intl/intl.dart';
import 'package:betpot/core/utils/error_handling.dart';
import 'package:go_router/go_router.dart';

/// A card widget for displaying an active bet with check-in controls
class ActiveBetCard extends StatefulWidget {
  final Bet bet;
  final Future<void> Function() onCheckIn;
  final VoidCallback onAddReward;
  final RewardService rewardService;
  final UserRepository userRepository;

  const ActiveBetCard({
    super.key,
    required this.bet,
    required this.onCheckIn,
    required this.onAddReward,
    required this.rewardService,
    required this.userRepository,
  });

  @override
  State<ActiveBetCard> createState() => _ActiveBetCardState();
}

class _ActiveBetCardState extends State<ActiveBetCard> {
  bool _isCheckingIn = false;

  Future<void> _handleCheckIn() async {
    if (_isCheckingIn) return;
    
    setState(() => _isCheckingIn = true);
    try {
      await widget.onCheckIn();
    } finally {
      if (mounted) {
        setState(() => _isCheckingIn = false);
      }
    }
  }

  void _showRewardList(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header with reward pot summary
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.card_giftcard,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Reward Pot',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${widget.bet.rewardCount} rewards',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  if (widget.bet.status == BetStatus.active) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Add rewards to motivate the participant!',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 8),
                    Text(
                      widget.bet.status == BetStatus.completed
                          ? 'This bet has been completed!'
                          : 'This bet has ended.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Divider(),
            // Reward list with add button
            Expanded(
              child: Stack(
                children: [
                  RewardList(
                    betId: widget.bet.id,
                    rewardService: widget.rewardService,
                    userRepository: widget.userRepository,
                    onAddReward: null, // We'll handle this separately
                  ),
                  if (widget.bet.status == BetStatus.active)
                    Positioned(
                      right: 16,
                      bottom: 16,
                      child: FloatingActionButton.extended(
                        onPressed: () async {
                          try {
                            // Only validate that bet is active
                            await widget.rewardService.validateCanAddReward(widget.bet.id);
                            
                            // Close modal and navigate to add reward
                            if (context.mounted) {
                              // Use GoRouter for consistent navigation
                              Navigator.pop(context);
                              context.push('/bet/${widget.bet.id}/rewards/add');
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    e is AppError 
                                        ? e.message 
                                        : 'Unable to add reward. Please try again.',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Add Reward'),
                        tooltip: 'Add a reward to motivate the participant',
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Get a user-friendly message showing time remaining until window end
  String _getTimeRemainingMessage(DateTime windowEnd) {
    final now = DateTime.now();
    final remaining = windowEnd.difference(now);
    
    if (remaining.inDays > 0) {
      final hours = remaining.inHours.remainder(24);
      if (hours > 0) {
        return '${remaining.inDays}d ${hours}h remaining';
      }
      return '${remaining.inDays}d remaining';
    }
    
    if (remaining.inHours > 0) {
      final minutes = remaining.inMinutes.remainder(60);
      if (minutes > 0) {
        return '${remaining.inHours}h ${minutes}m remaining';
      }
      return '${remaining.inHours}h remaining';
    }
    
    if (remaining.inMinutes > 0) {
      return '${remaining.inMinutes}m remaining';
    }
    
    return 'Less than a minute remaining';
  }

  /// Get the appropriate icon and color for the time window status
  (IconData, Color) _getTimeWindowStatusIcon(bool isInWindow, bool hasCheckedIn, ThemeData theme) {
    if (hasCheckedIn) {
      return (Icons.check_circle, theme.colorScheme.primary);
    }
    
    if (isInWindow) {
      final now = DateTime.now();
      final windowEnd = widget.bet.windowEnd;
      final remaining = windowEnd.difference(now);
      
      // If less than 1 hour remaining, show warning color
      if (remaining.inHours < 1) {
        return (Icons.access_time_filled, theme.colorScheme.error);
      }
      return (Icons.access_time, theme.colorScheme.primary);
    }
    
    return (Icons.timer_outlined, theme.colorScheme.onSurfaceVariant);
  }

  /// Get the appropriate background color for the time window status
  Color _getTimeWindowBackgroundColor(bool isInWindow, bool hasCheckedIn, ThemeData theme) {
    if (hasCheckedIn) {
      return theme.colorScheme.primaryContainer.withOpacity(0.3);
    }
    
    if (isInWindow) {
      final now = DateTime.now();
      final windowEnd = widget.bet.windowEnd;
      final remaining = windowEnd.difference(now);
      
      // If less than 1 hour remaining, show warning background
      if (remaining.inHours < 1) {
        return theme.colorScheme.errorContainer.withOpacity(0.3);
      }
      return theme.colorScheme.primaryContainer.withOpacity(0.3);
    }
    
    return theme.colorScheme.surfaceContainerHighest;
  }

  /// Format a date in a concise way (e.g., "Mar 15" or "Mar 15, 2024")
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final isThisYear = date.year == now.year;
    
    if (isThisYear) {
      return DateFormat('MMM d').format(date);
    } else {
      return DateFormat('MMM d, y').format(date);
    }
  }

  /// Get the status chip for completed or failed bets
  Widget? _getStatusChip(BuildContext context, Bet bet) {
    if (bet.status != BetStatus.completed && bet.status != BetStatus.failed) {
      return null;
    }

    final theme = Theme.of(context);
    final (color, icon, label) = switch (bet.status) {
      BetStatus.completed => (
        theme.colorScheme.primary,
        Icons.emoji_events,
        'Completed ${_formatDate(bet.completedAt!)}',
      ),
      BetStatus.failed => (
        theme.colorScheme.error,
        Icons.sentiment_dissatisfied,
        'Failed ${_formatDate(bet.failedAt!)}',
      ),
      _ => (null, null, null),
    };

    if (color == null || icon == null || label == null) return null;

    return Container(
      margin: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final isInWindow = now.isAfter(widget.bet.windowStart) && now.isBefore(widget.bet.windowEnd);
    final hasCheckedIn = widget.bet.lastCheckIn != null && 
        widget.bet.lastCheckIn!.isAfter(widget.bet.windowStart) && 
        widget.bet.lastCheckIn!.isBefore(widget.bet.windowEnd);
    
    // Calculate progress
    final totalWindows = widget.bet.durationInWeeks * 
        (widget.bet.frequency == BetFrequency.daily ? 7 : 1);

    return BetPotCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with challenge and category
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category icon
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getCategoryIcon(widget.bet.category),
                  color: theme.colorScheme.onSecondaryContainer,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              // Challenge text and category
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.bet.challengeText,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.bet.category.name} • ${widget.bet.frequency.name}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (_getStatusChip(context, widget.bet) != null) ...[
                      _getStatusChip(context, widget.bet)!,
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Progress section
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: widget.bet.completionCount / totalWindows,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 8),
              // Progress text
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${((widget.bet.completionCount / totalWindows) * 100).toInt()}% Complete',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '${widget.bet.completionCount}/$totalWindows ${widget.bet.frequency == BetFrequency.daily ? 'days' : 'weeks'}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Stats row
          Row(
            children: [
              _StatItem(
                icon: Icons.local_fire_department,
                value: widget.bet.streakCount.toString(),
                label: 'Streak',
                color: theme.colorScheme.error,
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: () => _showRewardList(context),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StatItem(
                      icon: Icons.card_giftcard,
                      value: widget.bet.rewardCount.toString(),
                      label: 'Rewards',
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.add_circle_outline,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              _StatItem(
                icon: Icons.auto_awesome,
                value: widget.bet.jokerCount.toString(),
                label: 'Jokers',
                color: theme.colorScheme.tertiary,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Time window info
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getTimeWindowBackgroundColor(isInWindow, hasCheckedIn, theme),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasCheckedIn 
                    ? theme.colorScheme.primary.withOpacity(0.5)
                    : (isInWindow 
                        ? theme.colorScheme.primary.withOpacity(0.3)
                        : theme.colorScheme.outline.withOpacity(0.3)),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _getTimeWindowStatusIcon(isInWindow, hasCheckedIn, theme).$1,
                      size: 20,
                      color: _getTimeWindowStatusIcon(isInWindow, hasCheckedIn, theme).$2,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hasCheckedIn
                            ? 'Checked in!'
                            : (isInWindow
                                ? 'Check-in window is open'
                                : 'Waiting for next check-in window'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: _getTimeWindowStatusIcon(isInWindow, hasCheckedIn, theme).$2,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!hasCheckedIn) ...[
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(left: 28),
                    child: Text(
                      isInWindow
                          ? _getTimeRemainingMessage(widget.bet.windowEnd)
                          : 'Opens at ${date_utils.DateUtils.formatForDisplay(widget.bet.windowStart)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
                if (hasCheckedIn) ...[
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(left: 28),
                    child: Text(
                      'Next window opens at ${date_utils.DateUtils.formatForDisplay(widget.bet.windowEnd)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Only show action buttons for active bets
          if (widget.bet.status == BetStatus.active) ...[
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: (isInWindow && !hasCheckedIn && !_isCheckingIn) ? _handleCheckIn : null,
                    icon: _isCheckingIn 
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(_isCheckingIn ? 'Checking In...' : 'Check In'),
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: widget.onAddReward,
                  icon: const Icon(Icons.card_giftcard),
                  tooltip: 'Add Reward',
                  style: IconButton.styleFrom(
                    backgroundColor: theme.colorScheme.secondaryContainer,
                    foregroundColor: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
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
}

/// A widget for displaying a single stat with icon, value, and label
class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(
          icon,
          size: 20,
          color: color,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
} 