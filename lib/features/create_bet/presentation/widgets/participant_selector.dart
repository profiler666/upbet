import 'package:flutter/material.dart';
import 'package:betpot/features/create_bet/data/create_bet_state.dart';
import 'package:betpot/domain/bet/models/bet.dart' as bet_models;

/// Selection widget for choosing bet participants in bet creation
class ParticipantSelector extends StatelessWidget {
  final CreateBetState state;
  final Function(CreateBetState) onStateChanged;

  const ParticipantSelector({
    super.key,
    required this.state,
    required this.onStateChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Main bet type card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title with info tooltip
                  Row(
                    children: [
                      Text(
                        'Who is this challenge for?',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(width: 8),
                      Tooltip(
                        message: 'Choose whether this is a personal challenge or one you want to invite others to join',
                        child: Icon(
                          Icons.info_outline,
                          size: 20,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Personal bet option
                  _BetTypeOption(
                    title: 'Personal Challenge',
                    subtitle: 'Create a challenge for yourself',
                    icon: Icons.person,
                    isSelected: state.isSelfBet,
                    onTap: () => onStateChanged(state.copyWith(isSelfBet: true)),
                  ),
                  const SizedBox(height: 8),

                  // Invite bet option
                  _BetTypeOption(
                    title: 'Challenge Someone',
                    subtitle: 'Create a challenge and invite someone to join',
                    icon: Icons.person_add,
                    isSelected: !state.isSelfBet,
                    onTap: () => onStateChanged(state.copyWith(isSelfBet: false)),
                  ),
                ],
              ),
            ),
          ),

          // Info card (shown for invite bets)
          if (!state.isSelfBet) ...[
            const SizedBox(height: 16),
            Card(
              color: Theme.of(context).colorScheme.surfaceVariant,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'How it works',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'When you create this bet:\n'
                      '• An invite code will be generated\n'
                      '• The code expires in 48 hours\n'
                      '• Share it with friends to let them join\n'
                      '• ${state.visibility == bet_models.BetVisibility.public ? "Anyone can discover this bet and add rewards to the pot, but only invited participants can join" : "Only you and the participant can see this bet and add rewards"}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A selectable option for bet type choice
class _BetTypeOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _BetTypeOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline.withOpacity(0.5),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurface,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurface,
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
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: Theme.of(context).colorScheme.primary,
              ),
          ],
        ),
      ),
    );
  }
} 