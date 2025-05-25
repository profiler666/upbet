import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:betpot/core/presentation/widgets/betpot_fab.dart';
import 'package:betpot/core/providers/auth_provider.dart' as BetpotAuth;
import '../../../bet/presentation/screens/place_bet_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:betpot/features/bet/presentation/screens/join_bet_screen.dart';
import 'package:flutter/scheduler.dart';
import 'package:betpot/features/home/presentation/screens/home_feed_screen.dart';
import 'package:betpot/features/home/presentation/screens/checkin_screen.dart';

class HomeScreen extends StatefulWidget {
  final int initialTab;
  const HomeScreen({super.key, this.initialTab = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTab;
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  static final List<Widget> _tabs = [
    HomeFeedScreen(),
    CheckInScreen(),
    JoinBetScreen(),
    FriendsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _tabs[_selectedIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.check_circle_outline), label: 'Check-in'),
          BottomNavigationBarItem(icon: Icon(Icons.group_add), label: 'Join'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Friends'),
        ],
      ),
    );
  }
}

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
        // Collect unique friend UIDs
        final Set<String> friendUids = {};
        for (var doc in bets) {
          final data = doc.data() as Map<String, dynamic>;
          if (data['creatorId'] != user.uid) friendUids.add(data['creatorId']);
          if (data['participantId'] != user.uid && (data['participantId'] as String?)?.isNotEmpty == true) friendUids.add(data['participantId']);
        }
        if (friendUids.isEmpty) {
          return const Center(child: Text('No friends yet. Place or join a bet!'));
        }
        return ListView(
          padding: EdgeInsets.all(16.w),
          children: friendUids.map((friendUid) {
            // Show friend's bets with current user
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
                        child: Text('• ${data['challengeText']} (${data['category']})', style: Theme.of(context).textTheme.bodyLarge),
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

class _CountdownTimer extends StatefulWidget {
  final DateTime targetTime;
  final String prefix;
  const _CountdownTimer({required this.targetTime, this.prefix = '', super.key});

  @override
  State<_CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<_CountdownTimer> {
  late Duration _remaining;
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _remaining = widget.targetTime.difference(DateTime.now());
    _ticker = Ticker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final now = DateTime.now();
    setState(() {
      _remaining = widget.targetTime.difference(now);
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isOver = _remaining.isNegative;
    final display = isOver
        ? '00:00:00'
        : _remaining.toString().split('.').first.padLeft(8, '0');
    return Text('${widget.prefix} $display', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: isOver ? Colors.red : Colors.black));
  }
}
