import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/models/bet_frequency.dart' as bet_frequency;
import 'package:betpot/domain/bet/models/check_in.dart';
import 'package:betpot/domain/bet/repositories/bet_repository.dart';
import 'package:betpot/features/view_progress/data/view_progress_state.dart';
import 'package:betpot/features/view_progress/presentation/widgets/progress_bar.dart';
import 'package:betpot/features/view_progress/presentation/widgets/streak_counter.dart';
import 'package:betpot/core/utils/date_utils.dart' as app_date_utils;
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';

/// Screen for viewing bet progress.
/// 
/// This is a pure view feature that displays:
/// - Bet details and progress
/// - Check-in history
/// - Time window information
/// 
/// The screen does NOT handle:
/// - Check-ins (handled by CheckInScreen)
/// - Rewards (handled by AddRewardScreen)
/// 
/// These features are composed together in the presentation layer
/// (e.g., TrackScreen) to create a complete user experience.
class ViewProgressScreen extends StatefulWidget {
  final String betId;
  final BetRepository repository;
  final bool isOwnBet;

  const ViewProgressScreen({
    super.key,
    required this.betId,
    required this.repository,
    this.isOwnBet = false,
  });

  @override
  State<ViewProgressScreen> createState() => _ViewProgressScreenState();
}

class _ViewProgressScreenState extends State<ViewProgressScreen> {
  late ViewProgressState _state;
  StreamSubscription<Bet?>? _betSubscription;
  StreamSubscription<List<CheckIn>>? _checkInsSubscription;

  @override
  void initState() {
    super.initState();
    _state = ViewProgressState(
      windowStart: DateTime.now().toUtc(),
      windowEnd: DateTime.now().toUtc().add(const Duration(hours: 24)),
      nextWindowStart: DateTime.now().toUtc().add(const Duration(days: 1)),
    );
    _loadBet();
  }

