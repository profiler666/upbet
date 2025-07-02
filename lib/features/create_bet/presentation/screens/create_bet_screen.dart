import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/core/utils/error_handling.dart';
import 'package:betpot/features/create_bet/data/create_bet_state.dart';
import 'package:betpot/features/create_bet/presentation/widgets/challenge_form.dart';
import 'package:betpot/features/create_bet/presentation/widgets/reward_input.dart';
import 'package:betpot/features/create_bet/presentation/widgets/participant_selector.dart';
import 'package:betpot/features/create_bet/presentation/widgets/invite_code_dialog.dart';
import 'package:go_router/go_router.dart';
import 'package:betpot/domain/bet/models/bet.dart';

/// Screen for creating a new bet
class CreateBetScreen extends StatefulWidget {
  final BetLifecycleService lifecycleService;
  final String userId;
  final String? initialChallengeText;
  final BetCategory? initialCategory;
  final BetFrequency? initialFrequency;
  final int? initialDurationInWeeks;

  const CreateBetScreen({
    super.key,
    required this.lifecycleService,
    required this.userId,
    this.initialChallengeText,
    this.initialCategory,
    this.initialFrequency,
    this.initialDurationInWeeks,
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
    _state = const CreateBetState();
    if (widget.initialChallengeText != null ||
        widget.initialCategory != null ||
        widget.initialFrequency != null ||
        widget.initialDurationInWeeks != null) {
      _state = _state.copyWith(
        challengeText: widget.initialChallengeText,
        category: widget.initialCategory,
        frequency: widget.initialFrequency,
        durationInWeeks: widget.initialDurationInWeeks,
      );
    }
  }

  void _handleStateChanged(CreateBetState newState) {
    setState(() {
      _state = newState;
    });
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  bool _canProceedToNextStep() {
    switch (_currentStep) {
      case 0: // Challenge step
        return _state.validateChallengeStep() == null;
      case 1: // Reward step
        return _state.validateRewardStep() == null;
      case 2: // Participants step
        return _state.validateParticipantStep() == null;
      default:
        return false;
    }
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

    // Ensure required fields are not null
    if (_state.challengeText == null ||
        _state.category == null ||
        _state.frequency == null ||
        _state.durationInWeeks == null ||
        _state.initialRewardTitle == null ||
        _state.initialRewardCategory == null) {
      setState(() {
        _state = _state.copyWith(
          error: 'Please fill in all required fields',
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
      // Create the bet and wait for it to be saved
      final bet = await widget.lifecycleService.createBet(
        creatorId: widget.userId,
        challengeText: _state.challengeText!,
        category: _state.category!,
        frequency: _state.frequency!,
        durationInWeeks: _state.durationInWeeks!,
        visibility: _state.visibility,
        participantId: _state.isSelfBet ? widget.userId : null,
        initialRewardTitle: _state.initialRewardTitle!,
        initialRewardCategory: _state.initialRewardCategory!,
      );

      if (!mounted) return;

      // Reset loading state before navigation/dialog
      setState(() {
        _state = _state.copyWith(isLoading: false);
      });

      // For invite bets, show the invite code dialog
      if (!_state.isSelfBet) {
        // Show the invite code dialog and wait for it to be dismissed
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (context) => InviteCodeDialog(
            inviteCode: bet.inviteCode!,
            onDismiss: () {
              Navigator.of(context).pop(); // Close dialog
            },
          ),
        );

        // Only navigate after dialog is dismissed
        if (mounted) {
          context.go('/');
        }
      } else {
        // For self-bets, navigate directly to explore screen
        if (mounted) {
          context.go('/');
          
          // Show success message after navigation
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bet created successfully!'),
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } on AppError catch (e) {
      if (!mounted) return;
      setState(() {
        _state = _state.copyWith(
          error: e.message,
          isLoading: false,
        );
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _state = _state.copyWith(
          error: 'An unexpected error occurred. Please try again.',
          isLoading: false,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get the current step title
    String getStepTitle() {
      switch (_currentStep) {
        case 0:
          return 'Create Challenge';
        case 1:
          return 'Add Reward';
        case 2:
          return 'Choose Participant';
        default:
          return 'Create Bet';
      }
    }

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Scaffold(
        appBar: AppBar(
          title: Text(getStepTitle()),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _state.isLoading ? null : () => Navigator.of(context).pop(),
          ),
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Minimal progress indicator
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: List.generate(3, (index) {
                    final isActive = index == _currentStep;
                    final isPast = index < _currentStep;
                    return Expanded(
                      child: Container(
                        height: 2,
                        margin: EdgeInsets.only(
                          right: index < 2 ? 4 : 0,
                          left: index > 0 ? 4 : 0,
                        ),
                        decoration: BoxDecoration(
                          color: isActive
                              ? Theme.of(context).colorScheme.primary
                              : isPast
                                  ? Theme.of(context).colorScheme.primary.withOpacity(0.5)
                                  : Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 16),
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
                child: _currentStep == 0
                    ? ChallengeForm(
                        state: _state,
                        onStateChanged: _handleStateChanged,
                      )
                    : _currentStep == 1
                        ? RewardInput(
                            state: _state,
                            onStateChanged: _handleStateChanged,
                            userId: widget.userId,
                          )
                        : ParticipantSelector(
                            state: _state,
                            onStateChanged: _handleStateChanged,
                          ),
              ),
              // Navigation buttons
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  border: Border(
                    top: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (_currentStep > 0)
                      OutlinedButton(
                        onPressed: _state.isLoading ? null : _previousStep,
                        child: const Text('Back'),
                      ),
                    if (_currentStep > 0)
                      const SizedBox(width: 12),
                    FilledButton(
                      onPressed: _state.isLoading
                          ? null
                          : (_canProceedToNextStep()
                              ? (_currentStep == 2 ? _handleCreate : _nextStep)
                              : null),
                      child: Text(_currentStep == 2 ? 'Create Bet' : 'Next'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 