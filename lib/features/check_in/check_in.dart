import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/domain/bet/repositories/firestore_bet_repository.dart';
import 'package:betpot/features/check_in/presentation/screens/check_in_screen.dart';

/// Feature for handling bet check-ins
class CheckInFeature {
  final BetLifecycleService _lifecycleService;
  final FirestoreBetRepository _betRepository;
  final String _userId;

  CheckInFeature({
    required BetLifecycleService lifecycleService,
    required FirestoreBetRepository betRepository,
    required String userId,
  })  : _lifecycleService = lifecycleService,
        _betRepository = betRepository,
        _userId = userId;

  /// Create a check-in screen for a bet
  Widget createScreen(Bet bet) {
    return CheckInScreen(
      bet: bet,
      lifecycleService: _lifecycleService,
      betRepository: _betRepository,
      userId: _userId,
    );
  }
} 