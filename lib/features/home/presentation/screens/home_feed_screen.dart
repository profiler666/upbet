import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeFeedScreen extends StatelessWidget {
  const HomeFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> _mockBets = [
      {
        'challenge': '30 push-ups',
        'category': 'Wellness',
        'piggyBank': 47,
        'giftBox': 6,
        'creator': 'Alex',
      },
      {
        'challenge': 'Read 10 pages',
        'category': 'Productivity',
        'piggyBank': 12,
        'giftBox': 2,
        'creator': 'Sophia',
      },
      {
        'challenge': 'No sugar for a week',
        'category': 'Health',
        'piggyBank': 30,
        'giftBox': 4,
        'creator': 'Jordan',
      },
    ];
    
    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: _mockBets.length,
      itemBuilder: (context, index) {
        final bet = _mockBets[index];
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          margin: EdgeInsets.only(bottom: 16.h),
          elevation: 4,
          color: Theme.of(context).colorScheme.surface,
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      bet['challenge'],
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        bet['category'],
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Icon(Icons.savings, color: Theme.of(context).colorScheme.primary, size: 28),
                    SizedBox(width: 6.w),
                    Text('${bet['piggyBank']}', style: Theme.of(context).textTheme.bodyLarge),
                    SizedBox(width: 18.w),
                    Icon(Icons.card_giftcard, color: Theme.of(context).colorScheme.secondary, size: 28),
                    SizedBox(width: 6.w),
                    Text('${bet['giftBox']}', style: Theme.of(context).textTheme.bodyLarge),
                  ],
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () {},
                      child: const Text('Copy'),
                    ),
                    SizedBox(width: 12.w),
                    OutlinedButton(
                      onPressed: () {},
                      child: const Text('Contribute'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
} 