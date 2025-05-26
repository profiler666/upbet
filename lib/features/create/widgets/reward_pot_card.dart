import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../shared/constants/bet_constants.dart';
import '../../../shared/models/reward_contribution.dart';

/// A card widget for configuring the reward pot in the bet creation flow
class RewardPotCard extends StatefulWidget {
  /// Callback when reward pot is updated
  final Function({
    required List<RewardContribution> contributions,
    required bool isValid,
  }) onRewardPotUpdated;

  /// Optional initial contributions for copying an existing bet
  final List<RewardContribution>? initialContributions;

  const RewardPotCard({
    super.key,
    required this.onRewardPotUpdated,
    this.initialContributions,
  });

  @override
  State<RewardPotCard> createState() => _RewardPotCardState();
}

class _RewardPotCardState extends State<RewardPotCard> {
  late List<RewardContribution> _contributions;
  final _monetaryController = TextEditingController();
  final _nonMonetaryController = TextEditingController();
  final _quantityController = TextEditingController();
  String? _errorMessage;
  PresetReward? _selectedPreset;

  @override
  void initState() {
    super.initState();
    _contributions = widget.initialContributions ?? [];
    _validateAndNotify();
  }

  @override
  void dispose() {
    _monetaryController.dispose();
    _nonMonetaryController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _validateAndNotify() {
    String? error;

    if (_contributions.isEmpty) {
      error = 'Add at least one reward to the pot';
    }

    setState(() => _errorMessage = error);

    widget.onRewardPotUpdated(
      contributions: _contributions,
      isValid: error == null,
    );
  }

  void _addMonetaryContribution() {
    final value = double.tryParse(_monetaryController.text);
    if (value == null || value < RewardPotConstants.minMonetaryContribution || value > RewardPotConstants.maxMonetaryContribution) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Monetary contribution must be between \$${RewardPotConstants.minMonetaryContribution} and \$${RewardPotConstants.maxMonetaryContribution}',
          ),
        ),
      );
      return;
    }

    setState(() {
      _contributions.add(
        RewardContribution.monetary(
          betPotId: '', // Will be set when bet is created
          userId: '', // Will be set when bet is created
          value: value,
        ),
      );
      _monetaryController.clear();
      _validateAndNotify();
    });
  }

  void _addNonMonetaryContribution() {
    final description = _nonMonetaryController.text.trim();
    final quantity = int.tryParse(_quantityController.text) ?? 1;
    
    if (description.isEmpty && _selectedPreset == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a reward description or select a preset')),
      );
      return;
    }

    setState(() {
      _contributions.add(
        RewardContribution.nonMonetary(
          betPotId: '', // Will be set when bet is created
          userId: '', // Will be set when bet is created
          value: _selectedPreset?.name ?? description,
          quantity: quantity,
        ),
      );
      _nonMonetaryController.clear();
      _quantityController.clear();
      _selectedPreset = null;
      _validateAndNotify();
    });
  }

  void _removeContribution(int index) {
    setState(() {
      _contributions.removeAt(index);
      _validateAndNotify();
    });
  }

  void _showPresetRewards() {
    showModalBottomSheet(
      context: context,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Text(
                'Select a Preset Reward',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: PresetReward.all.length,
                itemBuilder: (context, index) {
                  final preset = PresetReward.all[index];
                  return ListTile(
                    leading: Icon(preset.icon),
                    title: Text(preset.name),
                    subtitle: Text(preset.category),
                    onTap: () {
                      setState(() {
                        _selectedPreset = preset;
                        _nonMonetaryController.text = preset.name;
                      });
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Reward Pot',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (_errorMessage != null)
                    Text(
                      _errorMessage!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _monetaryController,
                      decoration: InputDecoration(
                        labelText: 'Monetary (\$)',
                        hintText: '${RewardPotConstants.minMonetaryContribution} - ${RewardPotConstants.maxMonetaryContribution}',
                        border: OutlineInputBorder(),
                        prefixText: '\$',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  ElevatedButton(
                    onPressed: _addMonetaryContribution,
                    child: const Text('Add'),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nonMonetaryController,
                      decoration: InputDecoration(
                        labelText: 'Non-Monetary',
                        hintText: _selectedPreset?.name ?? 'e.g., coffee, movie night',
                        border: OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.card_giftcard),
                          onPressed: _showPresetRewards,
                          tooltip: 'Select preset reward',
                        ),
                      ),
                      readOnly: _selectedPreset != null,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  SizedBox(
                    width: 80.w,
                    child: TextField(
                      controller: _quantityController,
                      decoration: InputDecoration(
                        labelText: 'Qty',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  ElevatedButton(
                    onPressed: _addNonMonetaryContribution,
                    child: const Text('Add'),
                  ),
                ],
              ),
              if (_contributions.isNotEmpty) ...[
                SizedBox(height: 16.h),
                const Divider(),
                SizedBox(height: 8.h),
                Text(
                  'Current Rewards',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: 8.h),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _contributions.length,
                  itemBuilder: (context, index) {
                    final contribution = _contributions[index];
                    return ListTile(
                      leading: Icon(
                        contribution.type == 'monetary'
                            ? Icons.attach_money
                            : Icons.card_giftcard,
                      ),
                      title: Text(
                        contribution.type == 'monetary'
                            ? '\$${contribution.value}'
                            : contribution.value.toString(),
                      ),
                      subtitle: contribution.quantity > 1
                          ? Text('Quantity: ${contribution.quantity}')
                          : null,
                      trailing: IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => _removeContribution(index),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
} 