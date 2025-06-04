import 'package:flutter/material.dart';
import '../../../../core/utils/validation.dart';
import '../../../../domain/bet/models/bet_category.dart';
import '../../../../domain/bet/models/bet_frequency.dart';
import '../../data/create_bet_state.dart';
import 'package:betpot/domain/bet/models/bet.dart' as bet_models;

/// Form widget for entering challenge details in bet creation
class ChallengeForm extends StatefulWidget {
  final CreateBetState state;
  final void Function(CreateBetState) onStateChanged;

  const ChallengeForm({
    super.key,
    required this.state,
    required this.onStateChanged,
  });

  @override
  State<ChallengeForm> createState() => _ChallengeFormState();
}

class _ChallengeFormState extends State<ChallengeForm> {
  late TextEditingController _challengeController;

  @override
  void initState() {
    super.initState();
    _challengeController = TextEditingController(text: widget.state.challengeText);
  }

  @override
  void dispose() {
    _challengeController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ChallengeForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.challengeText != oldWidget.state.challengeText) {
      _challengeController.text = widget.state.challengeText ?? '';
    }
  }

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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Category selector
          DropdownButtonFormField<bet_models.BetCategory>(
            value: widget.state.category,
            decoration: const InputDecoration(
              labelText: 'Category',
              border: OutlineInputBorder(),
            ),
            items: bet_models.BetCategory.values.map((category) {
              return DropdownMenuItem(
                value: category,
                child: Text(category.name.toUpperCase()),
              );
            }).toList(),
            onChanged: (category) {
              if (category != null) {
                widget.onStateChanged(widget.state.copyWith(category: category));
              }
            },
          ),
          const SizedBox(height: 16),

          // Challenge text input with randomize button
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _challengeController,
                  decoration: const InputDecoration(
                    labelText: 'Challenge',
                    border: OutlineInputBorder(),
                    hintText: 'What do you want to achieve?',
                  ),
                  maxLines: 2,
                  onChanged: (text) => widget.onStateChanged(
                    widget.state.copyWith(challengeText: text),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () async {
                  final newState = await widget.state.randomizeChallenge();
                  widget.onStateChanged(newState);
                },
                icon: const Icon(Icons.shuffle),
                tooltip: 'Randomize challenge',
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Frequency selector
          DropdownButtonFormField<bet_models.BetFrequency>(
            value: widget.state.frequency,
            decoration: const InputDecoration(
              labelText: 'Frequency',
              border: OutlineInputBorder(),
            ),
            items: bet_models.BetFrequency.values.map((frequency) {
              return DropdownMenuItem(
                value: frequency,
                child: Text(frequency.name.toUpperCase()),
              );
            }).toList(),
            onChanged: (frequency) {
              if (frequency != null) {
                widget.onStateChanged(widget.state.copyWith(frequency: frequency));
              }
            },
          ),
          const SizedBox(height: 16),

          // Duration selector
          DropdownButtonFormField<int>(
            value: widget.state.durationInWeeks,
            decoration: const InputDecoration(
              labelText: 'Duration',
              border: OutlineInputBorder(),
            ),
            items: List.generate(7, (index) => index + 1).map((weeks) {
              return DropdownMenuItem(
                value: weeks,
                child: Text('$weeks ${weeks == 1 ? 'Week' : 'Weeks'}'),
              );
            }).toList(),
            onChanged: (weeks) {
              if (weeks != null) {
                widget.onStateChanged(widget.state.copyWith(durationInWeeks: weeks));
              }
            },
          ),
          const SizedBox(height: 24),

          // Visibility toggle card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        widget.state.visibility == bet_models.BetVisibility.public
                            ? Icons.public
                            : Icons.lock,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.state.visibility == bet_models.BetVisibility.public
                                  ? 'Public Bet'
                                  : 'Private Bet',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            Text(
                              widget.state.visibility == bet_models.BetVisibility.public
                                  ? 'Anyone can discover this bet and add rewards to the pot'
                                  : 'Only you and invited participants can see this bet and add rewards',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: widget.state.visibility == bet_models.BetVisibility.public,
                        onChanged: (isPublic) {
                          widget.onStateChanged(
                            widget.state.copyWith(
                              visibility: isPublic
                                  ? bet_models.BetVisibility.public
                                  : bet_models.BetVisibility.private,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
} 