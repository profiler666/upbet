import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/contribution_modal.dart';

class FriendBetCard extends StatelessWidget {
  final String betId;
  final Map<String, dynamic> bet;
  final String friendId;

  const FriendBetCard({
    super.key,
    required this.betId,
    required this.bet,
    required this.friendId,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox.shrink();

    final isParticipant = bet['participants']?.contains(user.uid) ?? false;
    final isCreator = bet['creatorId'] == user.uid;
    final hasContributed = bet['contributors']?.contains(user.uid) ?? false;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bet['challengeText'] ?? 'No description',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (bet['category'] != null) ...[
                        SizedBox(height: 4.h),
                        Text(
                          bet['category'],
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (bet['status'] == 'active')
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Active',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontSize: 12.sp,
                      ),
                    ),
                  )
                else if (bet['status'] == 'completed')
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Completed',
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontSize: 12.sp,
                      ),
                    ),
                  )
                else
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Failed',
                      style: TextStyle(
                        color: Colors.red[700],
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoChip(
                  context,
                  Icons.local_fire_department,
                  '${bet['streakCount'] ?? 0} streak',
                ),
                _buildInfoChip(
                  context,
                  Icons.attach_money,
                  '\$${bet['totalPot']?.toStringAsFixed(2) ?? '0.00'}',
                ),
                _buildInfoChip(
                  context,
                  Icons.card_giftcard,
                  '${bet['giftCount'] ?? 0} gifts',
                ),
              ],
            ),
            SizedBox(height: 16.h),
            if (!isParticipant && !isCreator && bet['status'] == 'active')
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: hasContributed
                          ? null
                          : () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                builder: (context) => ContributionModal(
                                  betId: betId,
                                  bet: bet,
                                ),
                              );
                            },
                      child: Text(hasContributed ? 'Contributed' : 'Contribute'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(BuildContext context, IconData icon, String label) {
    return Chip(
      avatar: Icon(icon, size: 16.w),
      label: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
    );
  }
} 