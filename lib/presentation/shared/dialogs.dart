import 'package:flutter/material.dart';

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