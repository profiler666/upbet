import 'package:flutter/material.dart';

class PlaceBetScreen extends StatefulWidget {
  const PlaceBetScreen({super.key});

  @override
  State<PlaceBetScreen> createState() => _PlaceBetScreenState();
}

class _PlaceBetScreenState extends State<PlaceBetScreen> {
  int _currentStep = 0;

  // Placeholder state for each step
  String? _challengeDescription;
  String? _category;
  String? _frequency;
  DateTime? _startDate;
  DateTime? _endDate;
  List<Map<String, dynamic>> _rewards = [];
  String? _participantType; // 'self' or 'friend'

  void _onStepContinue() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    } else {
      // TODO: Submit to Firestore
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Bet Created!'),
          content: const Text('Your bet has been submitted.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  void _onStepCancel() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Place a Bet')),
      body: Stepper(
        type: StepperType.vertical,
        currentStep: _currentStep,
        onStepContinue: _onStepContinue,
        onStepCancel: _onStepCancel,
        steps: [
          Step(
            title: const Text('Challenge'),
            content: ChallengeStep(
              description: _challengeDescription,
              category: _category,
              frequency: _frequency,
              startDate: _startDate,
              endDate: _endDate,
              onChanged: (desc, cat, freq, start, end) {
                setState(() {
                  _challengeDescription = desc;
                  _category = cat;
                  _frequency = freq;
                  _startDate = start;
                  _endDate = end;
                });
              },
            ),
            isActive: _currentStep == 0,
          ),
          Step(
            title: const Text('Reward Pot'),
            content: RewardPotStep(
              rewards: _rewards,
              onChanged: (rewards) => setState(() => _rewards = rewards),
            ),
            isActive: _currentStep == 1,
          ),
          Step(
            title: const Text('Participant'),
            content: ParticipantStep(
              participantType: _participantType,
              onChanged: (type) => setState(() => _participantType = type),
            ),
            isActive: _currentStep == 2,
          ),
        ],
      ),
    );
  }
}

// --- Step 1: Challenge ---
class ChallengeStep extends StatefulWidget {
  final String? description;
  final String? category;
  final String? frequency;
  final DateTime? startDate;
  final DateTime? endDate;
  final void Function(String?, String?, String?, DateTime?, DateTime?) onChanged;
  const ChallengeStep({super.key, this.description, this.category, this.frequency, this.startDate, this.endDate, required this.onChanged});

  @override
  State<ChallengeStep> createState() => _ChallengeStepState();
}

class _ChallengeStepState extends State<ChallengeStep> {
  final _formKey = GlobalKey<FormState>();
  late String? _description = widget.description;
  late String? _category = widget.category;
  late String? _frequency = widget.frequency;
  late DateTime? _startDate = widget.startDate;
  late DateTime? _endDate = widget.endDate;

  final List<String> _categories = [
    'Wellness', 'Productivity', 'Health', 'Learning', 'Fitness', 'Other'
  ];
  final List<String> _frequencies = [
    'Daily', 'Weekly', 'Monthly'
  ];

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
        widget.onChanged(_description, _category, _frequency, _startDate, _endDate);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            value: _category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
            onChanged: (val) {
              setState(() => _category = val);
              widget.onChanged(_description, _category, _frequency, _startDate, _endDate);
            },
            validator: (val) => val == null ? 'Please select a category' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: _description,
            decoration: const InputDecoration(labelText: 'Challenge Description'),
            onChanged: (val) {
              setState(() => _description = val);
              widget.onChanged(_description, _category, _frequency, _startDate, _endDate);
            },
            validator: (val) => (val == null || val.isEmpty) ? 'Please enter a description' : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _frequency,
            decoration: const InputDecoration(labelText: 'Frequency'),
            items: _frequencies.map((freq) => DropdownMenuItem(value: freq, child: Text(freq))).toList(),
            onChanged: (val) {
              setState(() => _frequency = val);
              widget.onChanged(_description, _category, _frequency, _startDate, _endDate);
            },
            validator: (val) => val == null ? 'Please select a frequency' : null,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _pickDate(isStart: true),
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Start Date'),
                    child: Text(_startDate == null ? 'Select' : _startDate!.toLocal().toString().split(' ')[0]),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InkWell(
                  onTap: () => _pickDate(isStart: false),
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'End Date'),
                    child: Text(_endDate == null ? 'Select' : _endDate!.toLocal().toString().split(' ')[0]),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- Step 2: Reward Pot ---
class RewardPotStep extends StatefulWidget {
  final List<Map<String, dynamic>> rewards;
  final void Function(List<Map<String, dynamic>>) onChanged;
  const RewardPotStep({super.key, required this.rewards, required this.onChanged});

