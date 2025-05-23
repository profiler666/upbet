import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:betpot/core/presentation/widgets/betpot_fab.dart';
import '../../../bet/presentation/screens/place_bet_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // Mock data for public bets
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

  static const List<Widget> _tabPlaceholders = <Widget>[
    SizedBox(), // Home Feed will be replaced below
    Center(child: Text('Check-in', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
    Center(child: Text('Join', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
    Center(child: Text('Friends', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildHomeFeed() {
    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: _mockBets.length,
      itemBuilder: (context, index) {
        final bet = _mockBets[index];
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          margin: EdgeInsets.only(bottom: 16.h),
          elevation: 4,
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      bet['challenge'],
                      style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        bet['category'],
                        style: TextStyle(fontSize: 12.sp, color: Colors.blueAccent),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    const Icon(Icons.savings, color: Colors.pink, size: 28),
                    SizedBox(width: 6.w),
                    Text('🐷 ${bet['piggyBank']}', style: TextStyle(fontSize: 16.sp)),
                    SizedBox(width: 18.w),
                    const Icon(Icons.card_giftcard, color: Colors.orange, size: 28),
                    SizedBox(width: 6.w),
                    Text('🎁 ${bet['giftBox']}', style: TextStyle(fontSize: 16.sp)),
                  ],
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () {},
                      child: const Text('Copy Challenge'),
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

  void _onFabPressed() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const PlaceBetScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: _selectedIndex == 0 ? _buildHomeFeed() : _tabPlaceholders[_selectedIndex],
          ),
          // FAB docked bottom right, above nav bar
          if (_selectedIndex == 0)
            Positioned(
              right: 24.w,
              bottom: 80.h, // Adjust as needed for nav bar height
              child: BetpotFloatingActionButton(onPressed: _onFabPressed),
            ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedFontSize: 14.sp,
        unselectedFontSize: 12.sp,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle_outline),
            label: 'Check-in',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group_add),
            label: 'Join',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Friends',
          ),
        ],
      ),
    );
  }
} 