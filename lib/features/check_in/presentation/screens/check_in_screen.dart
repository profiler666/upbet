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

  Future<void> _handleCheckIn() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      // Optimistically update UI
      final optimisticState = _state.copyWith(
        isLoading: true,
        lastCheckInTime: DateTime.now().toUtc(),
        hasCheckedInToday: true,
      );
      widget.onStateChanged?.call(optimisticState);

      // Perform check-in
      final checkIn = await widget.lifecycleService.performCheckIn(
        widget.betId,
        widget.userId,
      );

      // Update UI with actual result
      final newState = _state.copyWith(
        isLoading: false,
        lastCheckInTime: checkIn.timestamp,
        hasCheckedInToday: true,
      );
      widget.onStateChanged?.call(newState);

      // Show success feedback
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Check-in successful! Keep up the good work! 🎉'),
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    } on AppError catch (e) {
      // Handle specific error types
      String errorMessage;
      switch (e.type) {
        case ErrorType.network:
          errorMessage = 'Network error. Please check your connection and try again.';
          break;
        case ErrorType.state:
          errorMessage = 'Cannot check in: ${e.message}';
          break;
        case ErrorType.permission:
          errorMessage = 'You do not have permission to check in to this bet.';
          break;
        default:
          errorMessage = 'Check-in failed: ${e.message}';
      }

      // Revert optimistic update
      final errorState = _state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
      widget.onStateChanged?.call(errorState);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            action: e.type == ErrorType.network ? SnackBarAction(
              label: 'Retry',
              onPressed: _handleCheckIn,
              textColor: Theme.of(context).colorScheme.onError,
            ) : null,
          ),
        );
      }
    } catch (e) {
      // Handle unexpected errors
      final errorState = _state.copyWith(
        isLoading: false,
        error: 'An unexpected error occurred. Please try again.',
      );
      widget.onStateChanged?.call(errorState);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('An unexpected error occurred. Please try again.'),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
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
                    onCheckIn: _handleCheckIn,
                    isWithinWindow: _state.isWithinWindow,
                    timeUntilWindow: _state.timeRemaining,
                    timeRemaining: _state.timeRemaining,
                    windowDescription: _state.windowDescription,
                    isLoading: _isLoading,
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