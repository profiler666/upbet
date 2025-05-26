import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ContributionModal extends StatefulWidget {
  final String betId;
  final Map<String, dynamic> bet;

  const ContributionModal({
    super.key,
    required this.betId,
    required this.bet,
  });

  @override
  State<ContributionModal> createState() => _ContributionModalState();
}

class _ContributionModalState extends State<ContributionModal> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _giftController = TextEditingController();
  final _quantityController = TextEditingController();
  bool _isLoading = false;
  bool _isMonetary = true;

  @override
  void dispose() {
    _amountController.dispose();
    _giftController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _submitContribution() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final contribution = {
        'userId': user.uid,
        'timestamp': FieldValue.serverTimestamp(),
        'type': _isMonetary ? 'monetary' : 'nonMonetary',
        if (_isMonetary) 'value': double.parse(_amountController.text),
        if (!_isMonetary) 'value': _giftController.text,
        if (!_isMonetary) 'quantity': int.parse(_quantityController.text),
      };

      // Add contribution
      await FirebaseFirestore.instance
          .collection('bets')
          .doc(widget.betId)
          .collection('contributions')
          .add(contribution);

      // Update bet totals
      final updates = {
        'contributors': FieldValue.arrayUnion([user.uid]),
        if (_isMonetary)
          'totalPot': FieldValue.increment(double.parse(_amountController.text))
        else
          'giftCount': FieldValue.increment(int.parse(_quantityController.text)),
      };

      await FirebaseFirestore.instance
          .collection('bets')
          .doc(widget.betId)
          .update(updates);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Contribution added successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add contribution: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add Contribution',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: 24.h),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment<bool>(
                    value: true,
                    label: Text('Monetary'),
                    icon: Icon(Icons.attach_money),
                  ),
                  ButtonSegment<bool>(
                    value: false,
                    label: Text('Gift'),
                    icon: Icon(Icons.card_giftcard),
                  ),
                ],
                selected: {_isMonetary},
                onSelectionChanged: (Set<bool> selection) {
                  setState(() => _isMonetary = selection.first);
                },
              ),
              SizedBox(height: 24.h),
              if (_isMonetary) ...[
                TextFormField(
                  controller: _amountController,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: '\$',
                    hintText: 'Enter amount (0.25 - 100)',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter an amount';
                    }
                    final amount = double.tryParse(value);
                    if (amount == null) {
                      return 'Please enter a valid number';
                    }
                    if (amount < 0.25 || amount > 100) {
                      return 'Amount must be between \$0.25 and \$100';
                    }
                    return null;
                  },
                ),
              ] else ...[
                TextFormField(
                  controller: _giftController,
                  decoration: const InputDecoration(
                    labelText: 'Gift',
                    hintText: 'Enter gift description',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a gift description';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16.h),
                TextFormField(
                  controller: _quantityController,
                  decoration: const InputDecoration(
                    labelText: 'Quantity',
                    hintText: 'Enter quantity',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a quantity';
                    }
                    final quantity = int.tryParse(value);
                    if (quantity == null || quantity < 1) {
                      return 'Please enter a valid quantity';
                    }
                    return null;
                  },
                ),
              ],
              SizedBox(height: 24.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitContribution,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Add Contribution'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 