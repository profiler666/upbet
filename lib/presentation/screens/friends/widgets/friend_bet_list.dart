import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/repositories/bet_repository.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/presentation/shared/cards.dart';
import 'package:betpot/presentation/shared/common.dart';

class FriendBetList extends StatefulWidget {
  final String userId;
  final String friendId;
  final String friendName;
  final String? friendAvatarUrl;
  final BetRepository betRepository;
  final BetLifecycleService betService;
  final BetStatus status;

  const FriendBetList({
    super.key,
    required this.userId,
    required this.friendId,
    required this.friendName,
    this.friendAvatarUrl,
    required this.betRepository,
    required this.betService,
    required this.status,
  });

  @override
  State<FriendBetList> createState() => _FriendBetListState();
}

class _FriendBetListState extends State<FriendBetList> {
  Stream<List<Bet>> _getBetsStream() {
    switch (widget.status) {
      case BetStatus.active:
        return widget.betRepository.getActiveBetsStream(widget.friendId);
      case BetStatus.completed:
        return Stream.fromFuture(
          (widget.betRepository as dynamic).getCompletedBets(widget.friendId),
        );
      case BetStatus.failed:
        return Stream.fromFuture(
          (widget.betRepository as dynamic).getFailedBets(widget.friendId),
        );
      default:
        return Stream.value([]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Bet>>(
      stream: _getBetsStream(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error loading bets',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  snapshot.error.toString(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => setState(() {}),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (!snapshot.hasData) {
          return const LoadingIndicator(message: 'Loading bets...');
        }

        final bets = snapshot.data!;
        if (bets.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.emoji_events_outlined,
                  size: 48,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'No ${widget.status.name.toLowerCase()} bets',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: bets.length,
          itemBuilder: (context, index) {
            final bet = bets[index];
            return BetCard(
              bet: bet,
              onTap: () {
                // Navigate to bet details
                context.push('/bet/${bet.id}');
              },
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.emoji_events_outlined,
                    size: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${bet.rewardCount} rewards',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
} 