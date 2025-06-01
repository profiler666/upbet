import 'dart:async';
import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/models/bet_frequency.dart' as bet_frequency;
import 'package:betpot/domain/bet/models/check_in.dart';
import 'package:betpot/domain/bet/repositories/bet_repository.dart';
import 'package:betpot/features/view_progress/data/view_progress_state.dart';
import 'package:betpot/features/view_progress/presentation/widgets/progress_bar.dart';
import 'package:betpot/features/view_progress/presentation/widgets/streak_counter.dart';
import 'package:betpot/core/utils/date_utils.dart' as app_date_utils;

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

  const ViewProgressScreen({
    super.key,
    required this.betId,
    required this.repository,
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
        appBar: AppBar(title: const Text('Bet Progress')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_state.error!),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadBet,
                child: const Text('Retry'),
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
        title: const Text('Bet Progress'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadBet,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Bet details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bet.challengeText,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Category: ${bet.category.name}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    Text(
                      'Frequency: ${bet.frequency.name}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    Text(
                      'Duration: ${bet.durationInWeeks} weeks',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Progress bar
            ProgressBar(
              progress: _state.progressPercentage,
              totalCheckIns: bet.durationInWeeks * (bet.frequency == bet_frequency.BetFrequency.daily ? 7 : 1),
              completedCheckIns: _state.streakCount,
            ),
            const SizedBox(height: 16),

            // Streak counter
            StreakCounter(
              count: _state.streakCount,
              frequency: bet.frequency,
            ),
            const SizedBox(height: 16),

            // Time window info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _state.isWithinWindow ? Icons.access_time : Icons.timer_outlined,
                          color: _state.isWithinWindow
                              ? theme.colorScheme.primary
                              : theme.colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _state.isWithinWindow ? 'Check-in Window Open' : 'Check-in Window Closed',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: _state.isWithinWindow
                                ? theme.colorScheme.primary
                                : theme.colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTimeRow(
                      context,
                      'Window Start',
                      app_date_utils.DateUtils.formatForDisplay(_state.windowStart),
                    ),
                    const SizedBox(height: 8),
                    _buildTimeRow(
                      context,
                      'Window End',
                      app_date_utils.DateUtils.formatForDisplay(_state.windowEnd),
                    ),
                    if (!_state.isWithinWindow) ...[
                      const SizedBox(height: 16),
                      _buildTimeRow(
                        context,
                        'Next Window',
                        app_date_utils.DateUtils.formatForDisplay(_state.nextWindowStart),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Last check-in
            if (_state.lastCheckIn != null) ...[
              const SizedBox(height: 24),
              Text(
                'Last Check-in',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: Icon(
                    _state.lastCheckIn!.usedJoker
                        ? Icons.star
                        : Icons.check_circle,
                    color: _state.lastCheckIn!.usedJoker
                        ? Colors.amber
                        : Colors.green,
                  ),
                  title: Text(
                    _state.lastCheckIn!.usedJoker
                        ? 'Used Joker'
                        : 'Regular Check-in',
                  ),
                  subtitle: Text(
                    app_date_utils.DateUtils.formatForDisplay(_state.lastCheckIn!.timestamp),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTimeRow(BuildContext context, String label, String time) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          time,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
} 