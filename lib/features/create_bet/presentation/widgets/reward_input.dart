import 'package:flutter/material.dart';
import '../../../../domain/bet/models/reward_category.dart' as rc;
import '../../data/create_bet_state.dart';

/// Form widget for entering reward details in bet creation
class RewardInput extends StatefulWidget {
  final CreateBetState state;
  final Function(CreateBetState) onStateChanged;

  const RewardInput({
    super.key,
    required this.state,
    required this.onStateChanged,
  });

  @override
  State<RewardInput> createState() => _RewardInputState();
}

class _RewardInputState extends State<RewardInput> {
  late TextEditingController _rewardController;

  @override
  void initState() {
    super.initState();
    _rewardController = TextEditingController(text: widget.state.initialRewardTitle);
  }

  @override
  void didUpdateWidget(RewardInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.initialRewardTitle != widget.state.initialRewardTitle) {
      _rewardController.text = widget.state.initialRewardTitle ?? '';
    }
  }

  @override
  void dispose() {
    _rewardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Category selector
          DropdownButtonFormField<rc.RewardCategory>(
            value: widget.state.initialRewardCategory,
            decoration: const InputDecoration(
              labelText: 'Reward Category',
              border: OutlineInputBorder(),
            ),
            items: rc.RewardCategory.values.map((category) {
              return DropdownMenuItem(
                value: category,
                child: Text(category.name.toUpperCase()),
              );
            }).toList(),
            onChanged: (category) {
              if (category != null) {
                widget.onStateChanged(widget.state.copyWith(initialRewardCategory: category));
              }
            },
          ),
          const SizedBox(height: 16),

          // Reward title input with randomize button
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _rewardController,
                  decoration: const InputDecoration(
                    labelText: 'Reward',
                    border: OutlineInputBorder(),
                    hintText: 'What\'s the reward?',
                  ),
                  maxLines: 2,
                  onChanged: (text) => widget.onStateChanged(
                    widget.state.copyWith(initialRewardTitle: text),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () async {
                  final newState = await widget.state.randomizeReward();
                  widget.onStateChanged(newState);
                },
                icon: const Icon(Icons.shuffle),
                tooltip: 'Randomize reward',
              ),
            ],
          ),
        ],
      ),
    );
  }
} 