import 'package:flutter/material.dart';
import 'dart:math';
import 'package:betpot/domain/bet/services/reward_service.dart';
import 'package:betpot/domain/user/repositories/user_repository.dart';
import 'package:betpot/features/view_progress/presentation/widgets/reward_list.dart';

/// A base dialog widget that provides common styling and behavior
class BetPotDialog extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? content;
  final List<Widget>? actions;
  final EdgeInsets? contentPadding;
  final EdgeInsets? actionsPadding;
  final EdgeInsets? titlePadding;
  final EdgeInsets? subtitlePadding;
  final EdgeInsets? insetPadding;
  final Color? backgroundColor;
  final double? elevation;
  final BorderRadius? borderRadius;

  const BetPotDialog({
    super.key,
    required this.title,
    this.subtitle,
    this.content,
    this.actions,
    this.contentPadding,
    this.actionsPadding,
    this.titlePadding,
    this.subtitlePadding,
    this.insetPadding,
    this.backgroundColor,
    this.elevation,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(title),
      titlePadding: titlePadding ?? const EdgeInsets.fromLTRB(24, 24, 24, 0),
      contentPadding: contentPadding ?? const EdgeInsets.fromLTRB(24, 20, 24, 24),
      actionsPadding: actionsPadding ?? const EdgeInsets.all(8),
      insetPadding: insetPadding ?? const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      backgroundColor: backgroundColor ?? theme.colorScheme.surface,
      elevation: elevation,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ?? BorderRadius.circular(28),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (subtitle != null) ...[
            Padding(
              padding: subtitlePadding ?? const EdgeInsets.only(top: 8),
              child: Text(
                subtitle!,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (content != null) content!,
        ],
      ),
      actions: actions,
    );
  }
}

/// A dialog for confirming an action
class ConfirmationDialog extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? content;
  final String? confirmLabel;
  final String? cancelLabel;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final EdgeInsets? contentPadding;
  final EdgeInsets? actionsPadding;
  final EdgeInsets? titlePadding;
  final EdgeInsets? subtitlePadding;
  final EdgeInsets? insetPadding;
  final Color? backgroundColor;
  final double? elevation;
  final BorderRadius? borderRadius;

  const ConfirmationDialog({
    super.key,
    required this.title,
    this.subtitle,
    this.content,
    this.confirmLabel,
    this.cancelLabel,
    this.onConfirm,
    this.onCancel,
    this.contentPadding,
    this.actionsPadding,
    this.titlePadding,
    this.subtitlePadding,
    this.insetPadding,
    this.backgroundColor,
    this.elevation,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BetPotDialog(
      title: title,
      subtitle: subtitle,
      content: content != null
          ? Text(
              content!,
              style: theme.textTheme.bodyMedium,
            )
          : null,
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onCancel?.call();
          },
          child: Text(cancelLabel ?? 'Cancel'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop();
            onConfirm?.call();
          },
          child: Text(confirmLabel ?? 'Confirm'),
        ),
      ],
      contentPadding: contentPadding,
      actionsPadding: actionsPadding,
      titlePadding: titlePadding,
      subtitlePadding: subtitlePadding,
      insetPadding: insetPadding,
      backgroundColor: backgroundColor,
      elevation: elevation,
      borderRadius: borderRadius,
    );
  }
}

/// A dialog for displaying an error
class ErrorDialog extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? content;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsets? contentPadding;
  final EdgeInsets? actionsPadding;
  final EdgeInsets? titlePadding;
  final EdgeInsets? subtitlePadding;
  final EdgeInsets? insetPadding;
  final Color? backgroundColor;
  final double? elevation;
  final BorderRadius? borderRadius;

  const ErrorDialog({
    super.key,
    required this.title,
    this.subtitle,
    this.content,
    this.actionLabel,
    this.onAction,
    this.contentPadding,
    this.actionsPadding,
    this.titlePadding,
    this.subtitlePadding,
    this.insetPadding,
    this.backgroundColor,
    this.elevation,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BetPotDialog(
      title: title,
      subtitle: subtitle,
      content: content != null
          ? Text(
              content!,
              style: theme.textTheme.bodyMedium,
            )
          : null,
      actions: [
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop();
            onAction?.call();
          },
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          ),
          child: Text(actionLabel ?? 'OK'),
        ),
      ],
      contentPadding: contentPadding,
      actionsPadding: actionsPadding,
      titlePadding: titlePadding,
      subtitlePadding: subtitlePadding,
      insetPadding: insetPadding,
      backgroundColor: backgroundColor,
      elevation: elevation,
      borderRadius: borderRadius,
    );
  }
}

