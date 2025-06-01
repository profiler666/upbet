import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/presentation/shared/cards.dart';
import 'package:betpot/presentation/shared/buttons.dart';

/// A card widget for displaying a friend's bet with interaction controls
class FriendBetCard extends StatelessWidget {
  final Bet bet;
  final String friendName;
  final String? friendAvatarUrl;
  final VoidCallback onJoin;
  final VoidCallback onViewProfile;
  final VoidCallback onSendMessage;

  const FriendBetCard({
    super.key,
    required this.bet,
    required this.friendName,
    this.friendAvatarUrl,
    required this.onJoin,
    required this.onViewProfile,
    required this.onSendMessage,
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
                backgroundImage: friendAvatarUrl != null
                    ? NetworkImage(friendAvatarUrl!)
                    : null,
                child: friendAvatarUrl == null
                    ? Text(friendName[0].toUpperCase())
                    : null,
              ),
              const SizedBox(width: 8),
              Text(
                friendName,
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
              BetPotButton.secondary(
                onPressed: onSendMessage,
                child: const Text('Message'),
              ),
            ],
          ),
        ],
      ),
    );
  }
} 