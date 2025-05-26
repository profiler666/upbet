import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:betpot/shared/models/reward_contribution.dart';
import '../providers/contribution_provider.dart';

class ContributionSummary extends StatelessWidget {
  final String betPotId;
  final VoidCallback? onContribute;

  const ContributionSummary({
    super.key,
    required this.betPotId,
    this.onContribute,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ContributionProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.error != null) {
          return Center(child: Text(provider.error!));
        }

        return FutureBuilder<List<RewardContribution>>(
          future: provider.getContributionsForBet(betPotId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final contributions = snapshot.data ?? [];
            if (contributions.isEmpty) {
              return _EmptySummary(onContribute: onContribute);
            }

            final monetaryTotal = contributions
                .where((c) => c.type == 'monetary')
                .fold<double>(0, (sum, c) => sum + (c.value as double) * c.quantity);

            final nonMonetaryCount = contributions
                .where((c) => c.type == 'nonMonetary')
                .fold<int>(0, (sum, c) => sum + c.quantity);

            return Card(
              margin: EdgeInsets.all(8.w),
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Rewards',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (onContribute != null)
                          TextButton.icon(
                            onPressed: onContribute,
                            icon: const Icon(Icons.add),
                            label: const Text('Add Reward'),
                          ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryItem(
                            icon: Icons.attach_money,
                            label: 'Monetary',
                            value: '\$${monetaryTotal.toStringAsFixed(2)}',
                            color: Colors.green,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: _SummaryItem(
                            icon: Icons.card_giftcard,
                            label: 'Non-Monetary',
                            value: '$nonMonetaryCount items',
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    if (contributions.isNotEmpty) ...[
                      SizedBox(height: 16.h),
                      Text(
                        'Latest Rewards',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: 8.h),
                      ...contributions
                          .take(3)
                          .map((c) => _LatestContribution(contribution: c))
                          .toList(),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _EmptySummary extends StatelessWidget {
  final VoidCallback? onContribute;

  const _EmptySummary({this.onContribute});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(8.w),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            Text(
              'No rewards yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 8.h),
            Text(
              'Be the first to add a reward!',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (onContribute != null) ...[
              SizedBox(height: 16.h),
              ElevatedButton.icon(
                onPressed: onContribute,
                icon: const Icon(Icons.add),
                label: const Text('Add Reward'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _SummaryItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32.w),
        SizedBox(height: 8.h),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}

class _LatestContribution extends StatelessWidget {
  final RewardContribution contribution;

  const _LatestContribution({required this.contribution});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Icon(
            contribution.type == 'monetary' ? Icons.attach_money : Icons.card_giftcard,
            color: contribution.type == 'monetary' ? Colors.green : Colors.blue,
            size: 20.w,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              contribution.type == 'monetary' 
                  ? '\$${(contribution.value as double).toStringAsFixed(2)}'
                  : contribution.value.toString(),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          if (contribution.quantity > 1)
            Chip(
              label: Text('x${contribution.quantity}'),
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
              padding: EdgeInsets.zero,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
        ],
      ),
    );
  }
} 