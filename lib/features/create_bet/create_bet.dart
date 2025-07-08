import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/presentation/screens/create_bet/create_bet_screen.dart';

/// Public API for the create bet feature
class CreateBetFeature {
  final BetLifecycleService _lifecycleService;

  /// Creates a new create bet feature
  const CreateBetFeature({
    required BetLifecycleService lifecycleService,
  }) : _lifecycleService = lifecycleService;

  /// Create the create bet screen
  Widget createScreen({required String userId}) {
    return CreateBetScreen(
      lifecycleService: _lifecycleService,
      userId: userId,
    );
  }
} 