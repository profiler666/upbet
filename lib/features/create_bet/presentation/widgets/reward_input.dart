import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../domain/bet/models/reward_category.dart' as rc;
import '../../../../domain/bet/services/wishlist_service.dart';
import '../../data/create_bet_state.dart';

/// Form widget for entering reward details in bet creation
class RewardInput extends StatefulWidget {
  final CreateBetState state;
  final Function(CreateBetState) onStateChanged;
  final String userId;

  const RewardInput({
    super.key,
    required this.state,
    required this.onStateChanged,
    required this.userId,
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

  Future<void> _showWishlistSelection() async {
    final wishlistService = Provider.of<WishlistService>(context, listen: false);
    
    try {
      final items = await wishlistService.getUserWishlist(widget.userId, page: 0);
      
      if (!mounted) return;
      
      if (items.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your wishlist is empty. Add some rewards first!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      // Show a simple selection dialog
      final selectedItem = await showDialog<dynamic>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Select from Wishlist'),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return ListTile(
                  title: Text(item.title),
                  subtitle: Text(item.category.name.toUpperCase()),
                  onTap: () => Navigator.of(context).pop(item),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );

      if (selectedItem != null && mounted) {
        // Update the form with the selected wishlist item
        widget.onStateChanged(widget.state.copyWith(
          initialRewardTitle: selectedItem.title,
          initialRewardCategory: selectedItem.category,
        ));
        
        // Update the text controller
        _rewardController.text = selectedItem.title;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading wishlist: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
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

          // Wishlist button
          OutlinedButton.icon(
            onPressed: _showWishlistSelection,
            icon: const Icon(Icons.favorite),
            label: const Text('Select from Wishlist'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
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