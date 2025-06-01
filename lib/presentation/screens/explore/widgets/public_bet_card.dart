import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/presentation/shared/cards.dart';
import 'package:betpot/presentation/shared/buttons.dart';

/// A card widget for displaying a public bet with join controls
class PublicBetCard extends StatelessWidget {
  final Bet bet;
  final String creatorName;
  final String? creatorAvatarUrl;
  final VoidCallback onJoin;
  final VoidCallback onViewProfile;

  const PublicBetCard({
    super.key,
    required this.bet,
    required this.creatorName,
    this.creatorAvatarUrl,
    required this.onJoin,
    required this.onViewProfile,
  });

  @override
  Widget build(BuildContext context) {
    return BetCard(
      bet: bet,
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundImage: creatorAvatarUrl != null
                    ? NetworkImage(creatorAvatarUrl!)
                    : null,
                child: creatorAvatarUrl == null
                    ? Text(creatorName[0].toUpperCase())
                    : null,
              ),
              const SizedBox(width: 8),
              Text(
                creatorName,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              BetPotButton.primary(
                onPressed: onJoin,
                child: const Text('Join Bet'),
              ),
              BetPotButton.secondary(
                onPressed: onViewProfile,
                child: const Text('View Profile'),
              ),
            ],
          ),
        ],
      ),
    );
  }
} 