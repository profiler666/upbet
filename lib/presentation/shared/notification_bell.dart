import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/notification/data/notification_state.dart';
import '../../domain/notification/models/notification.dart';
import '../../domain/notification/providers/notification_provider.dart';
import '../../domain/bet/services/karma_service.dart';

/// Notification bell widget for the app bar
class NotificationBell extends StatelessWidget {
  final String userId;

  const NotificationBell({
    super.key,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationProvider>(
      builder: (context, provider, child) {
        final state = provider.state;
        
        return Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => _showNotificationDrawer(context, state, provider, userId),
              tooltip: 'Notifications',
            ),
            if (state.unreadCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.error,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    state.unreadCount > 99 ? '99+' : state.unreadCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _showNotificationDrawer(BuildContext context, NotificationState state, NotificationProvider provider, String userId) {
    // Mark notifications as read when drawer is opened
    provider.markNotificationsAsRead();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _NotificationDrawer(
        onDismiss: (notificationId) async {
          try {
            await provider.dismissNotification(notificationId);
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to dismiss notification: $e')),
              );
            }
          }
        },
        userId: userId,
        notificationProvider: provider,
      ),
    );
  }
}

/// Notification drawer widget
class _NotificationDrawer extends StatelessWidget {
  final Function(String) onDismiss;
  final String userId;
  final NotificationProvider notificationProvider;

  const _NotificationDrawer({
    required this.onDismiss,
    required this.userId,
    required this.notificationProvider,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Consumer<NotificationProvider>(
      builder: (context, provider, child) {
        // Use the provider instance passed to the drawer
        final notifications = notificationProvider.state.notifications;
        
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Handle
                  Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.outline.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.notifications_outlined,
                          size: 24,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Notifications',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () => Navigator.of(context).pop(),
                          tooltip: 'Close',
                          style: IconButton.styleFrom(
                            foregroundColor: theme.colorScheme.onSurfaceVariant,
                            padding: const EdgeInsets.all(8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Divider
                  Divider(
                    height: 1,
                    color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  ),
                  
                  // Notifications list
                  Expanded(
                    child: notifications.isEmpty
                        ? _EmptyState()
                        : ListView.separated(
                            controller: scrollController,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: notifications.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 1),
                            itemBuilder: (context, index) {
                              final notification = notifications[index];
                              return _NotificationTile(
                                notification: notification,
                                onDismiss: onDismiss,
                                userId: userId,
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// Empty state widget
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_none_outlined,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'All caught up!',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'No new notifications',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

/// Individual notification tile
class _NotificationTile extends StatefulWidget {
  final AppNotification notification;
  final Function(String) onDismiss;
  final String userId;

  const _NotificationTile({
    required this.notification,
    required this.onDismiss,
    required this.userId,
  });

  @override
  State<_NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends State<_NotificationTile> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isRead = widget.notification.status == NotificationStatus.read;
    
    return Dismissible(
      key: Key(widget.notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: theme.colorScheme.error,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(
          Icons.delete_outline,
          color: Colors.white,
          size: 24,
        ),
      ),
      onDismissed: (direction) {
        widget.onDismiss(widget.notification.id);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: isRead 
              ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                // Icon
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isRead 
                        ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)
                        : _getNotificationColor(widget.notification.type).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getNotificationIcon(widget.notification.type),
                    color: isRead 
                        ? theme.colorScheme.onSurfaceVariant
                        : _getNotificationColor(widget.notification.type),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                
                // Title and time
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.notification.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: isRead ? FontWeight.normal : FontWeight.w600,
                          color: isRead 
                              ? theme.colorScheme.onSurfaceVariant
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatTime(widget.notification.createdAt),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Dismiss button
                _isProcessing
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : IconButton(
                        icon: Icon(
                          widget.notification.requiresConfirmation 
                              ? (widget.notification.type == NotificationType.rewardToFulfill 
                                  ? Icons.task_alt 
                                  : Icons.check_circle)
                              : Icons.close,
                          size: 16,
                        ),
                        onPressed: () async {
                          if (widget.notification.requiresConfirmation) {
                            _handleConfirmation(context, widget.notification);
                          } else {
                            // Handle regular dismiss - no loading state needed since provider handles optimistic updates
                            try {
                              await widget.onDismiss(widget.notification.id);
                              // Success feedback is handled by the provider's optimistic updates
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Failed to dismiss notification: $e'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          }
                        },
                        style: IconButton.styleFrom(
                          foregroundColor: widget.notification.requiresConfirmation
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                          padding: const EdgeInsets.all(4),
                          minimumSize: const Size(24, 24),
                        ),
                        tooltip: widget.notification.requiresConfirmation 
                            ? (widget.notification.type == NotificationType.rewardToFulfill 
                                ? 'Mark as fulfilled'
                                : 'Confirm receipt')
                            : 'Dismiss notification',
                      ),
              ],
            ),
            
            // Body text
            if (widget.notification.body.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                widget.notification.body,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isRead 
                      ? theme.colorScheme.onSurfaceVariant
                      : theme.colorScheme.onSurface,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.checkInReminder:
        return Colors.orange;
      case NotificationType.rewardAdded:
        return Colors.green;
      case NotificationType.rewardToFulfill:
        return Colors.blue;
      case NotificationType.rewardFulfilled:
        return Colors.purple;
      case NotificationType.karmaEarned:
        return Colors.green;
    }
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.checkInReminder:
        return Icons.access_time;
      case NotificationType.rewardAdded:
        return Icons.card_giftcard;
      case NotificationType.rewardToFulfill:
        return Icons.task_alt;
      case NotificationType.rewardFulfilled:
        return Icons.check_circle;
      case NotificationType.karmaEarned:
        return Icons.star;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${(difference.inDays / 7).floor()}w ago';
    }
  }

  void _handleConfirmation(BuildContext context, AppNotification notification) async {
    final karmaService = Provider.of<KarmaService>(context, listen: false);
    final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
    final fulfillmentId = notification.fulfillmentId;
    
    if (fulfillmentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Missing fulfillment ID.')),
      );
      return;
    }
    
    setState(() => _isProcessing = true);
    
    try {
      // Show loading state
      _showLoadingDialog(context);
      
      // Handle different notification types
      if (notification.type == NotificationType.rewardToFulfill) {
        // This is for the rewarder to mark the reward as fulfilled
        await karmaService.markRewardAsFulfilled(fulfillmentId, widget.userId);
        
        if (context.mounted) {
          Navigator.of(context).pop(); // Close loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Reward "${notification.body.split('"')[1]}" marked as fulfilled!'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
          await notificationProvider.dismissNotification(notification.id);
          await notificationProvider.refresh();
        }
      } else if (notification.type == NotificationType.rewardFulfilled) {
        // This is for the rewarded user to confirm receipt
        await karmaService.confirmRewardReceived(fulfillmentId, widget.userId);
        
        if (context.mounted) {
          Navigator.of(context).pop(); // Close loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Reward "${notification.body.split('"')[1]}" confirmed!'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
          await notificationProvider.dismissNotification(notification.id);
          await notificationProvider.refresh();
        }
      } else {
        // Unknown notification type
        if (context.mounted) {
          Navigator.of(context).pop(); // Close loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unknown notification type.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to process notification: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  void _showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Processing...'),
              ],
            ),
          ),
        ),
      ),
    );
  }
} 