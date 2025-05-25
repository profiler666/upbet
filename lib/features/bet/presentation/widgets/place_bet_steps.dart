import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// --- Step 1: Challenge ---
class ChallengeStepScreen extends StatefulWidget {
  final String? initialDescription;
  final String? initialCategory;
  final void Function(String description, String category) onNext;
  const ChallengeStepScreen({super.key, this.initialDescription, this.initialCategory, required this.onNext});

  @override
  State<ChallengeStepScreen> createState() => _ChallengeStepScreenState();
}

class _ChallengeStepScreenState extends State<ChallengeStepScreen> {
  late TextEditingController _descController;
  String? _selectedCategory;
  final categories = [
    'Wellness', 'Productivity', 'Health', 'Learning', 'Fitness', 'Other'
  ];

  @override
  void initState() {
    super.initState();
    _descController = TextEditingController(text: widget.initialDescription);
    _selectedCategory = widget.initialCategory;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 16.h),
          Text('Challenge', style: Theme.of(context).textTheme.headlineSmall),
          SizedBox(height: 12.h),
          TextField(
            controller: _descController,
            style: Theme.of(context).textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: 'e.g., 30 push-ups',
            ),
          ),
          SizedBox(height: 24.h),
          Text('Category', style: Theme.of(context).textTheme.headlineSmall),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 10.w,
            children: categories.map((cat) => ChoiceChip(
              label: Text(cat),
              selected: _selectedCategory == cat,
              onSelected: (selected) {
                setState(() => _selectedCategory = cat);
              },
            )).toList(),
          ),
          SizedBox(height: 32.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (_descController.text.isNotEmpty && _selectedCategory != null) {
                  widget.onNext(_descController.text.trim(), _selectedCategory!);
                }
              },
              child: const Text('Next'),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Step 2: Frequency & Dates ---
class FrequencyStepScreen extends StatefulWidget {
  final String? initialFrequency;
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;
  final void Function(String frequency, DateTime start, DateTime end) onNext;
  final VoidCallback onBack;
  const FrequencyStepScreen({super.key, this.initialFrequency, this.initialStartDate, this.initialEndDate, required this.onNext, required this.onBack});

  @override
  State<FrequencyStepScreen> createState() => _FrequencyStepScreenState();
}

class _FrequencyStepScreenState extends State<FrequencyStepScreen> {
  String? _frequency;
  DateTime? _startDate;
  DateTime? _endDate;
  final List<String> _frequencies = ['Every Minute', 'Daily', 'Weekly', 'Monthly'];

  @override
  void initState() {
    super.initState();
    _frequency = widget.initialFrequency;
    _startDate = widget.initialStartDate ?? DateTime.now();
    _endDate = widget.initialEndDate ?? DateTime.now().add(const Duration(days: 28));
  }

  void _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initial = isStart ? (_startDate ?? now) : (_endDate ?? now.add(const Duration(days: 28)));
    final first = isStart ? now : (_startDate ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = _startDate!.add(const Duration(days: 28));
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: widget.onBack,
          ),
          SizedBox(height: 8.h),
          Text('Frequency', style: Theme.of(context).textTheme.headlineSmall),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 10.w,
            children: _frequencies.map((freq) => ChoiceChip(
              label: Text(freq),
              selected: _frequency == freq,
              onSelected: (selected) {
                setState(() => _frequency = freq);
              },
            )).toList(),
          ),
          SizedBox(height: 24.h),
          Text('Dates', style: Theme.of(context).textTheme.headlineSmall),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _pickDate(isStart: true),
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Start'),
                    child: Text(_startDate == null ? 'Select' : _startDate!.toLocal().toString().split(' ')[0]),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InkWell(
                  onTap: () => _pickDate(isStart: false),
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'End'),
                    child: Text(_endDate == null ? 'Select' : _endDate!.toLocal().toString().split(' ')[0]),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 32.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (_frequency != null && _startDate != null && _endDate != null) {
                  widget.onNext(_frequency!, _startDate!, _endDate!);
                }
              },
              child: const Text('Next'),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Step 3: Reward Pot ---
class RewardPotStepScreen extends StatefulWidget {
  final List<Map<String, dynamic>> initialRewards;
  final void Function(List<Map<String, dynamic>> rewards) onNext;
  final VoidCallback onBack;
  const RewardPotStepScreen({super.key, required this.initialRewards, required this.onNext, required this.onBack});

  @override
  State<RewardPotStepScreen> createState() => _RewardPotStepScreenState();
}

class _RewardPotStepScreenState extends State<RewardPotStepScreen> {
  List<Map<String, dynamic>> _rewards = [];
  String _rewardType = 'nonMonetary';
  final List<Map<String, dynamic>> _presetMonetary = [
    {'label': '41', 'value': 1.0},
    {'label': '45', 'value': 5.0},
    {'label': '410', 'value': 10.0},
  ];
  final List<Map<String, dynamic>> _presetNonMonetary = [
    {'label': '1 Donut', 'value': 'Donut'},
    {'label': '2 Plane Tickets', 'value': 'Plane Tickets'},
    {'label': '1 Surprise Gift', 'value': 'Surprise Gift'},
  ];
  final _customController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');

