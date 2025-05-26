import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../providers/contribution_provider.dart';
import 'package:betpot/core/config/app_config.dart';

class ContributeScreen extends StatefulWidget {
  final String betPotId;
  final String challengeText;
  final String category;
  
  const ContributeScreen({
    super.key,
    required this.betPotId,
    required this.challengeText,
    required this.category,
  });

  @override
  State<ContributeScreen> createState() => _ContributeScreenState();
}

class _ContributeScreenState extends State<ContributeScreen> {
  String _rewardType = 'monetary';
  final _customController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  double? _monetaryValue;

  final List<Map<String, dynamic>> _presetMonetary = [
    {'label': '\$1', 'value': 1.0},
    {'label': '\$5', 'value': 5.0},
    {'label': '\$10', 'value': 10.0},
    {'label': '\$20', 'value': 20.0},
  ];

  final List<Map<String, dynamic>> _presetNonMonetary = [
    {'label': 'Coffee', 'value': 'Coffee'},
    {'label': 'Beer', 'value': 'Beer'},
    {'label': 'Movie', 'value': 'Movie'},
    {'label': 'Dinner', 'value': 'Dinner'},
  ];

  @override
  void dispose() {
    _customController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _submitContribution() async {
    if (_rewardType == 'monetary' && _monetaryValue == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or enter a monetary value')),
      );
      return;
    }

    if (_rewardType == 'nonMonetary' && _customController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a reward description')),
      );
      return;
    }

    final quantity = int.tryParse(_quantityController.text) ?? 1;
    if (quantity < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quantity must be at least 1')),
      );
      return;
    }

    final success = await context.read<ContributionProvider>().addContribution(
      betPotId: widget.betPotId,
      type: _rewardType,
      value: _rewardType == 'monetary' ? _monetaryValue! : _customController.text,
      quantity: quantity,
    );

    if (success && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Reward'),
      ),
      body: Consumer<ContributionProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(child: Text(provider.error!));
          }

          return SingleChildScrollView(
            padding: EdgeInsets.all(24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.challengeText, style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 4.h),
                Text(widget.category, style: Theme.of(context).textTheme.bodyLarge),
                SizedBox(height: 24.h),
                Text('Reward Type', style: Theme.of(context).textTheme.titleMedium),
                SizedBox(height: 8.h),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'monetary',
                      label: Text('Monetary'),
                      icon: Icon(Icons.attach_money),
                    ),
                    ButtonSegment(
                      value: 'nonMonetary',
                      label: Text('Non-Monetary'),
                      icon: Icon(Icons.card_giftcard),
                    ),
                  ],
                  selected: {_rewardType},
                  onSelectionChanged: (Set<String> selection) {
                    setState(() {
                      _rewardType = selection.first;
                      _monetaryValue = null;
                      _customController.clear();
                    });
                  },
                ),
                SizedBox(height: 24.h),
                if (_rewardType == 'monetary') ...[
                  Text('Amount', style: Theme.of(context).textTheme.titleMedium),
                  SizedBox(height: 8.h),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: _presetMonetary.map((preset) {
                      final isSelected = _monetaryValue == preset['value'];
                      return ChoiceChip(
                        label: Text(preset['label']),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _monetaryValue = selected ? preset['value'] : null;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 16.h),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Custom Amount',
                      prefixText: '\$',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      setState(() {
                        _monetaryValue = double.tryParse(value);
                      });
                    },
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Amount must be between \$${AppConfig.minMonetaryContribution} and \$${AppConfig.maxMonetaryContribution}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ] else ...[
                  Text('Reward', style: Theme.of(context).textTheme.titleMedium),
                  SizedBox(height: 8.h),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: _presetNonMonetary.map((preset) {
                      final isSelected = _customController.text == preset['value'];
                      return ChoiceChip(
                        label: Text(preset['label']),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _customController.text = selected ? preset['value'] : '';
                          });
                        },
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 16.h),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Custom Reward',
                    ),
                    controller: _customController,
                  ),
                  SizedBox(height: 16.h),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Quantity',
                    ),
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                  ),
                ],
                SizedBox(height: 32.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitContribution,
                    child: const Text('Add Reward'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
} 