import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/domain/bet/repositories/bet_repository.dart';
import 'package:betpot/features/check_in/presentation/screens/check_in_screen.dart';

/// Feature for handling bet check-ins
class CheckInFeature {
  final BetLifecycleService _lifecycleService;
  final BetRepository _repository;
  final String _userId;

  CheckInFeature({
    required BetLifecycleService lifecycleService,
    required BetRepository repository,
    required String userId,
  })  : _lifecycleService = lifecycleService,
        _repository = repository,
        _userId = userId;

  /// Create a check-in screen for a bet
  Widget createScreen(Bet bet) {
    return CheckInScreen(
      bet: bet,
      lifecycleService: _lifecycleService,
      repository: _repository,
      userId: _userId,
    );
  }
} 