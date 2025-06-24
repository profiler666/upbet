import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/features/view_progress/presentation/widgets/reward_list.dart';
import 'package:betpot/domain/bet/services/reward_service.dart';
import 'package:betpot/domain/user/repositories/user_repository.dart';
import 'package:betpot/domain/bet/services/window_manager.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';

/// A card widget for displaying an active bet with check-in controls
class ActiveBetCard extends StatefulWidget {
  final Bet bet;
  final Future<void> Function(String) onCheckIn;
  final VoidCallback onAddReward;
  final RewardService rewardService;
  final UserRepository userRepository;
  final WindowState? windowState;

  const ActiveBetCard({
    super.key,
    required this.bet,
    required this.onCheckIn,
    required this.onAddReward,
    required this.rewardService,
    required this.userRepository,
    this.windowState,
  });

  @override
  State<ActiveBetCard> createState() => _ActiveBetCardState();
}

class _ActiveBetCardState extends State<ActiveBetCard> {
  bool _isCheckingIn = false;
  Bet? _optimisticBet;

  Bet get _currentBet => _optimisticBet ?? widget.bet;

  @override
  void initState() {
    super.initState();
    debugPrint('🎯 [ActiveBetCard] Initializing for bet ${widget.bet.id}');
  }

  @override
  void dispose() {
    debugPrint('🧹 [ActiveBetCard] Disposing for bet ${widget.bet.id}');
    super.dispose();
  }

  @override
  void didUpdateWidget(ActiveBetCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    debugPrint('''
🔄 [ActiveBetCard] Widget updated for bet ${widget.bet.id}:
  Old Window State: ${oldWidget.windowState == null ? 'NULL' : (oldWidget.windowState!.isActive ? 'ACTIVE' : 'EXPIRED')}
  New Window State: ${widget.windowState == null ? 'NULL' : (widget.windowState!.isActive ? 'ACTIVE' : 'EXPIRED')}
  Old Bet Status: ${oldWidget.bet.status}
  New Bet Status: ${widget.bet.status}
  Old Last Check-in: ${oldWidget.bet.lastCheckIn?.toIso8601String() ?? 'None'}
  New Last Check-in: ${widget.bet.lastCheckIn?.toIso8601String() ?? 'None'}
  Old Streak: ${oldWidget.bet.streakCount}
  New Streak: ${widget.bet.streakCount}
  Old Jokers: ${oldWidget.bet.jokerCount}
  New Jokers: ${widget.bet.jokerCount}
''');
    if (oldWidget.bet.id != widget.bet.id) {
      debugPrint('🔄 [ActiveBetCard] Bet ID changed from ${oldWidget.bet.id} to ${widget.bet.id}');
    }
    // Reset optimistic update when we get a new bet from the stream
    if (widget.bet != oldWidget.bet) {
      _optimisticBet = null;
    }
  }

