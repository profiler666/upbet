import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text('Sign in to see your friends.'));
    }
    
    return StreamBuilder<QuerySnapshot>(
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
          return const Center(child: Text('No friends yet. Place or join a bet!'));
        }
        
        final bets = snapshot.data!.docs;
        final Set<String> friendUids = {};
        
        for (var doc in bets) {
          final data = doc.data() as Map<String, dynamic>;
          if (data['creatorId'] != user.uid) friendUids.add(data['creatorId']);
          if (data['participantId'] != user.uid && (data['participantId'] as String?)?.isNotEmpty == true) {
            friendUids.add(data['participantId']);
          }
        }
        
        if (friendUids.isEmpty) {
          return const Center(child: Text('No friends yet. Place or join a bet!'));
        }
        
        return ListView(
          padding: EdgeInsets.all(16.w),
          children: friendUids.map((friendUid) {
            final friendBets = bets.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return (data['creatorId'] == friendUid || data['participantId'] == friendUid);
            }).toList();
            
            return Card(
              margin: EdgeInsets.only(bottom: 16.h),
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Friend: $friendUid', style: Theme.of(context).textTheme.titleLarge),
                    ...friendBets.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          '• ${data['challengeText']} (${data['category']})',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
} 