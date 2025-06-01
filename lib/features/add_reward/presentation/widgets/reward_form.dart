import 'package:flutter/material.dart';
import 'package:betpot/core/utils/validation.dart';
import 'package:betpot/domain/bet/models/reward.dart';
import 'package:betpot/domain/bet/models/reward_category.dart' as category;

/// A form for adding a reward to a bet
class RewardForm extends StatefulWidget {
  /// The ID of the bet this reward belongs to
  final String betId;

  /// The ID of the user creating the reward
  final String userId;

  /// Callback when a reward is added
  final void Function(Reward) onRewardAdded;

  /// Create a new instance of RewardForm
  const RewardForm({
    super.key,
    required this.betId,
    required this.userId,
    required this.onRewardAdded,
  });

  @override
  State<RewardForm> createState() => _RewardFormState();
}

class _RewardFormState extends State<RewardForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  category.RewardCategory _category = category.RewardCategory.selfCare;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final reward = Reward(
        id: '', // Will be set by Firestore
        betId: widget.betId,
        userId: widget.userId,
        title: _titleController.text,
        description: _descriptionController.text,
        category: _category,
        createdAt: DateTime.now(),
      );
      widget.onRewardAdded(reward);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Reward Title',
              hintText: 'What will they win?',
            ),
            validator: Validation.validateRewardTitle,
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Description',
              hintText: 'Describe the reward in detail...',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Description is required';
              }
              if (value.length > 500) {
                return 'Description cannot exceed 500 characters';
              }
              return null;
            },
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<category.RewardCategory>(
            value: _category,
            decoration: const InputDecoration(
              labelText: 'Category',
            ),
            items: category.RewardCategory.values.map((cat) {
              return DropdownMenuItem(
                value: cat,
                child: Text(cat.name),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _category = value);
              }
            },
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _submit,
            child: const Text('Add Reward'),
          ),
        ],
      ),
    );
  }
} 