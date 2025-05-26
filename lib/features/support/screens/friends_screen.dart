import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/friend_bet_card.dart';

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text('Sign in to see your friends.'));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('bets')
            .where('status', isEqualTo: 'active')
            .where(Filter.or(
              Filter('creatorId', isEqualTo: user.uid),
              Filter('participantId', isEqualTo: user.uid),
            ))
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 64.w,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'No friends yet',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Place or join a bet to connect with friends!',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                ],
              ),
            );
          }

          final bets = snapshot.data!.docs;
          final Set<String> friendUids = {};

          // Collect friend UIDs
          for (var doc in bets) {
            final data = doc.data() as Map<String, dynamic>;
            if (data['creatorId'] != user.uid) friendUids.add(data['creatorId']);
            if (data['participantId'] != user.uid && (data['participantId'] as String?)?.isNotEmpty == true) {
              friendUids.add(data['participantId']);
            }
          }

          if (friendUids.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 64.w,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'No friends yet',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Place or join a bet to connect with friends!',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16.w),
            itemCount: friendUids.length,
            itemBuilder: (context, index) {
              final friendUid = friendUids.elementAt(index);
              final friendBets = bets.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return (data['creatorId'] == friendUid || data['participantId'] == friendUid);
              }).toList();

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance.collection('users').doc(friendUid).get(),
                builder: (context, userSnapshot) {
                  if (!userSnapshot.hasData) {
                    return const SizedBox.shrink();
                  }

                  final userData = userSnapshot.data!.data() as Map<String, dynamic>?;
                  final username = userData?['username'] ?? 'Anonymous';
                  final photoUrl = userData?['photoUrl'];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
                            child: photoUrl == null ? const Icon(Icons.person) : null,
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            username,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      ...friendBets.map((doc) {
                        final bet = doc.data() as Map<String, dynamic>;
                        return Padding(
                          padding: EdgeInsets.only(bottom: 16.h),
                          child: FriendBetCard(
                            betId: doc.id,
                            bet: bet,
                            friendId: friendUid,
                          ),
                        );
                      }),
                      if (index < friendUids.length - 1)
                        Divider(height: 32.h),
                    ],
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