  @override
  void initState() {
    super.initState();
    // Pre-select 1 Donut if no rewards
    if (widget.initialRewards.isEmpty) {
      _rewards = [
        {'type': 'nonMonetary', 'value': 'Donut', 'quantity': 1},
      ];
    } else {
      _rewards = List<Map<String, dynamic>>.from(widget.initialRewards);
    }
  }

  void _addReward({dynamic value, bool isCustom = false}) {
    final quantity = int.tryParse(_quantityController.text) ?? 1;
    if (_rewardType == 'monetary' && value is double) {
      setState(() {
        _rewards.add({'type': 'monetary', 'value': value, 'quantity': quantity});
      });
    } else if (_rewardType == 'nonMonetary' && value is String && value.isNotEmpty) {
      setState(() {
        _rewards.add({'type': 'nonMonetary', 'value': value, 'quantity': quantity});
      });
    }
    _customController.clear();
    _quantityController.text = '1';
  }

  void _removeReward(int index) {
    setState(() {
      _rewards.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: widget.onBack,
          ),
          SizedBox(height: 8.h),
          Text('Rewards', style: Theme.of(context).textTheme.headlineSmall),
          SizedBox(height: 8.h),
          Row(
            children: [
              ChoiceChip(
                label: const Text('Monetary'),
                selected: _rewardType == 'monetary',
                onSelected: (selected) => setState(() => _rewardType = 'monetary'),
              ),
              const SizedBox(width: 12),
              ChoiceChip(
                label: const Text('Non-monetary'),
                selected: _rewardType == 'nonMonetary',
                onSelected: (selected) => setState(() => _rewardType = 'nonMonetary'),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text('Selected:', style: Theme.of(context).textTheme.labelLarge),
          SizedBox(height: 4.h),
          Wrap(
            spacing: 8.w,
            children: _rewards.asMap().entries.map((entry) {
              final i = entry.key;
              final reward = entry.value;
              return Chip(
                label: Text(reward['type'] == 'monetary'
                    ? '4${reward['value']} x${reward['quantity']}'
                    : '${reward['value']} x${reward['quantity']}'),
                onDeleted: () => _removeReward(i),
              );
            }).toList(),
          ),
          SizedBox(height: 16.h),
          Text('Add:', style: Theme.of(context).textTheme.labelLarge),
          SizedBox(height: 4.h),
          Wrap(
            spacing: 8.w,
            children: (_rewardType == 'monetary' ? _presetMonetary : _presetNonMonetary)
                .map((preset) => ActionChip(
                      label: Text(preset['label'].toString()),
                      onPressed: () => _addReward(value: preset['value']),
                    ))
                .toList(),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customController,
                  decoration: InputDecoration(
                    hintText: _rewardType == 'monetary' ? 'Amount (425-100)' : 'Reward',
                  ),
                  keyboardType: _rewardType == 'monetary' ? TextInputType.number : TextInputType.text,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 60,
                child: TextField(
                  controller: _quantityController,
                  decoration: const InputDecoration(hintText: 'Qty'),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  if (_rewardType == 'monetary') {
                    final val = double.tryParse(_customController.text);
                    if (val != null) _addReward(value: val, isCustom: true);
                  } else {
                    final val = _customController.text.trim();
                    if (val.isNotEmpty) _addReward(value: val, isCustom: true);
                  }
                },
                child: const Text('Add'),
              ),
            ],
          ),
          SizedBox(height: 32.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _rewards.isNotEmpty ? () => widget.onNext(_rewards) : null,
              child: const Text('Next'),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Step 4: Participant ---
class ParticipantStepScreen extends StatefulWidget {
  final String? initialType;
  final void Function(String type) onNext;
  final VoidCallback onBack;
  const ParticipantStepScreen({super.key, this.initialType, required this.onNext, required this.onBack});

  @override
  State<ParticipantStepScreen> createState() => _ParticipantStepScreenState();
}

class _ParticipantStepScreenState extends State<ParticipantStepScreen> {
  late String _selected = widget.initialType ?? 'self';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: widget.onBack,
          ),
          SizedBox(height: 8.h),
          Text('Participant', style: Theme.of(context).textTheme.headlineSmall),
          SizedBox(height: 8.h),
          RadioListTile<String>(
            value: 'self',
            groupValue: _selected,
            onChanged: (val) {
              setState(() => _selected = val!);
            },
            title: const Text('Me'),
          ),
          RadioListTile<String>(
            value: 'friend',
            groupValue: _selected,
            onChanged: (val) {
              setState(() => _selected = val!);
            },
            title: const Text('A Friend (coming soon)'),
          ),
          if (_selected == 'friend')
            Padding(
              padding: const EdgeInsets.only(left: 16.0, top: 8.0),
              child: Text("Inviting friends will be available in a future update.", style: TextStyle(color: Colors.grey[600])),
            ),
          SizedBox(height: 32.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => widget.onNext(_selected),
              child: const Text('Finish'),
            ),
          ),
        ],
      ),
    );
  }
} 