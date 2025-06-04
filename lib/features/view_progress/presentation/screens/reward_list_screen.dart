import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:betpot/domain/bet/services/reward_service.dart';
import 'package:betpot/domain/user/repositories/user_repository.dart';
import 'package:betpot/features/view_progress/presentation/widgets/reward_list.dart';

class RewardListScreen extends StatelessWidget {
  final String betId;
  final RewardService rewardService;
  final UserRepository userRepository;

  const RewardListScreen({
    super.key,
    required this.betId,
    required this.rewardService,
    required this.userRepository,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reward Pot'),
        actions: [
          // Add reward button in app bar
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/bet/$betId/rewards/add'),
            tooltip: 'Add Reward',
          ),
        ],
      ),
      body: RewardList(
        betId: betId,
        rewardService: rewardService,
        userRepository: userRepository,
        onAddReward: () => context.push('/bet/$betId/rewards/add'),
      ),
    );
  }
} 