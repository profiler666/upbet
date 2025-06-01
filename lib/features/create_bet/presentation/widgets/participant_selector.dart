import 'package:flutter/material.dart';
import 'package:betpot/features/create_bet/data/create_bet_state.dart';

/// Selection widget for choosing bet participants in bet creation
class ParticipantSelector extends StatelessWidget {
  final CreateBetState state;
  final void Function(CreateBetState) onStateChanged;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Who\'s participating?',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          // Self-bet option
          Card(
            child: ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Create for myself'),
              subtitle: const Text('Start a bet that you\'ll participate in'),
              selected: !state.isInvite,
              onTap: () {
                onStateChanged(state.copyWith(isInvite: false));
              },
            ),
          ),
          const SizedBox(height: 16),
          // Invite option
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_add),
              title: const Text('Create as invite'),
              subtitle: const Text('Create a bet that others can join using an invite code'),
              selected: state.isInvite,
              onTap: () {
                onStateChanged(state.copyWith(isInvite: true));
              },
            ),
          ),
          if (state.isInvite) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How it works:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '• Create a bet with an invite code\n'
                      '• Share the code with friends\n'
                      '• They can join using the code\n'
                      '• Code expires in 48 hours',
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