import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/presentation/shared/cards.dart';
import 'package:betpot/presentation/shared/buttons.dart';

/// A card widget for displaying an active bet with check-in controls
class ActiveBetCard extends StatelessWidget {
  final Bet bet;
  final VoidCallback onCheckIn;
  final VoidCallback onUseJoker;
  final VoidCallback onAddReward;

  const ActiveBetCard({
    super.key,
    required this.bet,
    required this.onCheckIn,
    required this.onUseJoker,
    required this.onAddReward,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isInWindow = now.isAfter(bet.windowStart) && now.isBefore(bet.windowEnd);
    final hasCheckedIn = bet.lastCheckIn != null && 
        bet.lastCheckIn!.isAfter(bet.windowStart) && 
        bet.lastCheckIn!.isBefore(bet.windowEnd);

    return BetCard(
      bet: bet,
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Streak: ${bet.streakCount}/${bet.durationInWeeks * (bet.frequency == BetFrequency.daily ? 7 : 1)}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            'Jokers: ${bet.jokerCount}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            'Rewards: ${bet.rewardCount}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              BetPotButton.primary(
                onPressed: isInWindow && !hasCheckedIn ? onCheckIn : null,
                child: const Text('Check In'),
              ),
              BetPotButton.secondary(
                onPressed: bet.jokerCount > 0 ? onUseJoker : null,
                child: const Text('Use Joker'),
              ),
              BetPotButton.secondary(
                onPressed: onAddReward,
                child: const Text('Add Reward'),
              ),
            ],
          ),
        ],
      ),
    );
  }
} 