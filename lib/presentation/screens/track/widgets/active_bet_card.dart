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
  String? _error;
  Bet? _optimisticBet;

  Bet get _currentBet => _optimisticBet ?? widget.bet;

  Future<void> _handleCheckIn() async {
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

    setState(() {
      _isCheckingIn = true;
      _error = null;
    });

    try {
      final optimisticBet = _calculateOptimisticUpdate(_currentBet);
      setState(() {
        _optimisticBet = optimisticBet;
      });

      await widget.onCheckIn();
    } catch (e) {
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
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingIn = false;
          _optimisticBet = null;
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final isInWindow = now.isAfter(_currentBet.windowStart) && now.isBefore(_currentBet.windowEnd);
    final hasCheckedIn = _currentBet.lastCheckIn != null && 
        _currentBet.lastCheckIn!.isAfter(_currentBet.windowStart) && 
        _currentBet.lastCheckIn!.isBefore(_currentBet.windowEnd);
    final totalWindows = _currentBet.durationInWeeks * 
        (_currentBet.frequency == BetFrequency.daily ? 7 : 1);
    final progress = _currentBet.completionCount / totalWindows;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // First row: Category and Info icon
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Category pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _currentBet.category.name.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                // Info icon
                IconButton(
                  icon: const Icon(Icons.info_outline),
                  onPressed: () => _showBetDetails(context),
                  tooltip: 'View bet details',
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Second row: Title
            Text(
              _currentBet.challengeText,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            // Progress section
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: theme.colorScheme.surfaceVariant,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _optimisticBet != null 
                          ? theme.colorScheme.primary.withOpacity(0.7)
                          : theme.colorScheme.primary,
                    ),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 12),
                // Progress Stats Row with optimistic updates
                Row(
                  children: [
                    // Progress Ratio
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_currentBet.completionCount}/$totalWindows ${_currentBet.frequency == BetFrequency.daily ? 'days' : 'weeks'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Streak Counter with optimistic update
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.errorContainer.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.local_fire_department,
                            size: 16,
                            color: theme.colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${_currentBet.streakCount}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onErrorContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Joker Counter with optimistic update
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondaryContainer.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.casino_outlined,
                            size: 16,
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${_currentBet.jokerCount}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Check-in Section with optimistic updates
            if (_currentBet.status == BetStatus.active) ...[
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Check-in Button - Using elevated button for primary action
                  ElevatedButton.icon(
                    onPressed: (isInWindow && !hasCheckedIn && !_isCheckingIn) ? _handleCheckIn : null,
                    icon: _isCheckingIn 
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                theme.colorScheme.onPrimary,
                              ),
                            ),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(_isCheckingIn ? 'Checking In...' : 'Check In'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: _error != null 
                          ? theme.colorScheme.errorContainer
                          : _optimisticBet != null 
                              ? theme.colorScheme.primary.withOpacity(0.7)
                              : theme.colorScheme.primary,
                      foregroundColor: _error != null 
                          ? theme.colorScheme.onErrorContainer
                          : theme.colorScheme.onPrimary,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 12),
                  // Check-in Window Info
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 16,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Check-in Window',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Closes in ${_getTimeRemainingMessage(_currentBet.windowEnd)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Next window opens at ${TimeOfDay.fromDateTime(_currentBet.windowStart).format(context)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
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

  void _showBetDetails(BuildContext context) {
    // Implement the logic to show bet details
  }
} 