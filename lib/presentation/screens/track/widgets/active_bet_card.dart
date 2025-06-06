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
      if (mounted) setState(() => _isCheckingIn = false);
    }
  }

  String _getTimeRemainingMessage(DateTime windowEnd) {
    final now = DateTime.now();
    final remaining = windowEnd.difference(now);
    
    if (remaining.inDays > 0) {
      final hours = remaining.inHours.remainder(24);
      if (hours > 0) return '${remaining.inDays}d ${hours}h left';
      return '${remaining.inDays}d left';
    }
    
    if (remaining.inHours > 0) {
      final minutes = remaining.inMinutes.remainder(60);
      if (minutes > 0) return '${remaining.inHours}h ${minutes}m left';
      return '${remaining.inHours}h left';
    }
    
    if (remaining.inMinutes > 0) return '${remaining.inMinutes}m left';
    return 'Less than a minute left';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final isInWindow = now.isAfter(widget.bet.windowStart) && now.isBefore(widget.bet.windowEnd);
    final hasCheckedIn = widget.bet.lastCheckIn != null && 
        widget.bet.lastCheckIn!.isAfter(widget.bet.windowStart) && 
        widget.bet.lastCheckIn!.isBefore(widget.bet.windowEnd);
    final totalWindows = widget.bet.durationInWeeks * 
        (widget.bet.frequency == BetFrequency.daily ? 7 : 1);
    final progress = widget.bet.completionCount / totalWindows;
    final statusLabel = () {
      switch (widget.bet.status) {
        case BetStatus.active: return 'Active';
        case BetStatus.completed: return 'Completed';
        case BetStatus.failed: return 'Failed';
        default: return '';
      }
    }();
    final statusColor = () {
      switch (widget.bet.status) {
        case BetStatus.active: return theme.colorScheme.primary;
        case BetStatus.completed: return Colors.green;
        case BetStatus.failed: return theme.colorScheme.error;
        default: return theme.colorScheme.onSurfaceVariant;
      }
    }();

    return BetPotCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top section: Title, category, status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.bet.challengeText,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(_getCategoryIcon(widget.bet.category), size: 16, color: theme.colorScheme.primary),
                        const SizedBox(width: 4),
                        Text(
                          widget.bet.category.name,
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            statusLabel,
                            style: theme.textTheme.labelSmall?.copyWith(color: statusColor, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Optional: View Details button (could be an icon or text)
              IconButton(
                icon: const Icon(Icons.info_outline),
                tooltip: 'View Details',
                onPressed: () => context.push('/bet/${widget.bet.id}'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Middle section: Progress, streak, jokers, next check-in
          Row(
            children: [
              // Progress bar and info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: theme.colorScheme.surfaceContainerHighest,
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(progress * 100).toInt()}% • ${widget.bet.completionCount}/$totalWindows ${widget.bet.frequency == BetFrequency.daily ? 'days' : 'weeks'}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Streak, Jokers (no next check-in here)
              Tooltip(
                message: 'Current streak',
                child: Row(
                  children: [
                    Icon(Icons.local_fire_department, color: theme.colorScheme.error, size: 18),
                    const SizedBox(width: 2),
                    Text('${widget.bet.streakCount}', style: theme.textTheme.labelMedium),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Tooltip(
                message: 'Jokers left',
                child: Row(
                  children: [
                    Icon(Icons.auto_awesome, color: theme.colorScheme.tertiary, size: 18),
                    const SizedBox(width: 2),
                    Text('${widget.bet.jokerCount}', style: theme.textTheme.labelMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          // Action Row: Check In (with next check-in info), Rewards, Add
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Check In button (fills width)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FilledButton.icon(
                      onPressed: (isInWindow && !hasCheckedIn && !_isCheckingIn) ? _handleCheckIn : null,
                      icon: _isCheckingIn 
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.onPrimary),
                              ),
                            )
                          : const Icon(Icons.check_circle_outline),
                      label: Text(_isCheckingIn ? 'Checking In...' : 'Check In'),
                    ),
                    const SizedBox(height: 4),
                    Builder(
                      builder: (context) {
                        final now = DateTime.now();
                        if (isInWindow && !hasCheckedIn) {
                          return Text(
                            'Next check-in closes in ${_getTimeRemainingMessage(widget.bet.windowEnd)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
                              fontSize: 12,
                            ),
                          );
                        } else if (!isInWindow) {
                          final openTime = TimeOfDay.fromDateTime(widget.bet.windowStart);
                          return Text(
                            'Next check-in opens at ${openTime.format(context)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
                              fontSize: 12,
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Rewards button (gift icon + label + badge)
              InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => context.push('/bet/${widget.bet.id}/rewards'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.card_giftcard, color: theme.colorScheme.primary),
                      const SizedBox(width: 4),
                      Text('Rewards', style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${widget.bet.rewardCount}',
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // Add reward (+ icon)
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                color: theme.colorScheme.primary,
                tooltip: 'Add Reward',
                onPressed: widget.onAddReward,
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(BetCategory category) {
    switch (category) {
      case BetCategory.routine: return Icons.repeat;
      case BetCategory.nutrition: return Icons.restaurant;
      case BetCategory.wellness: return Icons.favorite;
      case BetCategory.finances: return Icons.attach_money;
      case BetCategory.creativity: return Icons.palette;
      default: return Icons.help_outline;
    }
  }
} 