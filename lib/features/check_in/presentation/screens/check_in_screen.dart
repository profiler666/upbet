import 'dart:async';
import 'dart:math' show min;
import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/models/check_in.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/features/check_in/presentation/state/check_in_state.dart';
import 'package:betpot/features/check_in/presentation/widgets/check_in_button.dart';
import 'package:betpot/domain/bet/repositories/bet_repository.dart';
import 'package:betpot/core/utils/error_handling.dart';

/// Screen for managing bet check-ins
class CheckInScreen extends StatefulWidget {
  final BetLifecycleService lifecycleService;
  final String betId;
  final Bet bet;
  final String userId;
  final Function(CheckInState)? onStateChanged;

  const CheckInScreen({
    super.key,
    required this.lifecycleService,
    required this.betId,
    required this.bet,
    required this.userId,
    this.onStateChanged,
  });

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  late CheckInState _state;
  StreamSubscription<Bet?>? _betSubscription;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _state = CheckInState(
      isLoading: false,
      isWithinWindow: _isWithinWindow(),
      windowStartTime: widget.bet.windowStart,
      windowEndTime: widget.bet.windowEnd,
      completionRatio: widget.bet.completionCount / _getTotalWindows(widget.bet),
      streakCount: widget.bet.streakCount,
      jokerCount: widget.bet.jokerCount,
      lastCheckInTime: widget.bet.lastCheckIn,
      hasCheckedInToday: _hasCheckedInToday(),
    );

    // Listen to bet updates
    _betSubscription = widget.lifecycleService.getBetStream(widget.betId).listen((bet) {
      if (bet != null) {
        setState(() {
          _state = _state.copyWith(
            isWithinWindow: _isWithinWindow(),
            windowStartTime: bet.windowStart,
            windowEndTime: bet.windowEnd,
            completionRatio: bet.completionCount / _getTotalWindows(bet),
            streakCount: bet.streakCount,
            jokerCount: bet.jokerCount,
            lastCheckInTime: bet.lastCheckIn,
            hasCheckedInToday: _hasCheckedInToday(),
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _betSubscription?.cancel();
    super.dispose();
  }

  bool _isWithinWindow() {
    final now = DateTime.now().toUtc();
    return now.isAfter(widget.bet.windowStart) && 
           now.isBefore(widget.bet.windowEnd);
  }

  bool _hasCheckedInToday() {
    if (widget.bet.lastCheckIn == null) return false;
    final now = DateTime.now().toUtc();
    return widget.bet.lastCheckIn!.isAfter(widget.bet.windowStart) && 
           widget.bet.lastCheckIn!.isBefore(widget.bet.windowEnd);
  }

  Future<void> _handleCheckIn({required bool useJoker}) async {
    if (_isLoading) return; // Prevent multiple check-ins while loading

    setState(() => _isLoading = true);

    try {
      // Optimistically update UI
      final optimisticState = _state.copyWith(
        isLoading: true,
        lastCheckInTime: DateTime.now().toUtc(),
        hasCheckedInToday: true, // Optimistically set to true
      );
      widget.onStateChanged?.call(optimisticState);

      // Perform check-in
      final checkIn = await widget.lifecycleService.performCheckIn(
        widget.betId,
        widget.userId,
      );

      // Get updated bet state
      final updatedBet = await widget.lifecycleService.repository.getBet(widget.betId);
      if (updatedBet == null) {
        throw AppError.notFound('Bet not found after check-in');
      }

      // Update UI with actual result
      final newState = _state.copyWith(
        isLoading: false,
        completionRatio: updatedBet.completionCount / _getTotalWindows(updatedBet),
        streakCount: updatedBet.streakCount,
        jokerCount: updatedBet.jokerCount,
        lastCheckInTime: updatedBet.lastCheckIn,
        hasCheckedInToday: checkIn.isSuccessful,
      );
      widget.onStateChanged?.call(newState);

      // Show success feedback
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(checkIn.isSuccessful 
              ? 'Check-in successful! Keep up the good work! 🎉'
              : 'Check-in recorded with joker. Stay on track! 🎯'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      // Revert optimistic update on error
      final errorState = _state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      widget.onStateChanged?.call(errorState);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Check-in failed: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'Retry',
              onPressed: () => _handleCheckIn(useJoker: false),
              textColor: Theme.of(context).colorScheme.onError,
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  int _getTotalWindows(Bet bet) {
    return bet.frequency == BetFrequency.daily 
      ? bet.durationInWeeks * 7 
      : bet.durationInWeeks;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Check In'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Challenge text
                  Text(
                    widget.bet.challengeText,
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // Progress section
                  _buildStatCard(
                    title: 'Progress',
                    child: Column(
                      children: [
                        LinearProgressIndicator(
                          value: _state.completionRatio,
                          backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${(_state.completionRatio * 100).round()}% Complete',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Stats section
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          title: 'Streak',
                          child: Text(
                            '${_state.streakCount} days',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildStatCard(
                          title: 'Jokers',
                          child: Text(
                            '${_state.jokerCount} left',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Check-in button
                  CheckInButton(
                    isWithinWindow: _state.isWithinWindow,
                    isLoading: _isLoading,
                    onCheckIn: _handleCheckIn,
                    timeUntilWindow: _state.timeRemaining,
                    timeRemaining: _state.timeRemaining,
                    windowDescription: _state.windowDescription,
                  ),
                  if (_state.error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _state.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required Widget child,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
} 