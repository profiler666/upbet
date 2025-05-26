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

    final userDocRef = FirebaseFirestore.instance.collection('users').doc(user.uid);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends'),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: userDocRef.get(),
        builder: (context, userSnapshot) {
          if (!userSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final userData = userSnapshot.data!.data() as Map<String, dynamic>?;
          final List<dynamic> friends = userData?['friends'] ?? [];

          if (friends.isEmpty) {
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
            itemCount: friends.length,
            itemBuilder: (context, index) {
              final friendUid = friends[index] as String;
              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance.collection('users').doc(friendUid).get(),
                builder: (context, friendSnapshot) {
                  if (!friendSnapshot.hasData) {
                    return const SizedBox.shrink();
                  }
                  final friendData = friendSnapshot.data!.data() as Map<String, dynamic>?;
                  final username = friendData?['username'] ?? 'Anonymous';
                  final photoUrl = friendData?['photoUrl'];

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
                      // Fetch bets where current user is creator and friend is participant
                      FutureBuilder<QuerySnapshot>(
                        future: FirebaseFirestore.instance
                            .collection('bets')
                            .where('creatorId', isEqualTo: user.uid)
                            .where('participantId', isEqualTo: friendUid)
                            .where('status', isEqualTo: 'active')
                            .get(),
                        builder: (context, betsSnapshot) {
                          if (!betsSnapshot.hasData) {
                            return const SizedBox.shrink();
                          }
                          final friendBets = betsSnapshot.data!.docs;
                          if (friendBets.isEmpty) {
                            return Padding(
                              padding: EdgeInsets.only(bottom: 16.h),
                              child: Text(
                                'No active bets with this friend.',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            );
                          }
                          return Column(
                            children: friendBets.map((doc) {
                              final bet = doc.data() as Map<String, dynamic>;
                              return Padding(
                                padding: EdgeInsets.only(bottom: 16.h),
                                child: FriendBetCard(
                                  betId: doc.id,
                                  bet: bet,
                                  friendId: friendUid,
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                      if (index < friends.length - 1)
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