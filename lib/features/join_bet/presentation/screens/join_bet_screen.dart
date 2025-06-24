import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/models/reward.dart';
import 'package:betpot/domain/bet/models/reward_category.dart' as rc;
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/core/utils/error_handling.dart';
import 'package:betpot/features/join_bet/presentation/widgets/code_input.dart';

/// Screen for joining a bet using an invite code
class JoinBetScreen extends StatefulWidget {
  /// The bet lifecycle service
  final BetLifecycleService lifecycleService;
  
  /// The ID of the current user
  final String userId;

  const JoinBetScreen({
    super.key,
    required this.lifecycleService,
    required this.userId,
  });

  @override
  State<JoinBetScreen> createState() => _JoinBetScreenState();
}

class _JoinBetScreenState extends State<JoinBetScreen> {
  String _code = '';
  bool _isProcessing = false;
  bool _isJoining = false;
  String? _error;
  Bet? _fetchedBet;
  Reward? _fetchedReward;

  /// Validates the invite code and fetches bet details
  Future<void> _validateCode() async {
    if (_code.isEmpty) return;

    setState(() {
      _isProcessing = true;
      _error = null;
      _fetchedBet = null;
      _fetchedReward = null;
    });

    try {
      // Get bet by code
      final bet = await widget.lifecycleService.getBetByInviteCode(_code);
      if (bet == null) {
        setState(() {
          _error = 'Bet not found or invite code expired';
          _isProcessing = false;
        });
        return;
      }

      // Get the initial reward details
      final rewards = await widget.lifecycleService.repository.getRewards(bet.id).first;
      final initialReward = rewards.isNotEmpty ? rewards.first : null;

      setState(() {
        _fetchedBet = bet;
        _fetchedReward = initialReward;
        _isProcessing = false;
      });
    } on AppError catch (e) {
      setState(() {
        _error = e.message;
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to validate code';
        _isProcessing = false;
      });
    }
  }

  /// Handles the join bet action
  Future<void> _handleJoinBet() async {
    if (_fetchedBet == null) return;

    setState(() {
      _isJoining = true;
      _error = null;
    });

    try {
      print('🔄 Starting to join bet with code: $_code');
      
      // Join bet using invite code
      final joinedBet = await widget.lifecycleService.joinBet(_code, widget.userId);
      
      print('✅ Successfully joined bet: ${joinedBet.id}');
      
      if (!mounted) {
        print('⚠️ Widget not mounted after join, skipping navigation');
        return;
      }
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Successfully joined bet!'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.green,
        ),
      );
      
      print('🔄 Navigating to track tab after successful join');
      
      // Navigate to track tab where the joined bet will be visible
      context.go('/track');
      
    } on AppError catch (e) {
      print('❌ AppError during join: ${e.message}');
      setState(() {
        _error = e.message;
        _isJoining = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.message}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e, stackTrace) {
      print('❌ Unexpected error during join: $e');
      print('Stack trace: $stackTrace');
      setState(() {
        _error = 'Failed to join bet: $e';
        _isJoining = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unexpected error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      // Ensure joining state is reset
      if (mounted) {
        setState(() {
          _isJoining = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Code input
              CodeInput(
                value: _code,
                onChanged: (code) {
                  setState(() {
                    _code = code;
                    if (_error != null) _error = null;
                    if (_fetchedBet != null) {
                      _fetchedBet = null;
                      _fetchedReward = null;
                    }
                  });
                },
                onValidate: _validateCode,
                isProcessing: _isProcessing,
                errorText: _error,
              ),
              const SizedBox(height: 24),
              
              // Preview card
              if (_fetchedBet != null) ...[
                _BetPreviewCard(
                  bet: _fetchedBet!,
                  reward: _fetchedReward,
                ),
                const SizedBox(height: 24),
                
                // Let's go button
                FilledButton(
                  onPressed: _isJoining ? null : _handleJoinBet,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isJoining
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Let\'s go',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A widget that displays a challenge detail with an icon, label, and value
class _ChallengeDetail extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ChallengeDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Text(
          '$label: ',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// A card widget that displays a preview of a bet and its reward
class _BetPreviewCard extends StatelessWidget {
  final Bet bet;
  final Reward? reward;

  const _BetPreviewCard({
    required this.bet,
    this.reward,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Challenge section
          Row(
            children: [
              Icon(
                Icons.emoji_events,
                color: theme.colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Challenge',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            bet.challengeText,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          
          // Challenge details
          Row(
            children: [
              _ChallengeDetail(
                icon: Icons.calendar_today,
                label: 'Frequency',
                value: _capitalize(bet.frequency.toString().split('.').last),
              ),
              const SizedBox(width: 16),
              _ChallengeDetail(
                icon: Icons.timer,
                label: 'Duration',
                value: '${bet.durationInWeeks} week${bet.durationInWeeks == 1 ? '' : 's'}',
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Reward section
          Row(
            children: [
              Icon(
                Icons.card_giftcard,
                color: theme.colorScheme.secondary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Reward',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (reward != null) ...[
            Text(
              reward!.title,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            _RewardCategoryTag(category: reward!.category),
          ] else ...[
            Text(
              'Mystery Reward',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A widget that displays a reward category as a colored tag
class _RewardCategoryTag extends StatelessWidget {
  final rc.RewardCategory category;

  const _RewardCategoryTag({required this.category});

  Color _getCategoryColor(rc.RewardCategory category) {
    switch (category) {
      case rc.RewardCategory.selfCare:
        return const Color(0xFF4FC3F7); // Primary blue
      case rc.RewardCategory.adventure:
        return const Color(0xFF43A047); // Success green
      case rc.RewardCategory.experience:
        return const Color(0xFF8E24AA); // Joker purple
      case rc.RewardCategory.lifestyle:
        return const Color(0xFFFF7043); // Accent orange
      case rc.RewardCategory.celebration:
        return const Color(0xFFFFD600); // Secondary gold
      case rc.RewardCategory.cash:
        return const Color(0xFFE53935); // Danger red
    }
  }

  String _getCategoryLabel(rc.RewardCategory category) {
    switch (category) {
      case rc.RewardCategory.selfCare:
        return 'Self Care';
      case rc.RewardCategory.adventure:
        return 'Adventure';
      case rc.RewardCategory.experience:
        return 'Experience';
      case rc.RewardCategory.lifestyle:
        return 'Lifestyle';
      case rc.RewardCategory.celebration:
        return 'Celebration';
      case rc.RewardCategory.cash:
        return 'Cash';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: _getCategoryColor(category),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        _getCategoryLabel(category),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

String _capitalize(String input) {
  if (input.isEmpty) return input;
  return input[0].toUpperCase() + input.substring(1);
} 