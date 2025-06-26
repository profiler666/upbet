import 'package:flutter/foundation.dart';
import 'package:betpot/domain/bet/models/reward_category.dart' as rc;
import 'package:betpot/domain/bet/services/reward_service.dart';
import 'package:betpot/core/utils/error_handling.dart';

/// State management for the add reward feature
class AddRewardState extends ChangeNotifier {
  final RewardService _rewardService;
  
  bool _isLoading = false;
  String? _error;

  AddRewardState(this._rewardService);

  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Add a new reward to a bet
  Future<void> addReward(
    String betId,
    String userId,
    String title,
    String description,
    rc.RewardCategory category,
  ) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _rewardService.addReward(
        betId: betId,
        userId: userId,
        title: title,
        description: description,
        category: category,
      );
    } on AppError catch (e) {
      _error = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
} 