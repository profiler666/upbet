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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Simple segmented control for bet type
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: _BetTypeSegment(
                  title: 'Personal',
                  icon: Icons.person_outline,
                  isSelected: state.isSelfBet,
                  onTap: () => onStateChanged(state.copyWith(isSelfBet: true)),
                ),
              ),
              Expanded(
                child: _BetTypeSegment(
                  title: 'Invite',
                  icon: Icons.person_add_outlined,
                  isSelected: !state.isSelfBet,
                  onTap: () => onStateChanged(state.copyWith(isSelfBet: false)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A segment in the bet type selector
class _BetTypeSegment extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _BetTypeSegment({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? Theme.of(context).colorScheme.primaryContainer
          : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected
                    ? Theme.of(context).colorScheme.onPrimaryContainer
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: isSelected
                      ? Theme.of(context).colorScheme.onPrimaryContainer
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 