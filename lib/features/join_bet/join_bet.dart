import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/features/join_bet/presentation/screens/join_bet_screen.dart';

/// Public API for the join bet feature
class JoinBetFeature {
  final BetLifecycleService _lifecycleService;
  final String userId;

  /// Creates a new join bet feature
  const JoinBetFeature({
    required BetLifecycleService lifecycleService,
    required this.userId,
  }) : _lifecycleService = lifecycleService;

  /// Create the join bet screen
  Widget createScreen() {
    return JoinBetScreen(
      lifecycleService: _lifecycleService,
      userId: userId,
    );
  }
} 