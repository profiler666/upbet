import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:betpot/features/browse/screens/browse_screen.dart';
import 'package:betpot/features/checkin/screens/checkin_screen.dart';
import 'package:betpot/features/join/screens/join_screen.dart';
import 'package:betpot/features/support/screens/friends_screen.dart';
import 'package:betpot/features/create/screens/place_bet_screen.dart';
import 'package:betpot/features/settings/screens/settings_screen.dart';

class AppNavigation extends StatefulWidget {
  final int initialIndex;
  
  const AppNavigation({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<AppNavigation> createState() => _AppNavigationState();
}

class _AppNavigationState extends State<AppNavigation> {
  late int _selectedIndex;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _screens = [
      const BrowseScreen(),
      const CheckinScreen(),
      const JoinScreen(),
      const FriendsScreen(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onPlaceBetPressed() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const PlaceBetScreen(),
      ),
    );
  }

  void _onSettingsPressed() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SettingsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BetPot'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _onSettingsPressed,
            tooltip: 'Settings',
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: 16.h),
        child: FloatingActionButton(
          onPressed: _onPlaceBetPressed,
          elevation: 4,
          child: const Icon(Icons.add),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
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