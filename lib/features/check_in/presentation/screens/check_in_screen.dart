import 'dart:async';
import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/models/check_in.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/domain/bet/repositories/firestore_bet_repository.dart';
import 'package:betpot/features/check_in/data/check_in_state.dart';
import 'package:betpot/features/check_in/presentation/widgets/check_in_button.dart';
import 'package:betpot/core/utils/date_utils.dart' as app_date_utils;

/// Screen for managing bet check-ins
class CheckInScreen extends StatefulWidget {
  final BetLifecycleService lifecycleService;
  final FirestoreBetRepository betRepository;
  final Bet bet;
  final String userId;

  const CheckInScreen({
    super.key,
    required this.lifecycleService,
    required this.betRepository,
    required this.bet,
    required this.userId,
  });

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  late CheckInState _state;
  StreamSubscription<Bet?>? _betSubscription;

  @override
  void initState() {
    super.initState();
    _state = CheckInState(
      lastCheckIn: null,
      streakCount: widget.bet.streakCount,
      jokerCount: widget.bet.jokerCount,
      windowStart: widget.bet.windowStart,
      windowEnd: widget.bet.windowEnd,
      status: widget.bet.status,
    );
    _loadCheckInData();
    _subscribeToBetUpdates();
  }

  @override
  void dispose() {
    _betSubscription?.cancel();
    super.dispose();
  }

  void _subscribeToBetUpdates() {
    _betSubscription = widget.lifecycleService
        .getBetStream(widget.bet.id)
        .listen((updatedBet) {
      if (updatedBet != null && mounted) {
        setState(() {
          _state = _state.copyWith(
            streakCount: updatedBet.streakCount,
            jokerCount: updatedBet.jokerCount,
            windowStart: updatedBet.windowStart,
            windowEnd: updatedBet.windowEnd,
            status: updatedBet.status,
          );
        });
      }
    });
  }

  Future<void> _loadCheckInData() async {
    try {
      final lastCheckIn = await widget.betRepository.getLatestCheckIn(widget.bet.id);
      if (!mounted) return;
      
      setState(() {
        _state = _state.copyWith(
          lastCheckIn: lastCheckIn,
          isLoading: false,
        );
      });
    } catch (e) {
      if (!mounted) return;
      
      setState(() {
        _state = _state.copyWith(
          error: e.toString(),
          isLoading: false,
        );
      });
    }
  }

  Future<void> _handleCheckIn({required bool useJoker}) async {
    if (useJoker) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Use Joker?'),
          content: const Text(
            'Using a joker will reset your streak but allow you to check in outside the time window. Are you sure?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Use Joker'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    setState(() {
      _state = _state.copyWith(
        isLoading: true,
        error: null,
      );
    });

    try {
      final checkIn = await widget.lifecycleService.performCheckIn(
        widget.bet.id,
        widget.userId,
      );

      if (!mounted) return;

      setState(() {
        _state = _state.copyWith(
          lastCheckIn: checkIn,
          isLoading: false,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                checkIn.usedJoker ? Icons.star : Icons.check_circle,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  checkIn.usedJoker
                      ? 'Check-in successful using a joker!'
                      : 'Check-in successful! 🔥',
                ),
              ),
            ],
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _state = _state.copyWith(
          error: e.toString(),
          isLoading: false,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Check In'),
      ),
      body: _state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.bet.challengeText,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  icon: Icons.local_fire_department,
                                  label: 'Streak',
                                  value: '${_state.streakCount}',
                                  color: Colors.orange,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildStatCard(
                                  icon: Icons.star,
                                  label: 'Jokers',
                                  value: '${_state.jokerCount}',
                                  color: Colors.amber,
                                ),
                              ),
                            ],
                          ),
                          if (_state.isCompleted || _state.hasFailed) ...[
                            const SizedBox(height: 16),
                            Card(
                              color: _state.isCompleted
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.red.withOpacity(0.1),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    Icon(
                                      _state.isCompleted
                                          ? Icons.emoji_events
                                          : Icons.warning,
                                      color: _state.isCompleted
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _state.isCompleted
                                            ? 'Challenge completed! 🎉'
                                            : 'Challenge failed 😔',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              color: _state.isCompleted
                                                  ? Colors.green
                                                  : Colors.red,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_state.lastCheckIn != null) ...[
                    Text(
                      'Last Check-in',
                      style: Theme.of(context).textTheme.titleMedium,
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
                    const SizedBox(height: 24),
                  ],
                  if (_state.isActive)
                    CheckInButton(
                      onCheckIn: _handleCheckIn,
                      canUseJoker: _state.jokerCount > 0,
                      isWithinWindow: _state.isWithinWindow,
                      timeUntilWindow: _state.timeUntilWindow,
                      timeRemaining: _state.timeRemaining,
                      windowDescription: _state.windowDescription,
                      isLoading: _state.isLoading,
                    ),
                  if (_state.error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _state.error!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
} 