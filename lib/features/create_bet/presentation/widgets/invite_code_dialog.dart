import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
                  'Share this code with someone to invite them to join your bet:',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          inviteCode,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                          semanticsLabel: 'Invite code: $inviteCode',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Tooltip(
                        message: 'Copy code to clipboard',
                        child: IconButton(
                          icon: const Icon(Icons.copy),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: inviteCode));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Code copied to clipboard'),
                                behavior: SnackBarBehavior.floating,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Tooltip(
                      message: 'Share invite code (coming soon)',
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // TODO: Implement share functionality
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Share functionality coming soon!'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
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
} 