  @override
  State<RewardPotStep> createState() => _RewardPotStepState();
}

class _RewardPotStepState extends State<RewardPotStep> {
  String _rewardType = 'monetary';
  final List<Map<String, dynamic>> _presetMonetary = [
    {'label': '\$1', 'value': 1.0},
    {'label': '\$5', 'value': 5.0},
    {'label': '\$10', 'value': 10.0},
  ];
  final List<Map<String, dynamic>> _presetNonMonetary = [
    {'label': '1 Donut', 'value': 'Donut'},
    {'label': '2 Plane Tickets', 'value': 'Plane Tickets'},
    {'label': '1 Surprise Gift', 'value': 'Surprise Gift'},
  ];

  // For custom reward
  final _customController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');

  List<Map<String, dynamic>> get _rewards => widget.rewards;

  void _addReward({dynamic value, bool isCustom = false}) {
    final quantity = int.tryParse(_quantityController.text) ?? 1;
    if (_rewardType == 'monetary' && value is double) {
      widget.onChanged([..._rewards, {
        'type': 'monetary',
        'value': value,
        'quantity': quantity,
      }]);
    } else if (_rewardType == 'nonMonetary' && value is String && value.isNotEmpty) {
      widget.onChanged([..._rewards, {
        'type': 'nonMonetary',
        'value': value,
        'quantity': quantity,
      }]);
    }
    _customController.clear();
    _quantityController.text = '1';
  }

  void _removeReward(int index) {
    final newList = List<Map<String, dynamic>>.from(_rewards);
    newList.removeAt(index);
    widget.onChanged(newList);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
        const SizedBox(height: 16),
        Text('Preset Rewards:', style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: (_rewardType == 'monetary' ? _presetMonetary : _presetNonMonetary)
              .map((preset) => ActionChip(
                    label: Text(preset['label'].toString()),
                    onPressed: () => _addReward(value: preset['value']),
                  ))
              .toList(),
        ),
        const SizedBox(height: 16),
        Text('Add Custom Reward:', style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _customController,
                decoration: InputDecoration(
                  labelText: _rewardType == 'monetary' ? 'Amount (\$)' : 'Reward',
                ),
                keyboardType: _rewardType == 'monetary' ? TextInputType.number : TextInputType.text,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 60,
              child: TextField(
                controller: _quantityController,
                decoration: const InputDecoration(labelText: 'Qty'),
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
        const SizedBox(height: 16),
        Text('Added Rewards:', style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (_rewards.isEmpty)
          const Text('No rewards added yet.'),
        ..._rewards.asMap().entries.map((entry) {
          final i = entry.key;
          final reward = entry.value;
          return ListTile(
            title: Text(reward['type'] == 'monetary'
                ? '\$${reward['value']} x${reward['quantity']}'
                : '${reward['value']} x${reward['quantity']}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _removeReward(i),
            ),
          );
        }),
      ],
    );
  }
}

// --- Step 3: Participant ---
class ParticipantStep extends StatefulWidget {
  final String? participantType;
  final void Function(String) onChanged;
  const ParticipantStep({super.key, this.participantType, required this.onChanged});

  @override
  State<ParticipantStep> createState() => _ParticipantStepState();
}

class _ParticipantStepState extends State<ParticipantStep> {
  late String _selected = widget.participantType ?? 'self';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RadioListTile<String>(
          value: 'self',
          groupValue: _selected,
          onChanged: (val) {
            setState(() => _selected = val!);
            widget.onChanged(_selected);
          },
          title: const Text('Bet on myself'),
        ),
        RadioListTile<String>(
          value: 'friend',
          groupValue: _selected,
          onChanged: (val) {
            setState(() => _selected = val!);
            widget.onChanged(_selected);
          },
          title: const Text('Invite a friend (coming soon)'),
        ),
        if (_selected == 'friend')
          Padding(
            padding: const EdgeInsets.only(left: 16.0, top: 8.0),
            child: Text('Inviting friends will be available in a future update.', style: TextStyle(color: Colors.grey[600])),
          ),
      ],
    );
  }
} 