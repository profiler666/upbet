import 'package:flutter/material.dart';
import 'package:betpot/features/check_in/data/check_in_state.dart';

/// Button for checking in to a bet within its time window
class CheckInButton extends StatelessWidget {
  final Function({required bool useJoker}) onCheckIn;
  final bool canUseJoker;
  final bool isWithinWindow;
  final Duration timeUntilWindow;
  final Duration timeRemaining;
  final bool isLoading;
  final String windowDescription;

  const CheckInButton({
    super.key,
    required this.onCheckIn,
    required this.canUseJoker,
    required this.isWithinWindow,
    required this.timeUntilWindow,
    required this.timeRemaining,
    required this.windowDescription,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Window status card
        Card(
          color: isWithinWindow 
              ? Colors.green.withOpacity(0.1)
              : Colors.orange.withOpacity(0.1),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isWithinWindow ? Icons.access_time : Icons.schedule,
                      color: isWithinWindow ? Colors.green : Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        windowDescription,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: isWithinWindow ? Colors.green : Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Regular check-in button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: isWithinWindow && !isLoading
                ? () => onCheckIn(useJoker: false)
                : null,
            icon: Icon(
              isWithinWindow ? Icons.check_circle : Icons.schedule,
              color: Colors.white,
            ),
            label: Text(
              isWithinWindow ? 'Check In Now' : 'Check-in Not Available',
              style: const TextStyle(fontSize: 16),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isWithinWindow
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),

        // Joker button (if available)
        if (canUseJoker && !isWithinWindow) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: isLoading ? null : () => onCheckIn(useJoker: true),
              icon: const Icon(Icons.star, color: Colors.amber),
              label: const Text(
                'Use Joker to Check In',
                style: TextStyle(fontSize: 16),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.amber,
                side: const BorderSide(color: Colors.amber),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Using a joker will reset your streak but allow you to check in outside the time window.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
} 