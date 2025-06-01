import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/domain/bet/models/bet.dart' as bet_models;
import 'package:betpot/domain/bet/models/reward_category.dart' as rc;
import 'package:betpot/core/utils/error_handling.dart';
import 'package:betpot/features/create_bet/data/create_bet_state.dart';
import 'package:betpot/features/create_bet/presentation/widgets/challenge_form.dart';
import 'package:betpot/features/create_bet/presentation/widgets/reward_input.dart';
import 'package:betpot/features/create_bet/presentation/widgets/participant_selector.dart';
import 'package:betpot/features/create_bet/presentation/widgets/step_indicator.dart';

/// Screen for creating a new bet
class CreateBetScreen extends StatefulWidget {
  final BetLifecycleService lifecycleService;
  final String userId;

  const CreateBetScreen({
    super.key,
    required this.lifecycleService,
    required this.userId,
  });

  @override
  State<CreateBetScreen> createState() => _CreateBetScreenState();
}

class _CreateBetScreenState extends State<CreateBetScreen> {
  late CreateBetState _state;
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    _state = CreateBetState();
  }

  void _handleStateChanged(CreateBetState newState) {
    setState(() => _state = newState);
  }

  Future<void> _handleCreate() async {
    // Validate all steps
    final challengeError = _state.validateChallengeStep();
    final rewardError = _state.validateRewardStep();
    final participantError = _state.validateParticipantStep();

    if (challengeError != null || rewardError != null || participantError != null) {
      setState(() {
        _state = _state.copyWith(
          error: challengeError ?? rewardError ?? participantError,
        );
      });
      return;
    }

    setState(() {
      _state = _state.copyWith(
        isLoading: true,
        error: null,
      );
    });

    try {
      // Create the bet
      final bet = await widget.lifecycleService.createBet(
        creatorId: widget.userId,
        challengeText: _state.challengeText,
        category: _state.category! as bet_models.BetCategory,
        frequency: _state.frequency! as bet_models.BetFrequency,
        durationInWeeks: _state.durationInWeeks!,
        visibility: _state.isInvite ? bet_models.BetVisibility.private : bet_models.BetVisibility.public,
      );

      // Add initial reward
      await widget.lifecycleService.addReward(
        bet.id,
        widget.userId,
        _state.initialRewardTitle,
        _state.initialRewardDescription ?? '',
        _state.initialRewardCategory!,
      );

      if (!mounted) return;

      // Show success and pop back
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bet created successfully!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    } on AppError catch (e) {
      setState(() {
        _state = _state.copyWith(
          error: e.message,
          isLoading: false,
        );
      });
    } catch (e) {
      setState(() {
        _state = _state.copyWith(
          error: 'An unexpected error occurred. Please try again.',
          isLoading: false,
        );
      });
    }
  }

  void _handleNext() {
    final error = _state.validateCurrentStep(_currentStep);
    if (error != null) {
      setState(() {
        _state = _state.copyWith(error: error);
      });
      return;
    }

    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
        _state = _state.copyWith(error: null);
      });
    } else {
      _handleCreate();
    }
  }

  void _handleBack() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
        _state = _state.copyWith(error: null);
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Bet'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _state.isLoading ? null : () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          // Step indicator
          Padding(
            padding: const EdgeInsets.all(16),
            child: StepIndicator(
              currentStep: _currentStep,
              totalSteps: 3,
              titles: const ['Challenge', 'Reward', 'Participant'],
            ),
          ),

          // Error message
          if (_state.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                _state.error!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),

          // Step content
          Expanded(
            child: IndexedStack(
              index: _currentStep,
              children: [
                ChallengeForm(
                  state: _state,
                  onStateChanged: _handleStateChanged,
                ),
                RewardInput(
                  state: _state,
                  onStateChanged: _handleStateChanged,
                ),
                ParticipantSelector(
                  state: _state,
                  onStateChanged: _handleStateChanged,
                ),
              ],
            ),
          ),

          // Navigation buttons
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _state.isLoading ? null : _handleBack,
                  child: Text(_currentStep == 0 ? 'Cancel' : 'Back'),
                ),
                ElevatedButton(
                  onPressed: _state.isLoading ? null : _handleNext,
                  child: Text(_currentStep == 2 ? 'Create' : 'Next'),
                ),
              ],
            ),
          ),

          // Loading indicator
          if (_state.isLoading)
            const LinearProgressIndicator(),
        ],
      ),
    );
  }
} 