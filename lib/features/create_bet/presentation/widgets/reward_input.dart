import 'package:flutter/material.dart';
import '../../../../core/utils/validation.dart';
import '../../../../domain/bet/models/reward_category.dart' as rc;
import '../../data/create_bet_state.dart';

/// Form widget for entering reward details in bet creation
class RewardInput extends StatelessWidget {
  final CreateBetState state;
  final void Function(CreateBetState) onStateChanged;

  const RewardInput({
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
            'What\'s your reward?',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          TextFormField(
            initialValue: state.initialRewardTitle,
            decoration: InputDecoration(
              labelText: 'Reward Title',
              hintText: 'What will you get when you complete the challenge?',
              border: const OutlineInputBorder(),
              errorText: state.validateRewardTitle(),
            ),
            onChanged: (value) {
              onStateChanged(state.copyWith(initialRewardTitle: value));
            },
          ),
          const SizedBox(height: 24),
          TextFormField(
            initialValue: state.initialRewardDescription,
            decoration: const InputDecoration(
              labelText: 'Description (Optional)',
              hintText: 'Add more details about your reward...',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
            onChanged: (value) {
              onStateChanged(state.copyWith(initialRewardDescription: value));
            },
          ),
          const SizedBox(height: 24),
          Text(
            'Category',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (state.initialRewardCategory == null && state.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Please select a reward category',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: rc.RewardCategory.values.map((category) {
              final isSelected = state.initialRewardCategory == category;
              return FilterChip(
                label: Text(category.name),
                selected: isSelected,
                onSelected: (selected) {
                  onStateChanged(state.copyWith(
                    initialRewardCategory: selected ? category : null,
                  ));
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
} 