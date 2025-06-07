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
import 'dart:math';

/// A card widget for displaying an active bet with check-in controls
class ActiveBetCard extends StatefulWidget {
  final Bet bet;
  final Future<void> Function(String) onCheckIn;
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
  String? _error;
  Bet? _optimisticBet;

  Bet get _currentBet => _optimisticBet ?? widget.bet;

  Future<void> _handleCheckIn(BuildContext context) async {
    if (_isCheckingIn) return;

    final now = DateTime.now();
    final hasCheckedIn = _currentBet.lastCheckIn != null && 
        _currentBet.lastCheckIn!.isAfter(_currentBet.windowStart) && 
        _currentBet.lastCheckIn!.isBefore(_currentBet.windowEnd);
    
    if (hasCheckedIn) {
      setState(() {
        _error = 'You have already checked in for this window';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You have already checked in for this window'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // Immediately update UI state
    setState(() {
      _isCheckingIn = true;
      _error = null;
      _optimisticBet = _calculateOptimisticUpdate(_currentBet);
    });

    try {
      await widget.onCheckIn(_currentBet.id);
    } catch (e) {
      if (mounted) {
        setState(() {
          _optimisticBet = null;
          _error = e.toString();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingIn = false;
          // Don't reset _optimisticBet here as it will be updated by the stream
        });
      }
    }
  }

  Bet _calculateOptimisticUpdate(Bet bet) {
    final now = DateTime.now().toUtc();
    final isWithinWindow = now.isAfter(bet.windowStart) && now.isBefore(bet.windowEnd);

    if (!isWithinWindow) return bet;

    final newStreakCount = bet.streakCount + 1;
    final newCompletionCount = bet.completionCount + 1;
    
    final jokersToAward = newStreakCount % 7 == 0 ? 1 : 0;
    final newJokerCount = min(3, bet.jokerCount + jokersToAward);

    final windowDuration = bet.frequency == BetFrequency.daily 
        ? const Duration(hours: 24)
        : const Duration(days: 7);
    final nextWindowEnd = bet.nextWindowStart.add(windowDuration);
    final nextNextWindowStart = nextWindowEnd.add(windowDuration);

    return bet.copyWith(
      lastCheckIn: now,
      streakCount: newStreakCount,
      completionCount: newCompletionCount,
      jokerCount: newJokerCount,
      windowStart: bet.nextWindowStart,
      windowEnd: nextWindowEnd,
      nextWindowStart: nextNextWindowStart,
    );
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

  String _getWindowStatusMessage(bool isInWindow, DateTime windowStart, DateTime windowEnd) {
    final now = DateTime.now();
    if (isInWindow) {
      return _getTimeRemainingMessage(windowEnd);
    } else {
      // For closed window, show when it reopens
      final timeUntilStart = windowStart.difference(now);
      if (timeUntilStart.inDays > 0) {
        final hours = timeUntilStart.inHours.remainder(24);
        if (hours > 0) return 'Next check-in opens in ${timeUntilStart.inDays}d ${hours}h';
        return 'Next check-in opens in ${timeUntilStart.inDays}d';
      }
      if (timeUntilStart.inHours > 0) {
        final minutes = timeUntilStart.inMinutes.remainder(60);
        if (minutes > 0) return 'Next check-in opens in ${timeUntilStart.inHours}h ${minutes}m';
        return 'Next check-in opens in ${timeUntilStart.inHours}h';
      }
      if (timeUntilStart.inMinutes > 0) return 'Next check-in opens in ${timeUntilStart.inMinutes}m';
      if (timeUntilStart.inSeconds > 30) return 'Next check-in opens in less than a minute';
      return 'Next check-in opens momentarily';
    }
  }

  String _formatNextWindowTime(DateTime nextWindowStart) {
    final now = DateTime.now().toUtc();
    final difference = nextWindowStart.difference(now);
    
    if (difference.inDays > 0) {
      return 'in ${difference.inDays} day${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return 'in ${difference.inHours} hour${difference.inHours > 1 ? 's' : ''}';
    } else if (difference.inMinutes > 0) {
      return 'in ${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}';
    } else {
      return 'in less than a minute';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    
    // Calculate window and check-in states
    final isInWindow = now.isAfter(_currentBet.windowStart) && now.isBefore(_currentBet.windowEnd);
    final hasCheckedIn = _currentBet.lastCheckIn != null && 
        _currentBet.lastCheckIn!.isAfter(_currentBet.windowStart) && 
        _currentBet.lastCheckIn!.isBefore(_currentBet.windowEnd);
    
    // Calculate if button should be enabled
    final canCheckIn = isInWindow && !hasCheckedIn && !_isCheckingIn && _currentBet.status == BetStatus.active;

    // Debug prints
    print('ActiveBetCard State Update:');
    print('  Bet ID: ${_currentBet.id}');
    print('  Current Time: $now');
    print('  Window Start: ${_currentBet.windowStart}');
    print('  Window End: ${_currentBet.windowEnd}');
    print('  Last Check-in: ${_currentBet.lastCheckIn}');
    print('  Is In Window: $isInWindow');
    print('  Has Checked In: $hasCheckedIn');
    print('  Is Checking In: $_isCheckingIn');
    print('  Can Check In: $canCheckIn');
    print('  Status: ${_currentBet.status}');
    print('  Optimistic Update: ${_optimisticBet != null}');

    final totalWindows = _currentBet.durationInWeeks * 
        (_currentBet.frequency == BetFrequency.daily ? 7 : 1);
    final progress = _currentBet.completionCount / totalWindows;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Category and Info Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Category Pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getCategoryIcon(_currentBet.category),
                        size: 16,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _currentBet.category.name.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                // Info Button
                IconButton(
                  icon: const Icon(Icons.info_outline),
                  onPressed: () => context.push('/bet/${_currentBet.id}'),
                  tooltip: 'View bet details',
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Challenge Title
            Text(
              _currentBet.challengeText,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            // Frequency Info
            Row(
              children: [
                Icon(
                  _currentBet.frequency == BetFrequency.daily 
                      ? Icons.calendar_today_rounded
                      : Icons.calendar_view_week_rounded,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  _currentBet.frequency == BetFrequency.daily ? 'Daily' : 'Weekly',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Stats Row: Completion Ratio, Streak, Jokers
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Completion Ratio
                Text(
                  '${_currentBet.completionCount}/$totalWindows days',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                // Streak Counter
                _StatPill(
                  icon: '🔥',
                  label: '${_currentBet.streakCount}',
                  tooltip: 'Current streak',
                ),
                // Joker Counter
                _StatPill(
                  icon: '🃏',
                  label: '${_currentBet.jokerCount}',
                  tooltip: 'Available jokers',
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Reward actions row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // View rewards button with badge
                Tooltip(
                  message: 'View rewards',
                  child: InkWell(
                    onTap: () => context.push('/bet/${_currentBet.id}/rewards'),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.card_giftcard_rounded,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${_currentBet.rewardCount}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Add reward button
                Tooltip(
                  message: 'Add reward',
                  child: InkWell(
                    onTap: () => context.push('/bet/${_currentBet.id}/rewards/add'),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Next check-in text
            if (_currentBet.status == BetStatus.active)
              Text(
                isInWindow
                    ? hasCheckedIn
                        ? 'Next check-in opens ${_formatNextWindowTime(_currentBet.nextWindowStart)}'
                        : 'Check-in window is open'
                    : 'Check-in window is closed',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: 16),

            // Check-in button
            if (_currentBet.status == BetStatus.active)
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: canCheckIn ? () => _handleCheckIn(context) : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: hasCheckedIn
                        ? theme.colorScheme.surfaceVariant
                        : canCheckIn
                            ? theme.colorScheme.primary
                            : theme.colorScheme.surfaceVariant,
                    foregroundColor: hasCheckedIn
                        ? theme.colorScheme.onSurfaceVariant
                        : canCheckIn
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.onSurfaceVariant,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_isCheckingIn)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        else if (hasCheckedIn)
                          Icon(
                            Icons.check_circle,
                            color: theme.colorScheme.onSurfaceVariant,
                          )
                        else if (canCheckIn)
                          Icon(
                            Icons.check_circle_outline,
                            color: theme.colorScheme.onPrimary,
                          )
                        else
                          Icon(
                            Icons.access_time,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        const SizedBox(width: 8),
                        Text(
                          _isCheckingIn 
                              ? 'Checking in...' 
                              : hasCheckedIn 
                                  ? 'Checked in' 
                                  : canCheckIn
                                      ? 'Check in'
                                      : 'Unavailable',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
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

  void _showBetDetails(BuildContext context) {
    // Implement the logic to show bet details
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
        builder: (context, scrollController) => RewardList(
          betId: _currentBet.id,
          rewardService: widget.rewardService,
          userRepository: widget.userRepository,
        ),
      ),
    );
  }
}

// Purpose: Consistent styling for action buttons
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String tooltip;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Purpose: Consistent styling for stat pills
class _StatPill extends StatelessWidget {
  final String icon;
  final String label;
  final String tooltip;

  const _StatPill({
    required this.icon,
    required this.label,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
} 