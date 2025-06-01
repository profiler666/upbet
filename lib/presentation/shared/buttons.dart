import 'package:flutter/material.dart';

/// A base button widget that provides common styling and behavior
class BetPotButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final bool isPrimary;
  final bool isFullWidth;
  final bool isLoading;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final double? width;

  const BetPotButton({
    Key? key,
    required this.onPressed,
    required this.child,
    this.isPrimary = true,
    this.isFullWidth = false,
    this.isLoading = false,
    this.padding,
    this.height,
    this.width,
  }) : super(key: key);

  /// Creates a primary button with filled background
  const BetPotButton.primary({
    Key? key,
    required VoidCallback? onPressed,
    required Widget child,
    bool isFullWidth = false,
    bool isLoading = false,
    EdgeInsetsGeometry? padding,
    double? height,
    double? width,
  }) : this(
          key: key,
          onPressed: onPressed,
          child: child,
          isPrimary: true,
          isFullWidth: isFullWidth,
          isLoading: isLoading,
          padding: padding,
          height: height,
          width: width,
        );

  /// Creates a secondary button with outlined style
  const BetPotButton.secondary({
    Key? key,
    required VoidCallback? onPressed,
    required Widget child,
    bool isFullWidth = false,
    bool isLoading = false,
    EdgeInsetsGeometry? padding,
    double? height,
    double? width,
  }) : this(
          key: key,
          onPressed: onPressed,
          child: child,
          isPrimary: false,
          isFullWidth: isFullWidth,
          isLoading: isLoading,
          padding: padding,
          height: height,
          width: width,
        );

  /// Creates a text button with no background
  const BetPotButton.text({
    Key? key,
    required VoidCallback? onPressed,
    required Widget child,
    bool isFullWidth = false,
    bool isLoading = false,
    EdgeInsetsGeometry? padding,
    double? height,
    double? width,
  }) : this(
          key: key,
          onPressed: onPressed,
          child: child,
          isPrimary: false,
          isFullWidth: isFullWidth,
          isLoading: isLoading,
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          height: height,
          width: width,
        );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttonStyle = isPrimary
        ? ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          )
        : OutlinedButton.styleFrom(
            foregroundColor: theme.colorScheme.primary,
            padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          );

    final button = isPrimary
        ? ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: buttonStyle,
            child: child,
          )
        : OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            style: buttonStyle,
            child: child,
          );

    if (isLoading) {
      return Stack(
        alignment: Alignment.center,
        children: [
          button,
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          ),
        ],
      );
    }

    if (isFullWidth) {
      return SizedBox(
        width: double.infinity,
        height: height,
        child: button,
      );
    }

    if (height != null || width != null) {
      return SizedBox(
        height: height,
        width: width,
        child: button,
      );
    }

    return button;
  }
} 