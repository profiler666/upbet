import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../domain/auth/services/auth_service.dart';
import '../../domain/auth/models/auth_state.dart';
import '../../domain/bet/services/lifecycle_service.dart';
import '../../domain/bet/repositories/bet_repository.dart';
import '../../domain/user/repositories/user_repository.dart';
import '../../domain/notification/services/notification_service.dart';
import '../../domain/notification/providers/notification_provider.dart';
import '../shared/notification_bell.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/explore/explore_screen.dart';
import '../screens/track/track_screen.dart';
import '../screens/friends/friends_screen.dart';
import '../screens/friends/friend_profile_screen.dart';
import '../screens/profile/user_profile_screen.dart';
import '../../features/create_bet/presentation/screens/create_bet_screen.dart';
import '../../features/join_bet/presentation/screens/join_bet_screen.dart';
import '../../features/view_progress/presentation/screens/view_progress_screen.dart';
import '../../features/add_reward/presentation/screens/add_reward_screen.dart';
import '../../features/view_progress/presentation/screens/reward_list_screen.dart';
import '../../domain/bet/services/reward_service.dart';
import '../../domain/bet/services/wishlist_service.dart';
import '../../features/add_reward/data/add_reward_state.dart';
// Add this import for AppColors

/// Navigation helper methods for consistent navigation throughout the app
extension NavigationHelper on BuildContext {
  // Main tab navigation
  void goToExplore() => go('/');
  void goToTrack() => go('/track');
  void goToJoin() => go('/join');
  void goToFriends() => go('/friends');
  
  // Bet navigation
  void goToBetDetails(String betId, {bool isOwnBet = false}) => 
      push('/bet/$betId', extra: {'isOwnBet': isOwnBet});
  void goToBetRewards(String betId) => push('/bet/$betId/rewards');
  void goToAddReward(String betId) => push('/bet/$betId/rewards/add');
  
  // Friend navigation
  void goToFriendProfile(String friendId) => push('/friends/$friendId');
  
  // Settings and creation
  void goToSettings() => push('/settings');
  void goToCreateBet() => push('/create-bet');
  void goToUserProfile() => push('/profile');
}

/// Shell route that provides the bottom navigation bar and app bar
class MainShell extends StatefulWidget {
  final Widget child;
  final AuthService authService;
  final BetLifecycleService betService;
  final BetRepository betRepository;
  final UserRepository userRepository;
  final NotificationService notificationService;

  const MainShell({
    super.key,
    required this.child,
    required this.authService,
    required this.betService,
    required this.betRepository,
    required this.userRepository,
    required this.notificationService,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  
  final List<_TabItem> _tabs = [
    const _TabItem(path: '/', label: 'Explore', icon: Icons.explore),
    const _TabItem(path: '/track', label: 'Track', icon: Icons.track_changes),
    const _TabItem(path: '/join', label: 'Join', icon: Icons.key),
    const _TabItem(path: '/friends', label: 'Friends', icon: Icons.people),
  ];

  @override
  void initState() {
    super.initState();
    // Use post-frame callback to avoid accessing GoRouterState before widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateIndexFromRoute();
    });
  }

  void _updateIndexFromRoute() {
    final currentPath = GoRouterState.of(context).uri.path;
    for (var i = 0; i < _tabs.length; i++) {
      final tab = _tabs[i];
      if (_isPathInTab(currentPath, tab.path)) {
        if (_currentIndex != i) {
          setState(() => _currentIndex = i);
        }
        break;
      }
    }
  }

  bool _isPathInTab(String currentPath, String tabPath) {
    if (currentPath == tabPath) return true;
    if (tabPath == '/') {
      // Root tab includes bet details
      return currentPath.startsWith('/bet/');
    }
    if (tabPath == '/friends') {
      // Friends tab includes friend profiles
      return currentPath.startsWith('/friends/');
    }
    return currentPath.startsWith(tabPath) && tabPath != '/';
  }

