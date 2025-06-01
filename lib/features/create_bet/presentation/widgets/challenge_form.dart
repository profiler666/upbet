import 'package:flutter/material.dart';
import '../../../../core/utils/validation.dart';
import '../../../../domain/bet/models/bet.dart' as bet_models;
import '../../../../domain/bet/models/bet_category.dart';
import '../../../../domain/bet/models/bet_frequency.dart';
import '../../data/create_bet_state.dart';

/// Form widget for entering challenge details in bet creation
class ChallengeForm extends StatelessWidget {
  final CreateBetState state;
  final void Function(CreateBetState) onStateChanged;

  const ChallengeForm({
    super.key,
    required this.state,
    required this.onStateChanged,
  });

  String? _validateChallengeText(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a challenge';
    }
    try {
      Validation.validateChallengeText(value);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  String? _validateDuration(int? value) {
    if (value == null) {
      return 'Please select a duration';
    }
    try {
      Validation.validateDuration(value);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What\'s your challenge?',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          TextFormField(
            maxLines: 3,
            initialValue: state.challengeText,
            decoration: InputDecoration(
              hintText: 'Describe your challenge...',
              border: const OutlineInputBorder(),
              errorText: state.validateChallengeText(),
            ),
            onChanged: (value) {
              onStateChanged(state.copyWith(challengeText: value));
            },
          ),
          const SizedBox(height: 24),
          Text(
            'Category',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (state.category == null && state.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Please select a category',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: BetCategory.values.map((category) {
              final isSelected = state.category == category;
              return FilterChip(
                label: Text(category.toString().split('.').last),
                selected: isSelected,
                onSelected: (selected) {
                  onStateChanged(state.copyWith(
                    category: selected ? category : null,
                  ));
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Text(
            'Frequency',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (state.frequency == null && state.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Please select a frequency',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: BetFrequency.values.map((frequency) {
              final isSelected = state.frequency == frequency;
              return FilterChip(
                label: Text(frequency.toString().split('.').last),
                selected: isSelected,
                onSelected: (selected) {
                  onStateChanged(state.copyWith(
                    frequency: selected ? frequency : null,
                  ));
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Text(
            'Duration (weeks)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (_validateDuration(state.durationInWeeks) != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                state.validateDuration()!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ),
          const SizedBox(height: 8),
          Slider(
            value: state.durationInWeeks?.toDouble() ?? 1,
            min: 1,
            max: 7,
            divisions: 6,
            label: '${state.durationInWeeks ?? 1} weeks',
            onChanged: (value) {
              onStateChanged(state.copyWith(
                durationInWeeks: value.toInt(),
              ));
            },
          ),
        ],
      ),
    );
  }
} 