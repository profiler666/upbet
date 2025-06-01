import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/features/add_reward/data/add_reward_state.dart';
import 'package:betpot/features/add_reward/presentation/screens/add_reward_screen.dart';
import 'package:provider/provider.dart';

/// Public API for the add reward feature
class AddRewardFeature {
  final BetLifecycleService _lifecycleService;
  final String _userId;

  /// Creates a new add reward feature
  const AddRewardFeature({
    required BetLifecycleService lifecycleService,
    required String userId,
  })  : _lifecycleService = lifecycleService,
        _userId = userId;

  /// Create the add reward screen for a bet
  Widget createScreen(String betId) {
    return ChangeNotifierProvider(
      create: (_) => AddRewardState(_lifecycleService),
      child: AddRewardScreen(
        betId: betId,
        userId: _userId,
      ),
    );
  }
} 