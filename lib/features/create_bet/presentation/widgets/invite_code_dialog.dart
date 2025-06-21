import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/utils/web_invitation_service.dart';

class InviteCodeDialog extends StatelessWidget {
  final String inviteCode;
  final VoidCallback onDismiss;

  const InviteCodeDialog({
    super.key,
    required this.inviteCode,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final inviteUrl = WebInvitationService.generateInviteUrl(inviteCode);
    
    return WillPopScope(
      onWillPop: () async => false, // Prevent back button from dismissing
      child: Dialog(
        insetPadding: EdgeInsets.zero,  // Remove default padding
        child: Container(
          width: double.infinity,  // Make dialog full width
          margin: const EdgeInsets.symmetric(horizontal: 16),  // Add some margin on the sides
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.celebration,
                  size: 48,
                  color: Colors.amber,
                  semanticLabel: 'Celebration icon',
                ),
                const SizedBox(height: 16),
                Text(
                  'Bet Created!',
                  style: Theme.of(context).textTheme.titleLarge,
                  semanticsLabel: 'Bet Created Successfully',
                ),
                const SizedBox(height: 8),
                Text(
                  'Share this code or link with someone to invite them to join your bet:',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                
                // Invite Code Section
                _buildSection(
                  context,
                  title: 'Invite Code',
                  subtitle: 'Share this code directly',
                  content: inviteCode,
                  icon: Icons.code,
                  onCopy: () => _copyToClipboard(context, inviteCode, 'Code'),
                ),
                
                const SizedBox(height: 16),
                
                // Web Link Section
                _buildSection(
                  context,
                  title: 'Invitation Link',
                  subtitle: 'Share this link for a better experience',
                  content: inviteUrl,
                  icon: Icons.link,
                  onCopy: () => _copyToClipboard(context, inviteUrl, 'Link'),
                ),
                
                const SizedBox(height: 24),
                
                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Tooltip(
                      message: 'Share invitation link',
                      child: OutlinedButton.icon(
                        onPressed: () => _shareInvitation(context, inviteUrl),
                        icon: const Icon(Icons.share),
                        label: const Text('Share'),
                      ),
                    ),
                    Tooltip(
                      message: 'Close dialog and go to track screen',
                      child: FilledButton.icon(
                        onPressed: onDismiss,
                        icon: const Icon(Icons.check),
                        label: const Text('Done'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String content,
    required IconData icon,
    required VoidCallback onCopy,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SelectableText(
                    content,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontFamily: 'monospace',
                      letterSpacing: 0.5,
                    ),
                    semanticsLabel: '$title: $content',
                  ),
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: 'Copy $title to clipboard',
                  child: IconButton(
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: onCopy,
                    style: IconButton.styleFrom(
                      padding: const EdgeInsets.all(4),
                      minimumSize: const Size(32, 32),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _copyToClipboard(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied to clipboard'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _shareInvitation(BuildContext context, String inviteUrl) {
    Share.share(
      'Join my BetPot challenge! 🎯\n\n$inviteUrl\n\nDownload BetPot: https://betpot.app',
      subject: 'Join my BetPot challenge!',
    );
  }
} 