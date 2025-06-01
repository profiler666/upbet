import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/models/reward.dart';
import 'package:betpot/domain/bet/models/reward_category.dart' as rc;

/// A base card widget that provides common styling and behavior
class BetPotCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final double? elevation;
  final BorderRadius? borderRadius;

  const BetPotCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    this.elevation,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final card = Card(
      elevation: elevation ?? 2,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ?? BorderRadius.circular(12),
      ),
      color: backgroundColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius ?? BorderRadius.circular(12),
        child: Padding(
          padding: padding ?? const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );

    return card;
  }
}

/// A card header widget for consistent header styling
class BetPotCardHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;

  const BetPotCardHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.titleStyle,
    this.subtitleStyle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: titleStyle ?? theme.textTheme.titleMedium,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: subtitleStyle ?? theme.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 12),
          trailing!,
        ],
      ],
    );
  }
}

/// A card for displaying bet information
class BetCard extends StatelessWidget {
  final Bet bet;
  final VoidCallback? onTap;
  final Widget? trailing;

  const BetCard({
    super.key,
    required this.bet,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BetPotCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BetPotCardHeader(
            title: bet.challengeText,
            subtitle: '${bet.category.name} • ${bet.frequency.name}',
            leading: Icon(
              _getCategoryIcon(bet.category),
              color: theme.colorScheme.secondary,
            ),
            trailing: trailing,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.local_fire_department,
                size: 16,
                color: theme.colorScheme.error,
              ),
              const SizedBox(width: 4),
              Text(
                '${bet.streakCount} day streak',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(width: 16),
              Icon(
                Icons.card_giftcard,
                size: 16,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 4),
              Text(
                '${bet.rewardCount} rewards',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(BetCategory category) {
    switch (category) {
      case BetCategory.routine:
        return Icons.repeat;
      case BetCategory.nutrition:
        return Icons.restaurant;
      case BetCategory.wellness:
        return Icons.favorite;
      case BetCategory.finances:
        return Icons.attach_money;
      case BetCategory.creativity:
        return Icons.palette;
      default:
        return Icons.help_outline;
    }
  }
}

/// A card for displaying reward information
class RewardCard extends StatelessWidget {
  final Reward reward;
  final VoidCallback? onTap;
  final Widget? trailing;

  const RewardCard({
    super.key,
    required this.reward,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BetPotCard(
      onTap: onTap,
      child: BetPotCardHeader(
        title: reward.title,
        subtitle: reward.category.name,
        leading: Icon(
          _getCategoryIcon(reward.category),
          color: theme.colorScheme.secondary,
        ),
        trailing: trailing,
      ),
    );
  }

  IconData _getCategoryIcon(rc.RewardCategory category) {
    switch (category) {
      case rc.RewardCategory.selfCare:
        return Icons.spa;
      case rc.RewardCategory.adventure:
        return Icons.hiking;
      case rc.RewardCategory.experience:
        return Icons.explore;
      case rc.RewardCategory.lifestyle:
        return Icons.home;
      case rc.RewardCategory.celebration:
        return Icons.celebration;
      case rc.RewardCategory.cash:
        return Icons.attach_money;
      default:
        return Icons.help_outline;
    }
  }
} 