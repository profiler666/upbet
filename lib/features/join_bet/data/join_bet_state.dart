import 'package:flutter/foundation.dart';
import 'package:betpot/domain/bet/models/bet.dart';

/// State for the join bet feature
@immutable
class JoinBetState {
  final String inviteCode;
  final bool isLoading;
  final String? error;
  final Bet? betPreview;

  const JoinBetState({
    this.inviteCode = '',
    this.isLoading = false,
    this.error,
    this.betPreview,
  });

  JoinBetState copyWith({
    String? inviteCode,
    bool? isLoading,
    String? error,
    Bet? betPreview,
  }) {
    return JoinBetState(
      inviteCode: inviteCode ?? this.inviteCode,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      betPreview: betPreview ?? this.betPreview,
    );
  }
} 