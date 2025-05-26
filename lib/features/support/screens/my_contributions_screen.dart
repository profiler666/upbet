import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:betpot/shared/models/reward_contribution.dart';
import '../providers/contribution_provider.dart';
import 'package:timeago/timeago.dart' as timeago;

class MyContributionsScreen extends StatelessWidget {
  const MyContributionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please sign in to view your rewards'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Rewards'),
      ),
      body: Consumer<ContributionProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(child: Text(provider.error!));
          }

          return FutureBuilder<Map<String, List<RewardContribution>>>(
            future: provider.getContributionsByUser(userId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              final contributionsByBet = snapshot.data ?? {};
              if (contributionsByBet.isEmpty) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.card_giftcard_outlined,
                          size: 64.w,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'No rewards yet',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Start adding rewards to bets to see them here!',
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                itemCount: contributionsByBet.length,
                itemBuilder: (context, index) {
                  final betId = contributionsByBet.keys.elementAt(index);
                  final contributions = contributionsByBet[betId]!;
                  
                  final monetaryTotal = contributions
                      .where((c) => c.type == 'monetary')
                      .fold<double>(0, (sum, c) => sum + (c.value as double) * c.quantity);

                  final nonMonetaryCount = contributions
                      .where((c) => c.type == 'nonMonetary')
                      .fold<int>(0, (sum, c) => sum + c.quantity);

                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
                    child: ExpansionTile(
                      title: Text(
                        'Bet #${betId.substring(0, 8)}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        '${contributions.length} rewards',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      children: [
                        Padding(
                          padding: EdgeInsets.all(16.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                              SizedBox(height: 16.h),
                              Text(
                                'Rewards',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              SizedBox(height: 8.h),
                              ...contributions.map((c) => _ContributionTile(
                                contribution: c,
                                showUserInfo: false,
                              )),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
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

class _ContributionTile extends StatelessWidget {
  final RewardContribution contribution;
  final bool showUserInfo;

  const _ContributionTile({
    required this.contribution,
    required this.showUserInfo,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 4.h),
      child: ListTile(
        leading: Icon(
          contribution.type == 'monetary' ? Icons.attach_money : Icons.card_giftcard,
          color: contribution.type == 'monetary' ? Colors.green : Colors.blue,
        ),
        title: Text(
          contribution.type == 'monetary' 
              ? '\$${(contribution.value as double).toStringAsFixed(2)}'
              : contribution.value.toString(),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(
          timeago.format(contribution.timestamp),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: contribution.quantity > 1
            ? Chip(
                label: Text('x${contribution.quantity}'),
                backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
              )
            : null,
      ),
    );
  }
} 