  @override
  void dispose() {
    _betSubscription?.cancel();
    _checkInsSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadBet() async {
    try {
      // Get initial bet data
      final bet = await widget.repository.getBet(widget.betId);
      if (bet == null) {
        throw Exception('Bet not found');
      }

      // Calculate time windows using DateUtils
      final windowDuration = bet.frequency == bet_frequency.BetFrequency.daily
          ? const Duration(hours: 24)
          : const Duration(days: 7);
      final windowEnd = app_date_utils.DateUtils.calculateWindowEnd(
        bet.activatedAt,
        windowDuration,
      );
      final nextWindowStart = app_date_utils.DateUtils.calculateNextWindowStart(
        windowEnd,
        windowDuration,
      );

      if (mounted) {
        setState(() {
          _state = _state.copyWith(
            bet: bet,
            windowStart: bet.activatedAt,
            windowEnd: windowEnd,
            nextWindowStart: nextWindowStart,
          );
        });
      }

      // Subscribe to bet updates
      _betSubscription?.cancel();
      _betSubscription = widget.repository.getBet(widget.betId).asStream().listen((bet) {
        if (bet != null && mounted) {
          setState(() {
            _state = _state.copyWith(bet: bet);
          });
        }
      });

      // Subscribe to check-in updates
      _checkInsSubscription?.cancel();
      _checkInsSubscription = widget.repository.watchBetCheckIns(widget.betId).listen((checkIns) {
        if (mounted) {
          setState(() {
            _state = _state.copyWith(checkIns: checkIns);
          });
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _state = _state.copyWith(error: e.toString());
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_state.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Your Challenge')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Oops! Something went wrong',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                _state.error!,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadBet,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (_state.bet == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final bet = _state.bet!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isOwnBet ? 'Your Challenge' : 'Bet Progress'),
        actions: [
          IconButton(
            icon: const Icon(Icons.card_giftcard),
            onPressed: () => context.push('/bet/${bet.id}/rewards'),
            tooltip: 'View Rewards',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadBet,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Challenge Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _getCategoryIcon(bet.category),
                            color: theme.colorScheme.primary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bet.category.name,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              Text(
                                bet.frequency == BetFrequency.daily ? 'Daily Challenge' : 'Weekly Challenge',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      bet.challengeText,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${bet.durationInWeeks} ${bet.durationInWeeks == 1 ? 'week' : 'weeks'} • ${bet.visibility.name}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Progress Section
            _buildProgressSection(context),
            const SizedBox(height: 24),

            // Streak & Jokers Section
            Row(
              children: [
                Expanded(
                  child: _buildStreakCard(context),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildJokerCard(context),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Time Window Section
            _buildTimeWindowSection(context),
            const SizedBox(height: 24),

            // Last Check-in Section
            if (_state.lastCheckIn != null) ...[
              _buildLastCheckInSection(context),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProgressSection(BuildContext context) {
    final theme = Theme.of(context);
    final bet = _state.bet!;

    // Calculate total windows based on frequency and duration
    final totalWindows = bet.frequency == bet_frequency.BetFrequency.daily
        ? bet.durationInWeeks * 7  // Daily bets: 7 windows per week
        : bet.durationInWeeks;     // Weekly bets: 1 window per week

    // Calculate progress based on actual completion count
    final progress = totalWindows > 0 
        ? (bet.completionCount / totalWindows * 100).clamp(0, 100)
        : 0.0;

    // Calculate remaining windows
    final remainingWindows = totalWindows - bet.completionCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Your Progress',
              style: theme.textTheme.titleLarge,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '${progress.toStringAsFixed(0)}%',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: LinearProgressIndicator(
            value: progress / 100,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(
              theme.colorScheme.primary,
            ),
            minHeight: 12,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '${progress.toStringAsFixed(1)}% complete',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (remainingWindows > 0) ...[
          const SizedBox(height: 4),
          Text(
            remainingWindows == 1
                ? 'Just 1 more check-in to go!'
                : '$remainingWindows check-ins remaining',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStreakCard(BuildContext context) {
    final theme = Theme.of(context);
    final bet = _state.bet!;
    final streakCount = _state.streakCount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.local_fire_department,
                color: theme.colorScheme.error,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              streakCount.toString(),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              bet.frequency == BetFrequency.daily ? 'Day Streak' : 'Week Streak',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (streakCount > 0) ...[
              const SizedBox(height: 8),
              Text(
                streakCount >= 7 ? '🔥 On Fire!' : 'Keep it up!',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildJokerCard(BuildContext context) {
    final theme = Theme.of(context);
    final remainingJokers = _state.remainingJokers;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.star,
                color: theme.colorScheme.tertiary,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              remainingJokers.toString(),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.tertiary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Jokers Left',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (remainingJokers > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Safety net ready!',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.tertiary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTimeWindowSection(BuildContext context) {
    final theme = Theme.of(context);
    final isWithinWindow = _state.isWithinWindow;
    final timeRemaining = _state.timeRemaining;
    final timeUntilWindow = _state.timeUntilWindow;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isWithinWindow
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isWithinWindow ? Icons.access_time : Icons.timer_outlined,
                    color: isWithinWindow
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isWithinWindow ? 'Check-in Window Open' : 'Next Check-in',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: isWithinWindow
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        isWithinWindow
                            ? _formatDuration(timeRemaining)
                            : _formatDuration(timeUntilWindow),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLastCheckInSection(BuildContext context) {
    final theme = Theme.of(context);
    final lastCheckIn = _state.lastCheckIn!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Last Check-in',
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: lastCheckIn.usedJoker
                    ? theme.colorScheme.tertiaryContainer
                    : theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                lastCheckIn.usedJoker ? Icons.star : Icons.check_circle,
                color: lastCheckIn.usedJoker
                    ? theme.colorScheme.tertiary
                    : theme.colorScheme.primary,
              ),
            ),
            title: Text(
              lastCheckIn.usedJoker ? 'Used a Joker' : 'Successful Check-in',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              _formatDate(lastCheckIn.timestamp),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ],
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

  String _formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays}d ${duration.inHours.remainder(24)}h';
    }
    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
    }
    if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m ${duration.inSeconds.remainder(60)}s';
    }
    return '${duration.inSeconds}s';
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
} 