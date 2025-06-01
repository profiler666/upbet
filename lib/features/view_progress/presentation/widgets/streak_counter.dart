import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';

/// Widget for displaying streak count
class StreakCounter extends StatelessWidget {
  final int count;
  final BetFrequency frequency;

  const StreakCounter({
    super.key,
    required this.count,
    required this.frequency,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDaily = frequency == BetFrequency.daily;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              Icons.local_fire_department,
              color: theme.colorScheme.primary,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              count.toString(),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              isDaily ? 'Day Streak' : 'Week Streak',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
} 