  void _onTabTapped(int index) {
    if (_currentIndex != index) {
      setState(() => _currentIndex = index);
      context.go(_tabs[index].path);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateIndexFromRoute();
  }

  @override
  Widget build(BuildContext context) {
    final currentPath = GoRouterState.of(context).uri.path;
    final isNestedRoute = currentPath != '/' && 
                         !_tabs.any((tab) => tab.path == currentPath) && 
                         !currentPath.startsWith('/settings') &&
                         !currentPath.startsWith('/create-bet');

    // Show FAB only on Explore tab and when not in a nested route
    final showFab = _currentIndex == 0 && !isNestedRoute;

    // Hide bottom navigation for full-screen modals
    final showBottomNav = !currentPath.startsWith('/settings') && 
                         !currentPath.startsWith('/create-bet') &&
                         !currentPath.startsWith('/profile');

    return Scaffold(
      appBar: AppBar(
        title: Text(_tabs[_currentIndex].label),
        actions: [
          // Notification bell with real functionality
          Consumer<NotificationProvider>(
            builder: (context, notificationProvider, child) {
              return FutureBuilder<AuthState>(
                future: widget.authService.getAuthState(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const IconButton(
                      icon: Icon(Icons.notifications_outlined),
                      onPressed: null,
                      tooltip: 'Notifications',
                    );
                  }
                  
                  final userId = snapshot.data?.firebaseUser?.uid ?? '';
                  if (userId.isEmpty) {
                    return const IconButton(
                      icon: Icon(Icons.notifications_outlined),
                      onPressed: null,
                      tooltip: 'Notifications',
                    );
                  }
                  
                  return NotificationBell(
                    userId: userId,
                  );
                },
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.goToSettings(),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: widget.child,
      floatingActionButton: showFab ? FloatingActionButton(
        onPressed: () => context.goToCreateBet(),
        tooltip: 'Create a new bet',
        elevation: 4,
        child: const Icon(Icons.add),
      ) : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: showBottomNav ? NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabTapped,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        destinations: _tabs.map((tab) => NavigationDestination(
          icon: Icon(tab.icon),
          label: tab.label,
        )).toList(),
      ) : null,
    );
  }
}

/// Tab configuration for the main navigation
class _TabItem {
  final String path;
  final String label;
  final IconData icon;

  const _TabItem({
    required this.path,
    required this.label,
    required this.icon,
  });
}

/// A widget that handles authentication state and shows appropriate UI
class AuthWrapper extends StatefulWidget {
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
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  // Initialize with a Future that will be updated
  late Future<AuthState> _authStateFuture = widget.authService.getAuthState();

  @override
  void initState() {
    super.initState();
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    // First check current auth state
    final authState = await widget.authService.getAuthState();
    
    // If not authenticated, try anonymous sign-in
    if (!authState.isAuthenticated) {
      try {
        await widget.authService.signInAnonymously();
      } catch (e) {
        debugPrint('Failed to sign in anonymously: $e');
      }
    }
    
    // Update the future with the new auth state
    if (mounted) {
      setState(() {
        _authStateFuture = widget.authService.getAuthState();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AuthState>(
      future: _authStateFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading...'),
                ],
              ),
            ),
          );
        }

        final authState = snapshot.data;
        if (authState == null || !authState.isAuthenticated) {
          // If still not authenticated after anonymous sign-in attempt,
          // show the unauthenticated UI or default message
          return widget.unauthenticatedBuilder?.call() ?? 
                 const Scaffold(
                   body: Center(
                     child: Text('Please sign in to continue'),
                   ),
                 );
        }

        return widget.authenticatedBuilder(authState.firebaseUser!.uid);
      },
    );
  }
}

/// Creates the app router with all routes and navigation configuration
GoRouter createAppRouter({
  required AuthService authService,
  required BetLifecycleService betService,
  required BetRepository betRepository,
  required UserRepository userRepository,
  required NotificationService notificationService,
}) {
  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    routes: [
      ShellRoute(
        builder: (context, state, child) => Provider.value(
          value: betService,
          child: Provider.value(
            value: betRepository,
            child: Provider.value(
              value: userRepository,
              child: Provider.value(
                value: notificationService,
                child: MainShell(
                  authService: authService,
                  betService: betService,
                  betRepository: betRepository,
                  userRepository: userRepository,
                  notificationService: notificationService,
                  child: child,
                ),
              ),
            ),
          ),
        ),
        routes: [
          // Explore tab (home)
          GoRoute(
            path: '/',
            builder: (context, state) => AuthWrapper(
              authService: authService,
              authenticatedBuilder: (userId) => ExploreScreen(
                userId: userId,
                betService: betService,
                rewardService: Provider.of<RewardService>(context, listen: false),
                wishlistService: Provider.of<WishlistService>(context, listen: false),
                userRepository: userRepository,
              ),
            ),
            routes: [
              // Bet details and rewards
              GoRoute(
                path: 'bet/:id',
                builder: (context, state) {
                  final betId = state.pathParameters['id']!;
                  final isOwnBet = (state.extra as Map<String, dynamic>?)?['isOwnBet'] ?? false;
                  
                  return AuthWrapper(
                    authService: authService,
                    authenticatedBuilder: (userId) => ViewProgressScreen(
                      betId: betId,
                      repository: betRepository,
                      isOwnBet: isOwnBet,
                    ),
                  );
                },
                routes: [
                  // Reward list and add reward
                  GoRoute(
                    path: 'rewards',
                    builder: (context, state) {
                      final betId = state.pathParameters['id']!;
                      
                      return AuthWrapper(
                        authService: authService,
                        authenticatedBuilder: (userId) => RewardListScreen(
                          betId: betId,
                          rewardService: Provider.of<RewardService>(context, listen: false),
                          userRepository: userRepository,
                        ),
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'add',
                        builder: (context, state) {
                          final betId = state.pathParameters['id']!;
                          
                          return AuthWrapper(
                            authService: authService,
                            authenticatedBuilder: (userId) => ChangeNotifierProvider(
                              create: (_) => AddRewardState(Provider.of<RewardService>(context, listen: false)),
                              child: AddRewardScreen(
                                betId: betId,
                                userId: userId,
                                rewardService: Provider.of<RewardService>(context, listen: false),
                                userRepository: userRepository,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          
          // Track tab
          GoRoute(
            path: '/track',
            builder: (context, state) => AuthWrapper(
              authService: authService,
              authenticatedBuilder: (userId) => TrackScreen(
                userId: userId,
                betService: betService,
                userRepository: userRepository,
                rewardService: Provider.of<RewardService>(context, listen: false),
              ),
            ),
          ),
          
          // Join tab
          GoRoute(
            path: '/join',
            builder: (context, state) => AuthWrapper(
              authService: authService,
              authenticatedBuilder: (userId) => JoinBetScreen(
                lifecycleService: betService,
                userId: userId,
              ),
            ),
          ),
          
          // Friends tab
          GoRoute(
            path: '/friends',
            builder: (context, state) => AuthWrapper(
              authService: authService,
              authenticatedBuilder: (userId) => FriendsScreen(
                userId: userId,
                userRepository: userRepository,
                betRepository: betRepository,
                rewardService: Provider.of<RewardService>(context, listen: false),
              ),
            ),
            routes: [
              // Friend profile
              GoRoute(
                path: ':friendId',
                builder: (context, state) {
                  final friendId = state.pathParameters['friendId']!;
                  
                  return AuthWrapper(
                    authService: authService,
                    authenticatedBuilder: (userId) => FriendProfileScreen(
                      userId: userId,
                      friendId: friendId,
                      userRepository: userRepository,
                      betRepository: betRepository,
                      betService: betService,
                      rewardService: Provider.of<RewardService>(context, listen: false),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
      
      // Settings screen (full screen dialog)
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: AuthWrapper(
            authService: authService,
            authenticatedBuilder: (userId) => SettingsScreen(
              authService: authService,
              userId: userId,
            ),
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          fullscreenDialog: true,
        ),
      ),
      
      // User profile screen
      GoRoute(
        path: '/profile',
        builder: (context, state) => AuthWrapper(
          authService: authService,
          authenticatedBuilder: (userId) => UserProfileScreen(
            userId: userId,
            userRepository: userRepository,
            betRepository: betRepository,
          ),
        ),
      ),
      
      // Create bet screen (full screen dialog)
      GoRoute(
        path: '/create-bet',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: AuthWrapper(
            authService: authService,
            authenticatedBuilder: (userId) {
              // Extract prefilled data from route extra
              final extra = state.extra as Map<String, dynamic>?;
              return CreateBetScreen(
                lifecycleService: betService,
                userId: userId,
                initialChallengeText: extra?['initialChallengeText'],
                initialCategory: extra?['initialCategory'],
                initialFrequency: extra?['initialFrequency'],
                initialDurationInWeeks: extra?['initialDurationInWeeks'],
              );
            },
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          fullscreenDialog: true,
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'The page you\'re looking for doesn\'t exist',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
} 
