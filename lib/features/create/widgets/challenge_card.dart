import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../shared/constants/bet_constants.dart';

/// A card widget for entering challenge details in the bet creation flow
class ChallengeCard extends StatefulWidget {
  /// Callback when challenge details are updated
  final Function({
    required String category,
    required String description,
    required String frequency,
    required int durationInDays,
    required bool isValid,
  }) onChallengeUpdated;

  /// Optional initial values for copying an existing bet
  final String? initialCategory;
  final String? initialDescription;
  final String? initialFrequency;
  final int? initialDurationInDays;

  const ChallengeCard({
    super.key,
    required this.onChallengeUpdated,
    this.initialCategory,
    this.initialDescription,
    this.initialFrequency,
    this.initialDurationInDays,
  });

  @override
  State<ChallengeCard> createState() => _ChallengeCardState();
}

class _ChallengeCardState extends State<ChallengeCard> {
  late final TextEditingController _descriptionController;
  late BetCategory _selectedCategory;
  late BetFrequency _selectedFrequency;
  late int _durationInDays;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(text: widget.initialDescription);
    _selectedCategory = BetCategory.all.firstWhere(
      (c) => c.name == (widget.initialCategory ?? BetCategory.all.first.name),
    );
    _selectedFrequency = BetFrequency.all.firstWhere(
      (f) => f.name == (widget.initialFrequency ?? BetFrequency.all.first.name),
    );
    _durationInDays = widget.initialDurationInDays ?? 28;
    _validateAndNotify();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _validateAndNotify() {
    final description = _descriptionController.text.trim();
    String? error;

    if (description.isEmpty) {
      error = 'Please enter a challenge description';
    } else if (description.length < 5) {
      error = 'Description must be at least 5 characters';
    } else if (_durationInDays < 1) {
      error = 'Bet duration must be at least 1 day';
    } else if (_durationInDays > 365) {
      error = 'Bet duration cannot exceed 1 year';
    }

    setState(() => _errorMessage = error);

    widget.onChallengeUpdated(
      category: _selectedCategory.name,
      description: description,
      frequency: _selectedFrequency.name,
      durationInDays: _durationInDays,
      isValid: error == null,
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
              Text(
                'Challenge Details',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: 16.h),
              // Category dropdown
              DropdownButtonFormField<BetCategory>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: BetCategory.all.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category.name),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedCategory = value;
                      _validateAndNotify();
                    });
                  }
                },
              ),
              SizedBox(height: 16.h),
              // Description field
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                  hintText: 'What is your challenge?',
                ),
                maxLines: 3,
                onChanged: (_) => _validateAndNotify(),
              ),
              SizedBox(height: 16.h),
              // Frequency dropdown
              DropdownButtonFormField<BetFrequency>(
                value: _selectedFrequency,
                decoration: const InputDecoration(
                  labelText: 'Frequency',
                  border: OutlineInputBorder(),
                ),
                items: BetFrequency.all.map((frequency) {
                  return DropdownMenuItem(
                    value: frequency,
                    child: Text(frequency.name),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedFrequency = value;
                      _validateAndNotify();
                    });
                  }
                },
              ),
              SizedBox(height: 16.h),
              // Duration selection
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: _durationInDays.toString(),
                      decoration: const InputDecoration(
                        labelText: 'Duration',
                        border: OutlineInputBorder(),
                        suffixText: 'days',
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        final days = int.tryParse(value);
                        if (days != null && days > 0) {
                          setState(() {
                            _durationInDays = days;
                            _validateAndNotify();
                          });
                        }
                      },
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: TextFormField(
                      initialValue: (_durationInDays / 7).toStringAsFixed(1),
                      decoration: const InputDecoration(
                        labelText: 'Duration',
                        border: OutlineInputBorder(),
                        suffixText: 'weeks',
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        final weeks = double.tryParse(value);
                        if (weeks != null && weeks > 0) {
                          setState(() {
                            _durationInDays = (weeks * 7).round();
                            _validateAndNotify();
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              if (_errorMessage != null) ...[
                SizedBox(height: 8.h),
                Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
} 