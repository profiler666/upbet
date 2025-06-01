import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/core/utils/error_handling.dart';
import 'package:betpot/presentation/screens/explore/widgets/public_bet_card.dart';

/// Screen showing public bets feed and bet creation
class ExploreScreen extends StatefulWidget {
  final String userId;
  final BetLifecycleService betService;

  const ExploreScreen({
    super.key,
    required this.userId,
    required this.betService,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Bets'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // TODO: Navigate to create bet screen
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Bet>>(
        stream: widget.betService.getPublicBets(),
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

          final bets = snapshot.data!;

          if (bets.isEmpty) {
            return const Center(
              child: Text('No public bets available'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: bets.length,
            itemBuilder: (context, index) {
              final bet = bets[index];
              return PublicBetCard(
                bet: bet,
                creatorName: bet.creatorId, // TODO: Get creator name from user service
                onJoin: () => _handleJoinBet(bet),
                onViewProfile: () {
                  // TODO: Navigate to creator profile
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Navigate to create bet screen
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _handleJoinBet(Bet bet) async {
    try {
      await widget.betService.joinBet(bet.id, widget.userId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Successfully joined bet!')),
        );
      }
    } on AppError catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An unexpected error occurred')),
        );
      }
    }
  }
} 