/// A dialog for displaying a success message
class SuccessDialog extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? content;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsets? contentPadding;
  final EdgeInsets? actionsPadding;
  final EdgeInsets? titlePadding;
  final EdgeInsets? subtitlePadding;
  final EdgeInsets? insetPadding;
  final Color? backgroundColor;
  final double? elevation;
  final BorderRadius? borderRadius;

  const SuccessDialog({
    super.key,
    required this.title,
    this.subtitle,
    this.content,
    this.actionLabel,
    this.onAction,
    this.contentPadding,
    this.actionsPadding,
    this.titlePadding,
    this.subtitlePadding,
    this.insetPadding,
    this.backgroundColor,
    this.elevation,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BetPotDialog(
      title: title,
      subtitle: subtitle,
      content: content != null
          ? Text(
              content!,
              style: theme.textTheme.bodyMedium,
            )
          : null,
      actions: [
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop();
            onAction?.call();
          },
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
          ),
          child: Text(actionLabel ?? 'OK'),
        ),
      ],
      contentPadding: contentPadding,
      actionsPadding: actionsPadding,
      titlePadding: titlePadding,
      subtitlePadding: subtitlePadding,
      insetPadding: insetPadding,
      backgroundColor: backgroundColor,
      elevation: elevation,
      borderRadius: borderRadius,
    );
  }
}

/// Dialog shown when a user completes a bet
class CompletionDialog extends StatefulWidget {
  final String betTitle;
  final String betId;
  final RewardService rewardService;
  final UserRepository userRepository;
  final VoidCallback onDismiss;

  const CompletionDialog({
    super.key,
    required this.betTitle,
    required this.betId,
    required this.rewardService,
    required this.userRepository,
    required this.onDismiss,
  });

  @override
  State<CompletionDialog> createState() => _CompletionDialogState();
}

class _CompletionDialogState extends State<CompletionDialog>
    with TickerProviderStateMixin {
  late AnimationController _confettiController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controllers
    _confettiController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.elasticOut,
    ));
    
    // Start animations
    _fadeController.forward();
    _confettiController.repeat();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _showRewardList() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Icon(
                    Icons.card_giftcard,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Your Reward Pot',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            // Reward list
            Expanded(
              child: RewardList(
                betId: widget.betId,
                rewardService: widget.rewardService,
                userRepository: widget.userRepository,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Material(
            color: Colors.black54,
            child: Center(
              child: AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Container(
                      margin: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // Confetti overlay
                          Positioned.fill(
                            child: AnimatedBuilder(
                              animation: _confettiController,
                              builder: (context, child) {
                                return CustomPaint(
                                  painter: ConfettiPainter(
                                    animation: _confettiController,
                                  ),
                                );
                              },
                            ),
                          ),
                          
                          // Dialog content
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Close button
                                Align(
                                  alignment: Alignment.topRight,
                                  child: IconButton(
                                    onPressed: widget.onDismiss,
                                    icon: const Icon(Icons.close),
                                    style: IconButton.styleFrom(
                                      backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                    ),
                                  ),
                                ),
                                
                                const SizedBox(height: 16),
                                
                                // Celebration icon
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.celebration,
                                    size: 40,
                                    color: Colors.green,
                                  ),
                                ),
                                
                                const SizedBox(height: 24),
                                
                                // Congratulations text
                                Text(
                                  'Congratulations!',
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                
                                const SizedBox(height: 16),
                                
                                // Bet title
                                Text(
                                  'You completed:',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                
                                const SizedBox(height: 8),
                                
                                Text(
                                  widget.betTitle,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                
                                const SizedBox(height: 32),
                                
                                // Gift button
                                InkWell(
                                  onTap: _showRewardList,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.card_giftcard,
                                          color: theme.colorScheme.onPrimaryContainer,
                                          size: 24,
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          'View Your Rewards',
                                          style: theme.textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: theme.colorScheme.onPrimaryContainer,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                
                                const SizedBox(height: 24),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Custom painter for confetti animation
class ConfettiPainter extends CustomPainter {
  final Animation<double> animation;
  
  ConfettiPainter({required this.animation}) : super(repaint: animation);
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final random = Random(42); // Fixed seed for consistent animation
    
    for (int i = 0; i < 50; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final color = [
        Colors.red,
        Colors.blue,
        Colors.green,
        Colors.yellow,
        Colors.purple,
        Colors.orange,
        Colors.pink,
      ][random.nextInt(7)];
      
      paint.color = color.withOpacity(0.7);
      
      // Animate confetti falling
      final fallOffset = animation.value * 100;
      final swayOffset = sin(animation.value * 2 * pi + i) * 20;
      
      canvas.drawCircle(
        Offset(x + swayOffset, y + fallOffset),
        2 + random.nextDouble() * 3,
        paint,
      );
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
} 