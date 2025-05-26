import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/bet_creation_state.dart';
import '../models/bet_creation_mode.dart';
import '../models/bet_creation_dto.dart';
import '../services/bet_creation_service.dart';
import '../../../shared/models/reward_contribution.dart';

/// Notifier for managing bet creation state
class BetCreationNotifier extends ChangeNotifier {
  final BetCreationService _service;
  BetCreationState _state;

  BetCreationNotifier(this._service) : _state = BetCreationState.initial();

  /// Current state
  BetCreationState get state => _state;

  /// Updates the challenge details
  void updateChallenge({
    required String category,
    required String description,
    required String frequency,
    required int durationInDays,
    required bool isValid,
  }) {
    _state = _state.copyWith(
      category: category,
      description: description,
      frequency: frequency,
      durationInDays: durationInDays,
      isChallengeValid: isValid,
    );
    notifyListeners();
  }

  /// Updates the reward pot
  void updateRewardPot({
    required List<RewardContribution> contributions,
    required bool isValid,
  }) {
    _state = _state.copyWith(
      contributions: contributions,
      isRewardPotValid: isValid,
    );
    notifyListeners();
  }

  /// Updates the participant selection
  void updateParticipant({
    required bool isSelf,
    String? invitedUserId,
    required bool isValid,
  }) {
    _state = _state.copyWith(
      isSelf: isSelf,
      invitedUserId: invitedUserId,
      isParticipantValid: isValid,
    );
    notifyListeners();
  }

  /// Sets the creation mode (new or copy)
  void setMode(BetCreationMode mode) {
    _state = _state.copyWith(mode: mode);
    notifyListeners();
  }

  /// Resets the state to initial values
  void reset() {
    _state = BetCreationState.initial();
    notifyListeners();
  }

  /// Creates a new bet
  Future<void> createBet() async {
    if (!_state.isValid) {
      throw Exception('Cannot create bet: form is invalid');
    }

    _state = _state.copyWith(isSubmitting: true);
    notifyListeners();

    try {
      final dto = BetCreationDTO(
        category: _state.category,
        description: _state.description,
        frequency: _state.frequency,
        durationInDays: _state.durationInDays,
        contributions: _state.contributions,
        isSelf: _state.isSelf,
        invitedUserId: _state.invitedUserId,
        mode: _state.mode,
      );

      await _service.createBet(dto);
      _state = _state.copyWith(
        isSubmitting: false,
        isSubmitted: true,
      );
      notifyListeners();
    } catch (e) {
      _state = _state.copyWith(
        isSubmitting: false,
        error: e.toString(),
      );
      notifyListeners();
      rethrow;
    }
  }

  /// Copies an existing bet
  Future<String> copyBet(String betId) async {
    _state = _state.copyWith(isSubmitting: true);
    notifyListeners();

    try {
      final newBetId = await _service.copyBet(betId);
      _state = _state.copyWith(
        isSubmitting: false,
        isSubmitted: true,
      );
      notifyListeners();
      return newBetId;
    } catch (e) {
      _state = _state.copyWith(
        isSubmitting: false,
        error: e.toString(),
      );
      notifyListeners();
      rethrow;
    }
  }
} 