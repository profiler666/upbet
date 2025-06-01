import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/models/bet_category.dart';
import 'package:betpot/domain/bet/models/bet_frequency.dart';
import 'package:betpot/domain/bet/models/bet_visibility.dart';

/// A widget that displays detailed information about a bet
/// Part of the view_progress atomic feature for viewing bet details
class BetDetails extends StatelessWidget {
  final Bet bet;

  const BetDetails({
    super.key,
    required this.bet,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),
        const SizedBox(height: 16),
        _buildDetails(context),
        const SizedBox(height: 16),
        _buildProgress(context),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          bet.challengeText,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildChip(context, bet.category.toString().split('.').last),
            const SizedBox(width: 8),
            _buildChip(context, bet.frequency.toString().split('.').last),
            const SizedBox(width: 8),
            _buildChip(context, bet.visibility.toString().split('.').last),
          ],
        ),
      ],
    );
  }

  Widget _buildDetails(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Duration: ${bet.durationInWeeks} weeks',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 4),
        Text(
          'Status: ${bet.status.toString().split('.').last}',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        if (bet.status == BetStatus.completed) ...[
          const SizedBox(height: 4),
          Text(
            'Completed: ${_formatDate(bet.completedAt!)}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
        if (bet.status == BetStatus.failed) ...[
          const SizedBox(height: 4),
          Text(
            'Failed: ${_formatDate(bet.failedAt!)}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ],
    );
  }

  Widget _buildProgress(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Progress',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              '🔥 ${bet.streakCount}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(width: 16),
            Text(
              '🃏 ${bet.jokerCount}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(width: 16),
            Text(
              '🎁 ${bet.rewardCount}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChip(BuildContext context, String label) {
    return Chip(
      label: Text(label),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
} 