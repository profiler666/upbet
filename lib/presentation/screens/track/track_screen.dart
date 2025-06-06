import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/domain/bet/services/reward_service.dart';
import 'package:betpot/domain/user/repositories/user_repository.dart';
import 'package:betpot/presentation/screens/track/widgets/active_bet_card.dart';
import 'package:betpot/presentation/shared/common.dart';
import 'package:go_router/go_router.dart';

/// Screen for tracking bets and performing check-ins
class TrackScreen extends StatefulWidget {
  final String userId;
  final BetLifecycleService betService;
  final RewardService rewardService;
  final UserRepository userRepository;

  const TrackScreen({
    super.key,
    required this.userId,
    required this.betService,
    required this.rewardService,
    required this.userRepository,
  });

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  BetStatus _selectedFilter = BetStatus.active;

  Stream<List<Bet>> _getBetsStream() {
    switch (_selectedFilter) {
      case BetStatus.active:
        return widget.betService.getActiveBetsWithWindowUpdates(widget.userId);
      case BetStatus.completed:
        return widget.betService.repository.getCompletedBets(widget.userId);
      case BetStatus.failed:
        return widget.betService.repository.getFailedBets(widget.userId);
      default:
        return widget.betService.getActiveBetsWithWindowUpdates(widget.userId);
    }
  }

  String _getEmptyStateMessage() {
    switch (_selectedFilter) {
      case BetStatus.active:
        return 'No Active Bets';
      case BetStatus.completed:
        return 'No Completed Bets';
      case BetStatus.failed:
        return 'No Failed Bets';
      default:
        return 'No Bets';
    }
  }

  IconData _getEmptyStateIcon() {
    switch (_selectedFilter) {
      case BetStatus.active:
        return Icons.emoji_events_outlined;
      case BetStatus.completed:
        return Icons.emoji_events;
      case BetStatus.failed:
        return Icons.sentiment_dissatisfied_outlined;
      default:
        return Icons.emoji_events_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: Column(
        children: [
          // Filter chips
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Active'),
                    selected: _selectedFilter == BetStatus.active,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedFilter = BetStatus.active);
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Completed'),
                    selected: _selectedFilter == BetStatus.completed,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedFilter = BetStatus.completed);
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Failed'),
                    selected: _selectedFilter == BetStatus.failed,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedFilter = BetStatus.failed);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          // Bet list
          Expanded(
            child: StreamBuilder<List<Bet>>(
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
                          color: theme.colorScheme.error,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading bets',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          snapshot.error.toString(),
                          style: theme.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: () {
                            // The stream will automatically retry
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const LoadingIndicator(
                    message: 'Loading bets...',
                  );
                }

                final bets = snapshot.data!;
                if (bets.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _getEmptyStateIcon(),
                          size: 48,
                          color: theme.colorScheme.primary.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _getEmptyStateMessage(),
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (_selectedFilter == BetStatus.active) ...[
                          const SizedBox(height: 24),
                          FilledButton.icon(
                            onPressed: () => context.push('/create-bet'),
                            icon: const Icon(Icons.add),
                            label: const Text('Create Bet'),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: bets.length,
                  itemBuilder: (context, index) {
                    final bet = bets[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: ActiveBetCard(
                        bet: bet,
                        onCheckIn: (String betId) async {
                          try {
                            await widget.betService.performCheckIn(betId, widget.userId);
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(e.toString()),
                                  backgroundColor: theme.colorScheme.error,
                                ),
                              );
                            }
                            rethrow;
                          }
                        },
                        onAddReward: () {
                          context.push('/bet/${bet.id}/rewards/add');
                        },
                        rewardService: widget.rewardService,
                        userRepository: widget.userRepository,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
} 