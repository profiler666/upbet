import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/explore/explore_screen.dart';
import '../screens/track/track_screen.dart';
import '../screens/friends/friends_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../../features/create_bet/presentation/screens/create_bet_screen.dart';
import '../../features/join_bet/presentation/screens/join_bet_screen.dart';
import '../../features/view_progress/presentation/screens/view_progress_screen.dart';
import '../../features/add_reward/presentation/screens/add_reward_screen.dart';
import '../../domain/bet/services/lifecycle_service.dart';
import '../../domain/bet/repositories/bet_repository.dart';
import '../../domain/auth/services/auth_service.dart';
import '../../domain/auth/models/auth_state.dart';

// Navigation helper methods
extension NavigationHelper on BuildContext {
  void navigateToCreateBet() => go('/create-bet');
  void navigateToJoinBet() => go('/join-bet');
  void navigateToBetDetails(String betId) => go('/bet/$betId');
  void navigateToAddReward(String betId) => go('/bet/$betId/rewards');
  void navigateToProfile(String userId) => go('/profile/$userId');
  void navigateToChat(String userId) => go('/chat/$userId');
}

class MainShell extends StatefulWidget {
  final Widget child;
  final AuthService authService;
  final BetLifecycleService betService;
  final BetRepository betRepository;

  const MainShell({
    Key? key,
    required this.child,
    required this.authService,
    required this.betService,
    required this.betRepository,
  }) : super(key: key);

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  static const _tabs = ['/','/track','/friends','/profile'];

  void _onTabTapped(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
      context.go(_tabs[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabs.indexOf(GoRouterState.of(context).uri.path),
        onDestinationSelected: _onTabTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.track_changes_outlined),
            selectedIcon: Icon(Icons.track_changes),
            label: 'Track',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Friends',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

/// A widget that handles authentication state and shows appropriate UI
class AuthWrapper extends StatelessWidget {
  final AuthService authService;
  final Widget Function(String userId) authenticatedBuilder;
  final Widget Function()? unauthenticatedBuilder;

  const AuthWrapper({
    super.key,
    required this.authService,
    required this.authenticatedBuilder,
    this.unauthenticatedBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AuthState>(
      future: authService.getAuthState(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Error loading auth state'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final authState = snapshot.data!;
        if (!authState.isAuthenticated) {
          return unauthenticatedBuilder?.call() ?? 
                 const Center(child: Text('Please sign in to continue'));
        }

        return authenticatedBuilder(authState.firebaseUser!.uid);
      },
    );
  }
}

GoRouter createAppRouter({
  required AuthService authService,
  required BetLifecycleService betService,
  required BetRepository betRepository,
}) {
  return GoRouter(
    routes: [
      ShellRoute(
        builder: (context, state, child) => MainShell(
          child: child,
          authService: authService,
          betService: betService,
          betRepository: betRepository,
        ),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => AuthWrapper(
              authService: authService,
              authenticatedBuilder: (userId) => ExploreScreen(
                userId: userId,
                betService: betService,
              ),
            ),
            routes: [
              GoRoute(
                path: 'create-bet',
                builder: (context, state) => AuthWrapper(
                  authService: authService,
                  authenticatedBuilder: (userId) => CreateBetScreen(
                    lifecycleService: betService,
                    userId: userId,
                  ),
                ),
              ),
              GoRoute(
                path: 'join-bet',
                builder: (context, state) => AuthWrapper(
                  authService: authService,
                  authenticatedBuilder: (userId) => JoinBetScreen(
                    lifecycleService: betService,
                    userId: userId,
                  ),
                ),
              ),
              GoRoute(
                path: 'bet/:id',
                builder: (context, state) => AuthWrapper(
                  authService: authService,
                  authenticatedBuilder: (userId) => ViewProgressScreen(
                    betId: state.pathParameters['id']!,
                    repository: betRepository,
                  ),
                ),
                routes: [
                  GoRoute(
                    path: 'rewards',
                    builder: (context, state) => AuthWrapper(
                      authService: authService,
                      authenticatedBuilder: (userId) => AddRewardScreen(
                        betId: state.pathParameters['id']!,
                        userId: userId,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/track',
            builder: (context, state) => AuthWrapper(
              authService: authService,
              authenticatedBuilder: (userId) => TrackScreen(
                userId: userId,
                betService: betService,
              ),
            ),
          ),
          GoRoute(
            path: '/friends',
            builder: (context, state) => AuthWrapper(
              authService: authService,
              authenticatedBuilder: (userId) => FriendsScreen(
                userId: userId,
                betRepository: betRepository,
              ),
            ),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => AuthWrapper(
              authService: authService,
              authenticatedBuilder: (userId) => ProfileScreen(
                authService: authService,
                betRepository: betRepository,
              ),
            ),
          ),
          GoRoute(
            path: '/profile/:userId',
            builder: (context, state) => AuthWrapper(
              authService: authService,
              authenticatedBuilder: (currentUserId) => ProfileScreen(
                authService: authService,
                betRepository: betRepository,
              ),
            ),
          ),
          GoRoute(
            path: '/chat/:userId',
            builder: (context, state) => AuthWrapper(
              authService: authService,
              authenticatedBuilder: (currentUserId) {
                // TODO: Implement ChatScreen
                return Scaffold(
                  appBar: AppBar(
                    title: const Text('Chat'),
                  ),
                  body: Center(
                    child: Text('Chat with user ${state.pathParameters['userId']}'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ],
  );
} 