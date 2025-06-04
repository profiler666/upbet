import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/core/utils/error_handling.dart';
import 'package:betpot/features/join_bet/presentation/widgets/code_input.dart';
import 'package:betpot/features/join_bet/presentation/widgets/join_confirmation.dart';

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

  /// Validates the invite code and fetches bet details
  Future<void> _validateCode() async {
    if (_code.length < 15) return; // Minimum length for valid code

    setState(() {
      _isProcessing = true;
      _error = null;
      _fetchedBet = null; // Clear previous bet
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

      setState(() {
        _fetchedBet = bet;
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

  /// Handles the join bet confirmation
  Future<void> _handleJoinBet() async {
    if (_fetchedBet == null) return;

    setState(() {
      _isJoining = true;
      _error = null;
    });

    try {
      // Join bet using lifecycle service
      await widget.lifecycleService.joinBet(_fetchedBet!.id, widget.userId);
      
      if (!mounted) return;
      
      // Show success and pop back
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Successfully joined bet!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    } on AppError catch (e) {
      setState(() {
        _error = e.message;
        _isJoining = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to join bet';
        _isJoining = false;
      });
    }
  }

  /// Shows the join confirmation dialog
  void _showJoinConfirmation() {
    if (_fetchedBet == null) return;

    showDialog<void>(
      context: context,
      builder: (context) => JoinConfirmation(
        bet: _fetchedBet!,
        onConfirm: () {
          Navigator.of(context).pop();
          _handleJoinBet();
        },
        onCancel: () => Navigator.of(context).pop(),
        isJoining: _isJoining,
      ),
    );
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
                    // Clear error when user starts typing
                    if (_error != null) _error = null;
                    // Clear fetched bet when code changes
                    if (_fetchedBet != null) _fetchedBet = null;
                  });
                },
                onValidate: _validateCode,
                isProcessing: _isProcessing,
                errorText: _error,
              ),
              const SizedBox(height: 24),
              
              // Join button
              if (_fetchedBet != null)
                FilledButton(
                  onPressed: _isJoining ? null : _showJoinConfirmation,
                  child: _isJoining
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Join Bet'),
                ),
            ],
          ),
        ),
      ),
    );
  }
} 