import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/repositories/bet_repository.dart';
import 'package:betpot/presentation/shared/cards.dart';
import 'package:betpot/presentation/shared/common.dart';

class FriendBetList extends StatefulWidget {
  final String userId;
  final BetRepository betRepository;
  final BetStatus status;

  const FriendBetList({
    super.key,
    required this.userId,
    required this.betRepository,
    required this.status,
  });

  @override
  State<FriendBetList> createState() => _FriendBetListState();
}

class _FriendBetListState extends State<FriendBetList> {
  Stream<List<Bet>> _getBetsStream() {
    switch (widget.status) {
      case BetStatus.active:
        return widget.betRepository.getActiveBets(widget.userId);
      case BetStatus.completed:
        return Stream.fromFuture(
          (widget.betRepository as dynamic).getCompletedBets(widget.userId),
        );
      case BetStatus.failed:
        return Stream.fromFuture(
          (widget.betRepository as dynamic).getFailedBets(widget.userId),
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
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final bets = snapshot.data!;

        if (bets.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _getStatusIcon(widget.status),
                  size: 64,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(height: 16),
                Text(
                  _getEmptyMessage(widget.status),
                  style: Theme.of(context).textTheme.titleMedium,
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
                Navigator.pushNamed(
                  context,
                  '/bet/${bet.id}',
                );
              },
            );
          },
        );
      },
    );
  }

  IconData _getStatusIcon(BetStatus status) {
    switch (status) {
      case BetStatus.active:
        return Icons.timer_outlined;
      case BetStatus.completed:
        return Icons.check_circle_outline;
      case BetStatus.failed:
        return Icons.cancel_outlined;
      default:
        return Icons.help_outline;
    }
  }

  String _getEmptyMessage(BetStatus status) {
    switch (status) {
      case BetStatus.active:
        return 'No active bets';
      case BetStatus.completed:
        return 'No completed bets';
      case BetStatus.failed:
        return 'No failed bets';
      default:
        return 'No bets';
    }
  }
} 