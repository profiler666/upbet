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
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Let\'s Go!',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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

/// Preview card showing bet details before joining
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
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bet challenge
            Text(
              bet.challengeText,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            
            // Bet details
            Row(
              children: [
                _DetailChip(
                  icon: Icons.calendar_today,
                  label: '${bet.durationInWeeks} weeks',
                ),
                const SizedBox(width: 8),
                _DetailChip(
                  icon: Icons.people,
                  label: bet.participantId != null ? '2 participants' : '1 participant',
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Reward preview
            if (reward != null) ...[
              const Divider(),
              const SizedBox(height: 12),
              Text(
                'Reward:',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _getCategoryIcon(reward!.category),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      reward!.title,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _getCategoryIcon(rc.RewardCategory category) {
    IconData iconData;
    Color iconColor;
    
    switch (category) {
      case rc.RewardCategory.selfCare:
        iconData = Icons.spa;
        iconColor = const Color(0xFFE91E63);
        break;
      case rc.RewardCategory.adventure:
        iconData = Icons.explore;
        iconColor = const Color(0xFF2196F3);
        break;
      case rc.RewardCategory.experience:
        iconData = Icons.star;
        iconColor = const Color(0xFFFF9800);
        break;
      case rc.RewardCategory.lifestyle:
        iconData = Icons.home;
        iconColor = const Color(0xFF4CAF50);
        break;
      case rc.RewardCategory.celebration:
        iconData = Icons.celebration;
        iconColor = const Color(0xFF9C27B0);
        break;
      case rc.RewardCategory.cash:
        iconData = Icons.attach_money;
        iconColor = const Color(0xFF4CAF50);
        break;
    }
    
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(iconData, color: iconColor, size: 20),
    );
  }
}

/// Chip widget for displaying bet details
class _DetailChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DetailChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
} 