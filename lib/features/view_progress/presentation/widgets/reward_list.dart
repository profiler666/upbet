import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/reward.dart';
import 'package:betpot/domain/bet/services/reward_service.dart';

/// A widget that displays a list of rewards for a bet
/// Part of the view_progress atomic feature for viewing bet rewards
class RewardList extends StatelessWidget {
  final String betId;
  final RewardService _rewardService;

  const RewardList({
    super.key,
    required this.betId,
    required RewardService rewardService,
  }) : _rewardService = rewardService;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Reward>>(
      stream: _rewardService.getRewards(betId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Error: ${snapshot.error}'),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final rewards = snapshot.data!;
        if (rewards.isEmpty) {
          return const Center(
            child: Text('No rewards yet'),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rewards.length,
          itemBuilder: (context, index) {
            final reward = rewards[index];
            return ListTile(
              leading: const Icon(Icons.card_giftcard),
              title: Text(reward.title),
              subtitle: Text(reward.category.toString().split('.').last),
              trailing: Text(
                _formatDate(reward.createdAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            );
          },
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
} 