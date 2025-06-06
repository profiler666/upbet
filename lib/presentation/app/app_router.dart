import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/explore/explore_screen.dart';
import '../screens/track/track_screen.dart';
import '../screens/friends/friends_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../../features/create_bet/presentation/screens/create_bet_screen.dart';
import '../../features/join_bet/presentation/screens/join_bet_screen.dart';
import '../../features/view_progress/presentation/screens/view_progress_screen.dart';
import '../../features/add_reward/presentation/screens/add_reward_screen.dart';
import '../../features/view_progress/presentation/screens/reward_list_screen.dart';
import '../../domain/bet/services/lifecycle_service.dart';
import '../../domain/bet/services/reward_service.dart';
import '../../domain/bet/repositories/bet_repository.dart';
import '../../domain/auth/services/auth_service.dart';
import '../../domain/auth/models/auth_state.dart';
import '../../domain/user/repositories/user_repository.dart';
import 'package:provider/provider.dart';
import 'package:betpot/features/add_reward/data/add_reward_state.dart';
import 'app_theme.dart';  // Add this import for AppColors

// Navigation helper methods
extension NavigationHelper on BuildContext {
  void navigateToCreateBet() => push('/create-bet');
  void navigateToJoinBet() => go('/join');
  void navigateToBetDetails(String betId, {bool isOwnBet = false}) => push('/bet/$betId', extra: {'isOwnBet': isOwnBet});
  void navigateToAddReward(String betId) => push('/bet/$betId/rewards');
  void navigateToFriendProfile(String userId) => push('/friends/$userId');
  void navigateToSettings() => push('/settings');
}

class MainShell extends StatefulWidget {
  final Widget child;
  final AuthService authService;
  final BetLifecycleService betService;
  final BetRepository betRepository;
  final UserRepository userRepository;

  const MainShell({
    super.key,
    required this.child,
    required this.authService,
    required this.betService,
    required this.betRepository,
    required this.userRepository,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  static const _tabs = ['/','/track','/join','/friends'];

  @override
  void initState() {
    super.initState();
    // Set initial index based on current path
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateIndexFromRoute();
    });
  }

  void _updateIndexFromRoute() {
    final currentPath = GoRouterState.of(context).uri.path;
    // Find the matching tab by checking if the current path starts with any tab path
    for (var i = 0; i < _tabs.length; i++) {
      if (currentPath == _tabs[i] || 
          (currentPath.startsWith(_tabs[i]) && _tabs[i] != '/') ||
          (currentPath.startsWith('/bet/') && i == 0) || // Bet details belong to Explore
          (currentPath.startsWith('/friends/') && i == 3)) { // Friend profiles belong to Friends
        if (_currentIndex != i) {
          setState(() {
            _currentIndex = i;
          });
        }
        break;
      }
    }
  }

