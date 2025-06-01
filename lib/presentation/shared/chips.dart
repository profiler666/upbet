import 'package:flutter/material.dart';

/// A base chip widget that provides common styling and behavior
class BetPotChip extends StatelessWidget {
  final String label;
  final VoidCallback? onDeleted;
  final Color? backgroundColor;
  final Color? labelColor;
  final Color? deleteIconColor;
  final Widget? avatar;
  final EdgeInsetsGeometry? padding;
  final double? elevation;
  final BorderRadius? borderRadius;

  const BetPotChip({
    super.key,
    required this.label,
    this.onDeleted,
    this.backgroundColor,
    this.labelColor,
    this.deleteIconColor,
    this.avatar,
    this.padding,
    this.elevation,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Chip(
      label: Text(
        label,
        style: TextStyle(
          color: labelColor ?? theme.colorScheme.onSecondaryContainer,
        ),
      ),
      onDeleted: onDeleted,
      backgroundColor: backgroundColor ?? theme.colorScheme.secondaryContainer,
      deleteIconColor: deleteIconColor ?? theme.colorScheme.onSecondaryContainer,
      avatar: avatar,
      padding: padding,
      elevation: elevation,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ?? BorderRadius.circular(8),
      ),
    );
  }
}

/// A chip for displaying a category
class CategoryChip extends StatelessWidget {
  final String label;
  final VoidCallback? onDeleted;
  final Color? backgroundColor;
  final Color? labelColor;
  final Color? deleteIconColor;
  final EdgeInsetsGeometry? padding;
  final double? elevation;
  final BorderRadius? borderRadius;

  const CategoryChip({
    super.key,
    required this.label,
    this.onDeleted,
    this.backgroundColor,
    this.labelColor,
    this.deleteIconColor,
    this.padding,
    this.elevation,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BetPotChip(
      label: label,
      onDeleted: onDeleted,
      backgroundColor: backgroundColor ?? theme.colorScheme.tertiaryContainer,
      labelColor: labelColor ?? theme.colorScheme.onTertiaryContainer,
      deleteIconColor: deleteIconColor ?? theme.colorScheme.onTertiaryContainer,
      padding: padding,
      elevation: elevation,
      borderRadius: borderRadius,
    );
  }
}

/// A chip for displaying a tag
class TagChip extends StatelessWidget {
  final String label;
  final VoidCallback? onDeleted;
  final Color? backgroundColor;
  final Color? labelColor;
  final Color? deleteIconColor;
  final EdgeInsetsGeometry? padding;
  final double? elevation;
  final BorderRadius? borderRadius;

  const TagChip({
    super.key,
    required this.label,
    this.onDeleted,
    this.backgroundColor,
    this.labelColor,
    this.deleteIconColor,
    this.padding,
    this.elevation,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BetPotChip(
      label: label,
      onDeleted: onDeleted,
      backgroundColor: backgroundColor ?? theme.colorScheme.primaryContainer,
      labelColor: labelColor ?? theme.colorScheme.onPrimaryContainer,
      deleteIconColor: deleteIconColor ?? theme.colorScheme.onPrimaryContainer,
      padding: padding,
      elevation: elevation,
      borderRadius: borderRadius,
    );
  }
}

/// A chip for displaying a status
class StatusChip extends StatelessWidget {
  final String label;
  final VoidCallback? onDeleted;
  final Color? backgroundColor;
  final Color? labelColor;
  final Color? deleteIconColor;
  final EdgeInsetsGeometry? padding;
  final double? elevation;
  final BorderRadius? borderRadius;

  const StatusChip({
    super.key,
    required this.label,
    this.onDeleted,
    this.backgroundColor,
    this.labelColor,
    this.deleteIconColor,
    this.padding,
    this.elevation,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BetPotChip(
      label: label,
      onDeleted: onDeleted,
      backgroundColor: backgroundColor ?? theme.colorScheme.errorContainer,
      labelColor: labelColor ?? theme.colorScheme.onErrorContainer,
      deleteIconColor: deleteIconColor ?? theme.colorScheme.onErrorContainer,
      padding: padding,
      elevation: elevation,
      borderRadius: borderRadius,
    );
  }
} 