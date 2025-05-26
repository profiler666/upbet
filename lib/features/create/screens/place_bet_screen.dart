import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../shared/models/reward_contribution.dart';
import '../providers/bet_creation_provider.dart';
import '../widgets/challenge_card.dart';
import '../widgets/reward_pot_card.dart';
import '../widgets/participant_card.dart';
import '../models/bet_creation_mode.dart';

/// Main screen for bet creation flow
class PlaceBetScreen extends StatefulWidget {
  /// Optional bet ID to copy from
  final String? copyFromBetId;

  /// Optional mode to start in
  final BetCreationMode? initialMode;

  const PlaceBetScreen({
    super.key,
    this.copyFromBetId,
    this.initialMode,
  });

  @override
  State<PlaceBetScreen> createState() => _PlaceBetScreenState();
}

class _PlaceBetScreenState extends State<PlaceBetScreen> {
  final _pageController = PageController();
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    // Set initial mode if provided
    if (widget.initialMode != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<BetCreationNotifier>().setMode(widget.initialMode!);
      });
    }
    // Copy bet if ID provided
    if (widget.copyFromBetId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          await context.read<BetCreationNotifier>().copyBet(widget.copyFromBetId!);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Bet copied successfully')),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to copy bet: $e')),
            );
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep++);
    } else {
      _submitBet();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep--);
    }
  }

  Future<void> _submitBet() async {
    try {
      await context.read<BetCreationNotifier>().createBet();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bet created successfully')),
        );
        Navigator.of(context).pop(true); // Return success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create bet: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BetCreationNotifier>(
      builder: (context, notifier, _) {
        final state = notifier.state;
        return Scaffold(
          appBar: AppBar(
            title: Text(state.mode.displayName),
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ),
          body: Column(
            children: [
              // Progress indicator
              LinearProgressIndicator(
                value: (_currentStep + 1) / 3,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).primaryColor,
                ),
              ),
              // Step indicator
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildStepIndicator(0, 'Challenge'),
                    _buildStepIndicator(1, 'Reward Pot'),
                    _buildStepIndicator(2, 'Participant'),
                  ],
                ),
              ),
              // Cards
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    ChallengeCard(
                      onChallengeUpdated: ({
                        required String category,
                        required String description,
                        required String frequency,
                        required int durationInDays,
                        required bool isValid,
                      }) => notifier.updateChallenge(
                        category: category,
                        description: description,
                        frequency: frequency,
                        durationInDays: durationInDays,
                        isValid: isValid,
                      ),
                    ),
                    RewardPotCard(
                      onRewardPotUpdated: ({
                        required List<RewardContribution> contributions,
                        required bool isValid,
                      }) => notifier.updateRewardPot(
                        contributions: contributions,
                        isValid: isValid,
                      ),
                    ),
                    ParticipantCard(
                      onParticipantUpdated: ({
                        required bool isSelf,
                        String? invitedUserId,
                        required bool isValid,
                      }) => notifier.updateParticipant(
                        isSelf: isSelf,
                        invitedUserId: invitedUserId,
                        isValid: isValid,
                      ),
                    ),
                  ],
                ),
              ),
              // Navigation buttons
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_currentStep > 0)
                      TextButton(
                        onPressed: _previousStep,
                        child: const Text('Back'),
                      )
                    else
                      const SizedBox.shrink(),
                    ElevatedButton(
                      onPressed: state.isValid ? _nextStep : null,
                      child: Text(_currentStep < 2 ? 'Next' : 'Create Bet'),
                    ),
                    // Debug info
                    if (kDebugMode) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Debug - Validation State:\n'
                        'Challenge Valid: ${state.isChallengeValid}\n'
                        'Reward Pot Valid: ${state.isRewardPotValid}\n'
                        'Participant Valid: ${state.isParticipantValid}\n'
                        'Is Submitting: ${state.isSubmitting}\n'
                        'Description: "${state.description}"\n'
                        'Category: ${state.category}\n'
                        'Frequency: ${state.frequency}\n'
                        'Duration: ${state.durationInDays} days',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStepIndicator(int step, String label) {
    final isActive = step == _currentStep;
    final isCompleted = step < _currentStep;

    return Expanded(
      child: Column(
        children: [
          Container(
            width: 24.w,
            height: 24.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive
                  ? Theme.of(context).primaryColor
                  : isCompleted
                      ? Colors.green
                      : Colors.grey[300],
            ),
            child: isCompleted
                ? Icon(Icons.check, size: 16.w, color: Colors.white)
                : Text(
                    '${step + 1}',
                    style: TextStyle(
                      color: isActive ? Colors.white : Colors.grey[600],
                      fontSize: 12.sp,
                    ),
                    textAlign: TextAlign.center,
                  ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              color: isActive
                  ? Theme.of(context).primaryColor
                  : isCompleted
                      ? Colors.green
                      : Colors.grey[600],
              fontSize: 12.sp,
            ),
          ),
        ],
      ),
    );
  }
} 