  Future<void> _handleCheckIn() async {
    if (_isCheckingIn) return;

    setState(() {
      _isCheckingIn = true;
    });

    try {
      debugPrint('''
🎯 [ActiveBetCard] Starting check-in for bet ${_currentBet.id}:
  Time: ${DateTime.now().toIso8601String()}
  Window start: ${_currentBet.windowStart.toIso8601String()}
  Window end: ${_currentBet.windowEnd.toIso8601String()}
  Last check-in: ${_currentBet.lastCheckIn?.toIso8601String() ?? 'None'}
  Streak count: ${_currentBet.streakCount}
  Joker count: ${_currentBet.jokerCount}
  Status: ${_currentBet.status}
''');

      // Optimistic update
      _optimisticBet = _currentBet.copyWith(
        lastCheckIn: DateTime.now(),
        streakCount: _currentBet.streakCount + 1,
        completionCount: _currentBet.completionCount + 1,
      );

      // Update UI immediately with optimistic data
      setState(() {});

      // Perform check-in
      await widget.onCheckIn(_currentBet.id);

      debugPrint('''
✅ [ActiveBetCard] Check-in successful for bet ${_currentBet.id}:
  Time: ${DateTime.now().toIso8601String()}
  New streak count: ${_optimisticBet?.streakCount ?? 'N/A'}
  New last check-in: ${_optimisticBet?.lastCheckIn?.toIso8601String() ?? 'N/A'}
''');

      // Notify WindowStateManager to update immediately
      WindowStateManager.instance.notifyListeners();
    } catch (error) {
      debugPrint('''
❌ [ActiveBetCard] Check-in failed for bet ${_currentBet.id}:
  Error: $error
  Time: ${DateTime.now().toIso8601String()}
''');

      // Reset optimistic update on error
      _optimisticBet = null;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Check-in failed: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingIn = false;
        });
      }
    }
  }

  /// Gets the window status message for display.
  /// 
  /// ⚠️ CRITICAL WINDOW STATE LOGIC ⚠️
  /// 
  /// Window states are tightly coupled with bet lifecycle:
  /// 1. For active bets, there is ONLY ONE window state: "within window"
  ///    - Daily bets:
  ///      * Window starts at midnight UTC of the current day
  ///      * Window ends at midnight UTC of the next day
  ///    - Weekly bets:
  ///      * Window starts at midnight UTC of the day the bet was created
  ///      * Window ends at midnight UTC of the same day next week
  ///      * Example: A bet created on Wednesday will have windows
  ///        from Wednesday midnight UTC to next Wednesday midnight UTC
  ///      * Example: A bet created on Friday will have windows
  ///        from Friday midnight UTC to next Friday midnight UTC
  /// 2. When a window expires, the bet MUST transition to a new state:
  ///    - If check-in done: Bet completes
  ///    - If no check-in and no jokers: Bet fails
  ///    - If no check-in but has jokers: Uses joker, resets streak
  /// 3. There is NO "closed window" state for active bets
  ///    - A window either is open (active bet) or has expired (bet completed/failed)
  ///    - Window expiration immediately triggers bet state change
  /// 
  /// This logic is fundamental to the app's design and must be maintained consistently.
  /// See BetPot_Source_of_Truth.md for complete window management rules.
  String _getWindowStatusMessage(bool isInWindow, DateTime windowStart, DateTime windowEnd) {
    final timeFormat = DateFormat('HH:mm');
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    
    // Only show time messages for active bets
    if (_currentBet.status != BetStatus.active) {
      return '';
    }

    final windowState = widget.windowState;

    // If we have a window state, use it for more accurate messaging
    if (windowState != null) {
      if (windowState.isActive) {
        return 'Next window opens today at ${timeFormat.format(windowEnd)}';
      } else if (windowState.isExpired) {
        return 'Next window opens today at ${timeFormat.format(windowStart)}';
      } else if (!windowState.isStarted) {
        final nextWindowStart = windowStart;
        final nextWeek = now.add(const Duration(days: 7));
        
        if (nextWindowStart.year == now.year && 
            nextWindowStart.month == now.month && 
            nextWindowStart.day == now.day) {
          return 'Next window opens today at ${timeFormat.format(nextWindowStart)}';
        } else if (nextWindowStart.year == tomorrow.year && 
                  nextWindowStart.month == tomorrow.month && 
                  nextWindowStart.day == tomorrow.day) {
          return 'Next window opens tomorrow at ${timeFormat.format(nextWindowStart)}';
        } else {
          final dateFormat = DateFormat('EEEE, MMM d');
          return 'Next window opens on ${dateFormat.format(nextWindowStart)} at ${timeFormat.format(nextWindowStart)}';
        }
      }
    }

    // Fallback to basic window state if no window state is available
    if (_currentBet.lastCheckIn != null) {
      final nextWindowStart = _currentBet.nextWindowStart;
      
      // If we're in the next window already, show current window info
      if (now.isAfter(nextWindowStart)) {
        return 'Next window opens today at ${timeFormat.format(windowEnd)}';
      }
      
      // Otherwise show next window info
      if (nextWindowStart.year == now.year && 
          nextWindowStart.month == now.month && 
          nextWindowStart.day == now.day) {
        return 'Next window opens today at ${timeFormat.format(nextWindowStart)}';
      } else if (nextWindowStart.year == tomorrow.year && 
                nextWindowStart.month == tomorrow.month && 
                nextWindowStart.day == tomorrow.day) {
        return 'Next window opens tomorrow at ${timeFormat.format(nextWindowStart)}';
      } else {
        final dateFormat = DateFormat('EEEE, MMM d');
        return 'Next window opens on ${dateFormat.format(nextWindowStart)} at ${timeFormat.format(nextWindowStart)}';
      }
    }

    // If we haven't checked in yet, show current window info
    if (isInWindow) {
      return 'Next window opens today at ${timeFormat.format(windowEnd)}';
    } else {
      if (windowStart.year == now.year && 
          windowStart.month == now.month && 
          windowStart.day == now.day) {
        return 'Next window opens today at ${timeFormat.format(windowStart)}';
      } else if (windowStart.year == tomorrow.year && 
                windowStart.month == tomorrow.month && 
                windowStart.day == tomorrow.day) {
        return 'Next window opens tomorrow at ${timeFormat.format(windowStart)}';
      } else {
        final dateFormat = DateFormat('EEEE, MMM d');
        return 'Next window opens on ${dateFormat.format(windowStart)} at ${timeFormat.format(windowStart)}';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: WindowStateManager.instance,
      builder: (context, _) {
        final theme = Theme.of(context);
        final now = DateTime.now();
        
        // Use window state from props
        final windowState = widget.windowState;
        debugPrint('''
🎯 [ActiveBetCard] Building card for bet ${_currentBet.id}:
  Time: ${now.toIso8601String()}
  Status: ${_currentBet.status}
  Window: ${_currentBet.windowStart.toIso8601String()} to ${_currentBet.windowEnd.toIso8601String()}
  Last check-in: ${_currentBet.lastCheckIn?.toIso8601String() ?? 'None'}
  Window state: ${windowState?.isActive == true ? 'ACTIVE' : 'EXPIRED'}
  Time until end: ${windowState?.timeUntilEnd.inMinutes ?? 'N/A'} minutes
  Time remaining: ${windowState?.timeRemaining.inMinutes ?? 'N/A'} minutes
''');
        
        final isInWindow = windowState?.isActive ?? (now.isAfter(_currentBet.windowStart) && now.isBefore(_currentBet.windowEnd));
        final hasCheckedIn = _currentBet.lastCheckIn != null && 
            _currentBet.lastCheckIn!.isAfter(_currentBet.windowStart) && 
            _currentBet.lastCheckIn!.isBefore(_currentBet.windowEnd);
        
        // Calculate if button should be enabled
        final canCheckIn = isInWindow && !hasCheckedIn && !_isCheckingIn && _currentBet.status == BetStatus.active;

        debugPrint('''
🎯 [ActiveBetCard] Button state for bet ${_currentBet.id}:
  Is in window: $isInWindow
  Has checked in: $hasCheckedIn
  Is checking in: $_isCheckingIn
  Can check in: $canCheckIn
  Window state: ${windowState?.isActive == true ? 'ACTIVE' : 'EXPIRED'}
  Time until end: ${windowState?.timeUntilEnd.inMinutes ?? 'N/A'} minutes
  Time remaining: ${windowState?.timeRemaining.inMinutes ?? 'N/A'} minutes
''');

        // Get window status message
        final windowMessage = _getWindowStatusMessage(isInWindow, _currentBet.windowStart, _currentBet.windowEnd);
        debugPrint('''
🎯 [ActiveBetCard] Window message for bet ${_currentBet.id}:
  Message: $windowMessage
  Is in window: $isInWindow
  Window start: ${_currentBet.windowStart.toIso8601String()}
  Window end: ${_currentBet.windowEnd.toIso8601String()}
''');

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
                    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Stats Row: Completion Ratio, Streak, Jokers
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    // Completion Ratio
                    Text(
                      '${_currentBet.completionCount}/$totalWindows',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    // Streak and Joker Counters
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Streak Counter
                        _StatPill(
                          icon: '🔥',
                          label: '${_currentBet.streakCount}',
                          tooltip: 'Current streak',
                        ),
                        const SizedBox(width: 8),
                        // Joker Counter
                        _StatPill(
                          icon: '🃏',
                          label: '${_currentBet.jokerCount}',
                          tooltip: 'Available jokers',
                        ),
                      ],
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
                            color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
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
                    windowMessage,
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
                      onPressed: canCheckIn ? () => _handleCheckIn() : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: hasCheckedIn
                            ? theme.colorScheme.surfaceContainerHighest
                            : canCheckIn
                                ? theme.colorScheme.primary
                                : theme.colorScheme.surfaceContainerHighest,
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
                                          ? 'Check in now'
                                          : 'Already checked in',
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
      },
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
            color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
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