  void _onTabTapped(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
      context.go(_tabs[index]);
    }
  }

  void _openSettings() {
    context.push('/settings');
  }

  void _createBet() {
    context.push('/create-bet');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateIndexFromRoute();
  }

  @override
  Widget build(BuildContext context) {
    // Get the current path and check if we're in a nested route
    final currentPath = GoRouterState.of(context).uri.path;
    final isNestedRoute = currentPath != '/' && 
                         !_tabs.contains(currentPath) && 
                         !currentPath.startsWith('/settings') &&
                         !currentPath.startsWith('/create-bet');

    // Only show FAB on the Explore tab and when not in a nested route
    final showFab = _currentIndex == 0 && !isNestedRoute;

    return Scaffold(
      appBar: AppBar(
        title: Text(() {
          switch (_currentIndex) {
            case 0: return "Explore";
            case 1: return "Track";
            case 2: return "Join";
            case 3: return "Friends";
            default: return "";
          }
        }()),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
            tooltip: 'Settings',
          ),
        ],
      ),
      body: widget.child,
      floatingActionButton: showFab ? FloatingActionButton(
        onPressed: _createBet,
        tooltip: 'Create a new bet',
        elevation: 4,
        child: const Icon(Icons.add),
      ) : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabTapped,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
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
            icon: Icon(Icons.door_front_door_outlined),
            selectedIcon: Icon(Icons.door_front_door),
            label: 'Join',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Friends',
          ),
        ],
      ),
    );
  }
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
  late Future<AuthState> _authStateFuture;
  late Future<bool> _userProfileFuture;

  @override
  void initState() {
    super.initState();
    _authStateFuture = _initializeAuth();
    _userProfileFuture = _ensureUserProfile();
  }

  Future<AuthState> _initializeAuth() async {
    final authState = await widget.authService.getAuthState();
    if (!authState.isAuthenticated) {
      // Only attempt anonymous sign in if not already authenticated
      return await widget.authService.signInAnonymously();
    }
    return authState;
  }

  Future<bool> _ensureUserProfile() async {
    final authState = await _authStateFuture;
    if (!authState.isAuthenticated) return false;
    final userProfile = await widget.authService.getCurrentUserProfile();
    if (userProfile != null) return true;
    // Try to create the user profile now
    try {
      await widget.authService.signInAnonymously(); // This will create the profile if missing
      final newProfile = await widget.authService.getCurrentUserProfile();
      return newProfile != null;
    } catch (_) {
      return false;
    }
  }

  Future<void> _retrySignIn() async {
    setState(() {
      _authStateFuture = _initializeAuth();
      _userProfileFuture = _ensureUserProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AuthState>(
      future: _authStateFuture,
      builder: (context, authSnapshot) {
        if (authSnapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                Text(
                  'Error: ${authSnapshot.error}',
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _retrySignIn,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (!authSnapshot.hasData) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  'Loading...',
                  style: TextStyle(
                    color: Color(0x99222B45),  // AppColors.onBackgroundMuted value
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          );
        }

        final authState = authSnapshot.data!;
        if (!authState.isAuthenticated) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Failed to set up your account',
                  style: TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _retrySignIn,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        // Now check for user profile
        return FutureBuilder<bool>(
          future: _userProfileFuture,
          builder: (context, userProfileSnapshot) {
            if (userProfileSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'Loading...',
                      style: TextStyle(
                        color: Color(0x99222B45),  // AppColors.onBackgroundMuted value
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              );
            }
            if (userProfileSnapshot.hasError || !userProfileSnapshot.hasData || userProfileSnapshot.data == false) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    const Text(
                      'Failed to set up your profile',
                      style: TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _retrySignIn,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            // Profile exists, proceed
            return widget.authenticatedBuilder(authState.firebaseUser!.uid);
          },
        );
      },
    );
  }
}

GoRouter createAppRouter({
  required AuthService authService,
  required BetLifecycleService betService,
  required BetRepository betRepository,
  required UserRepository userRepository,
}) {
  // Create reward service
  final rewardService = RewardService(betRepository);

  return GoRouter(
    routes: [
      ShellRoute(
        builder: (context, state, child) => MainShell(
          authService: authService,
          betService: betService,
          betRepository: betRepository,
          userRepository: userRepository,
          child: child,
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
              ),
            ),
            routes: [
              // Bet details and rewards
              GoRoute(
                path: 'bet/:id',
                builder: (context, state) => AuthWrapper(
                  authService: authService,
                  authenticatedBuilder: (userId) => ViewProgressScreen(
                    betId: state.pathParameters['id']!,
                    repository: betRepository,
                    isOwnBet: (state.extra as Map<String, dynamic>?)?['isOwnBet'] ?? false,
                  ),
                ),
                routes: [
                  // Reward list screen
                  GoRoute(
                    path: 'rewards',
                    builder: (context, state) => AuthWrapper(
                      authService: authService,
                      authenticatedBuilder: (userId) => RewardListScreen(
                        betId: state.pathParameters['id']!,
                        rewardService: rewardService,
                        userRepository: userRepository,
                      ),
                    ),
                    routes: [
                      // Add reward screen
                      GoRoute(
                        path: 'add',
                        builder: (context, state) => AuthWrapper(
                          authService: authService,
                          authenticatedBuilder: (userId) => ChangeNotifierProvider(
                            create: (_) => AddRewardState(betService),
                            child: AddRewardScreen(
                              betId: state.pathParameters['id']!,
                              userId: userId,
                              rewardService: rewardService,
                              userRepository: userRepository,
                            ),
                          ),
                        ),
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
                rewardService: rewardService,
                userRepository: userRepository,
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
              ),
            ),
            routes: [
              // Friend profile and bets view
              GoRoute(
                path: ':friendId',
                builder: (context, state) => AuthWrapper(
                  authService: authService,
                  authenticatedBuilder: (userId) => ViewProgressScreen(
                    betId: state.pathParameters['friendId']!,
                    repository: betRepository,
                    isOwnBet: false,  // Always false for friend's bets
                  ),
                ),
              ),
            ],
          ),
          // Settings screen
          GoRoute(
            path: '/settings',
            builder: (context, state) => AuthWrapper(
              authService: authService,
              authenticatedBuilder: (userId) => SettingsScreen(
                authService: authService,
                userId: userId,
              ),
            ),
          ),
        ],
      ),
      // Create bet screen (full screen dialog)
      GoRoute(
        path: '/create-bet',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: AuthWrapper(
            authService: authService,
            authenticatedBuilder: (userId) => CreateBetScreen(
              lifecycleService: betService,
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
    ],
  );
} 