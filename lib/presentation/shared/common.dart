import 'package:flutter/material.dart';

/// A loading indicator widget with optional message
class LoadingIndicator extends StatelessWidget {
  final String? message;
  final double size;
  final Color? color;

  const LoadingIndicator({
    super.key,
    this.message,
    this.size = 24.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: color ?? theme.colorScheme.primary,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// A section header widget with title and optional action
class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? action;
  final TextStyle? titleStyle;
  final EdgeInsets? padding;

  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.titleStyle,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: titleStyle ?? theme.textTheme.titleMedium,
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// An avatar widget with optional badge
class BetPotAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? initials;
  final double size;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Widget? badge;

  const BetPotAvatar({
    super.key,
    this.imageUrl,
    this.initials,
    this.size = 40.0,
    this.backgroundColor,
    this.foregroundColor,
    this.badge,
  }) : assert(imageUrl != null || initials != null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avatar = CircleAvatar(
      radius: size / 2,
      backgroundColor: backgroundColor ?? theme.colorScheme.primaryContainer,
      foregroundColor: foregroundColor ?? theme.colorScheme.onPrimaryContainer,
      backgroundImage: imageUrl != null ? NetworkImage(imageUrl!) : null,
      child: imageUrl == null && initials != null
          ? Text(
              initials!,
              style: theme.textTheme.titleMedium?.copyWith(
                color: foregroundColor ?? theme.colorScheme.onPrimaryContainer,
              ),
            )
          : null,
    );

    if (badge == null) return avatar;

    return Stack(
      children: [
        avatar,
        Positioned(
          right: 0,
          bottom: 0,
          child: badge!,
        ),
      ],
    );
  }
}

/// A badge widget for displaying small status indicators
class BetPotBadge extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double size;
  final EdgeInsets? padding;

  const BetPotBadge({
    super.key,
    required this.child,
    this.backgroundColor,
    this.foregroundColor,
    this.size = 16.0,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: size,
      height: size,
      padding: padding ?? const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.colorScheme.error,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: DefaultTextStyle(
          style: TextStyle(
            color: foregroundColor ?? theme.colorScheme.onError,
            fontSize: size * 0.5,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A progress bar widget with optional label
class BetPotProgressBar extends StatelessWidget {
  final double progress;
  final String? label;
  final Color? backgroundColor;
  final Color? progressColor;
  final double height;
  final BorderRadius? borderRadius;

  const BetPotProgressBar({
    super.key,
    required this.progress,
    this.label,
    this.backgroundColor,
    this.progressColor,
    this.height = 8.0,
    this.borderRadius,
  }) : assert(progress >= 0.0 && progress <= 1.0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: borderRadius ?? BorderRadius.circular(height / 2),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: backgroundColor ?? theme.colorScheme.surfaceVariant,
            valueColor: AlwaysStoppedAnimation<Color>(
              progressColor ?? theme.colorScheme.primary,
            ),
            minHeight: height,
          ),
        ),
        if (label != null) ...[
          const SizedBox(height: 4),
          Text(
            label!,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
} 