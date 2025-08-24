import 'package:flutter/material.dart';
import 'package:upbet/core/theme/design_system.dart';
import 'package:upbet/presentation/screens/feed_screen.dart';
import 'package:upbet/presentation/screens/checkins_screen.dart';
import 'package:upbet/presentation/screens/scores_screen.dart';
import 'package:upbet/presentation/screens/people_screen.dart';

/// Main app widget with bottom navigation
class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const FeedScreen(),
    const CheckinsScreen(),
    const ScoresScreen(),
    const PeopleScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: UpColors.primary,
        unselectedItemColor: UpColors.onSurfaceSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Feed',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle),
            label: 'Check-ins',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events),
            label: 'Scores',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'People',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                // TODO: Navigate to create challenge screen
              },
              backgroundColor: UpColors.primary,
              child: const Icon(Icons.add, color: UpColors.onPrimary),
            )
          : null,
    );
  }
} 