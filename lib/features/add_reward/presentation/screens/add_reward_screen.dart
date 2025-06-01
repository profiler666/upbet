import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:betpot/features/add_reward/data/add_reward_state.dart';
import 'package:betpot/features/add_reward/presentation/widgets/reward_form.dart';
import 'package:betpot/core/utils/error_handling.dart';

/// Screen for adding rewards to a bet
class AddRewardScreen extends StatelessWidget {
  final String betId;
  final String userId;

  const AddRewardScreen({
    super.key,
    required this.betId,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Reward'),
      ),
      body: Consumer<AddRewardState>(
        builder: (context, state, child) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    state.error!,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: RewardForm(
              betId: betId,
              userId: userId,
              onRewardAdded: (reward) async {
                await state.addReward(
                  betId,
                  userId,
                  reward.title,
                  reward.description,
                  reward.category,
                );
                if (state.error == null) {
                  Navigator.of(context).pop();
                }
              },
            ),
          );
        },
      ),
    );
  }
} 