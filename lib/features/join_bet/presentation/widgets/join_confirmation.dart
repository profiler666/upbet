import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';

/// A dialog that shows bet preview and confirms joining
class JoinConfirmation extends StatelessWidget {
  /// The bet to be joined
  final Bet bet;
  
  /// Called when the user confirms joining
  final VoidCallback onConfirm;
  
  /// Called when the user cancels
  final VoidCallback onCancel;
  
  /// Whether the join operation is in progress
  final bool isJoining;

  const JoinConfirmation({
    super.key,
    required this.bet,
    required this.onConfirm,
    required this.onCancel,
    this.isJoining = false,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Join Bet'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Challenge details
            Text(
              'Challenge',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              bet.challengeText,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            
            // Bet details
            _DetailRow(
              icon: Icons.calendar_today,
              label: 'Frequency',
              value: bet.frequency.toString().split('.').last,
            ),
            _DetailRow(
              icon: Icons.timer,
              label: 'Duration',
              value: '${bet.durationInWeeks} weeks',
            ),
            _DetailRow(
              icon: Icons.category,
              label: 'Category',
              value: bet.category.toString().split('.').last,
            ),
            const SizedBox(height: 16),
            
            // Reward info
            Text(
              'Reward Pot',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              '${bet.rewardCount} reward${bet.rewardCount == 1 ? '' : 's'}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
      actions: [
        // Cancel button
        TextButton(
          onPressed: isJoining ? null : onCancel,
          child: const Text('Cancel'),
        ),
        
        // Join button
        FilledButton(
          onPressed: isJoining ? null : onConfirm,
          child: isJoining
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Join Bet'),
        ),
      ],
    );
  }
}

/// A row showing a detail with an icon
class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
} 