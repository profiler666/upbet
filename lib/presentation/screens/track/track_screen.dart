import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/core/utils/error_handling.dart';
import 'package:betpot/presentation/screens/track/widgets/active_bet_card.dart';

/// Screen for tracking active bets and performing check-ins
class TrackScreen extends StatefulWidget {
  final String userId;
  final BetLifecycleService betService;

  const TrackScreen({
    super.key,
    required this.userId,
    required this.betService,
  });

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Bets'),
      ),
      body: StreamBuilder<List<Bet>>(
        stream: widget.betService.getActiveBets(widget.userId),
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
              child: Text('No active bets to track'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: bets.length,
            itemBuilder: (context, index) {
              final bet = bets[index];
              return ActiveBetCard(
                bet: bet,
                onCheckIn: () => _handleCheckIn(bet),
                onUseJoker: () => _handleUseJoker(bet),
                onAddReward: () => _handleAddReward(bet),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _handleCheckIn(Bet bet) async {
    try {
      await widget.betService.performCheckIn(bet.id, widget.userId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Check-in successful!')),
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

  Future<void> _handleUseJoker(Bet bet) async {
    try {
      await widget.betService.useJoker(bet.id, widget.userId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Joker used successfully!')),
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

  Future<void> _handleAddReward(Bet bet) async {
    // TODO: Navigate to add reward screen
  }
} 