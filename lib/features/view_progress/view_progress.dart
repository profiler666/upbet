import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/domain/bet/repositories/firestore_bet_repository.dart';
import 'package:betpot/features/view_progress/presentation/screens/view_progress_screen.dart';

/// Public API for the view progress feature
class ViewProgressFeature {
  final BetLifecycleService _lifecycleService;
  final FirestoreBetRepository _betRepository;
  final String _userId;

  /// Creates a new view progress feature
  const ViewProgressFeature({
    required BetLifecycleService lifecycleService,
    required FirestoreBetRepository betRepository,
    required String userId,
  })  : _lifecycleService = lifecycleService,
        _betRepository = betRepository,
        _userId = userId;

  /// Create the view progress screen for a bet
  Widget createScreen(String betId) {
    return ViewProgressScreen(
      betId: betId,
      repository: _betRepository,
    );
  }
} 