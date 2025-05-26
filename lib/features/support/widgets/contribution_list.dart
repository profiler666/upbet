import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:betpot/shared/models/reward_contribution.dart';
import '../providers/contribution_provider.dart';
import 'package:timeago/timeago.dart' as timeago;

class ContributionList extends StatelessWidget {
  final String betPotId;
  final bool showUserInfo;

  const ContributionList({
    super.key,
    required this.betPotId,
    this.showUserInfo = true,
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
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Text(
                    'No contributions yet. Be the first to add a reward!',
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: contributions.length,
              itemBuilder: (context, index) {
                final contribution = contributions[index];
                return _ContributionTile(
                  contribution: contribution,
                  showUserInfo: showUserInfo,
                );
              },
            );
          },
        );
      },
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
      margin: EdgeInsets.symmetric(vertical: 4.h, horizontal: 8.w),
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
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showUserInfo) ...[
              Text(
                'Added by ${contribution.userId}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              SizedBox(height: 2.h),
            ],
            Text(
              timeago.format(contribution.timestamp),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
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