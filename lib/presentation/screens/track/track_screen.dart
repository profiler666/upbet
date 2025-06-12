import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/domain/user/repositories/user_repository.dart';
import 'package:betpot/domain/bet/services/reward_service.dart';
import 'package:betpot/domain/auth/services/auth_service.dart';
import 'package:betpot/core/utils/error_handling.dart';
import 'package:betpot/presentation/shared/common.dart';
import 'package:betpot/presentation/screens/track/widgets/active_bet_card.dart';
import 'package:betpot/domain/bet/services/window_manager.dart';
import 'package:betpot/domain/bet/repositories/bet_repository.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';

class TrackScreen extends StatefulWidget {
  final String userId;
  final BetLifecycleService betService;
  final UserRepository userRepository;
  final RewardService rewardService;

  const TrackScreen({
    super.key,
    required this.userId,
    required this.betService,
    required this.userRepository,
    required this.rewardService,
  });

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  StreamSubscription<List<Bet>>? _betSubscription;
  List<Bet> _currentBets = [];
  bool _isLoading = true;
  String? _error;
  BetStatus _selectedFilter = BetStatus.active;
  bool _isInitialized = false;
  AuthService? _authService;
  WindowStateNotifier? _windowStateNotifier;
  late BetRepository _betRepository;
  
  @override
  void initState() {
    super.initState();
    _authService = Provider.of<AuthService>(context, listen: false);
    _windowStateNotifier = WindowStateNotifier(
      Provider.of<BetRepository>(context, listen: false),
    );
    _betRepository = Provider.of<BetRepository>(context, listen: false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _initializeService();
      _isInitialized = true;
    }
  }
  
  Future<void> _initializeService() async {
    debugPrint('🔄 Initializing TrackScreen service');
    try {
      final authState = await _authService?.getAuthState();
      if (authState == null || !authState.isAuthenticated) {
        throw AppError.permission('Please sign in to view bets');
      }
      
      _setupBetStream();
    } catch (e) {
      debugPrint('❌ Error initializing TrackScreen: $e');
      if (mounted) {
        setState(() {
          _error = 'Failed to load bets: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }
  
  @override
  void dispose() {
    debugPrint('🧹 Disposing TrackScreen');
    _betSubscription?.cancel();
    _windowStateNotifier?.dispose();
    super.dispose();
  }
  
  void _setupBetStream() {
    final authState = _authService?.getAuthState();
    if (authState == null) {
      debugPrint('❌ Cannot setup bet stream: No auth service');
      return;
    }

    authState.then((state) {
      if (!state.isAuthenticated) {
        debugPrint('❌ Cannot setup bet stream: No authenticated user');
        return;
      }
      final userId = state.firebaseUser!.uid;

      debugPrint('''
🔄 Setting up bet stream in TrackScreen:
  Selected filter: $_selectedFilter
  User ID: $userId
  Previous subscription: ${_betSubscription != null ? 'Active' : 'None'}
''');

      // Cancel any existing subscription
      _betSubscription?.cancel();
      _betSubscription = null;

      // Get the appropriate stream based on filter
      Stream<List<Bet>> betStream;
      switch (_selectedFilter) {
        case BetStatus.active:
          debugPrint('📡 Using getActiveBets for active filter');
          betStream = _betRepository.getActiveBets(userId);
          break;
        case BetStatus.completed:
          debugPrint('📡 Using getCompletedBets for completed filter');
          betStream = _betRepository.getCompletedBets(userId);
          break;
        case BetStatus.failed:
          debugPrint('📡 Using getFailedBets for failed filter');
          betStream = _betRepository.getFailedBets(userId);
          break;
        default:
          debugPrint('📡 Using getActiveBets for default case');
          betStream = _betRepository.getActiveBets(userId);
      }

      // Subscribe to the stream
      _betSubscription = betStream.listen(
        (bets) {
          debugPrint('''
📥 Received ${bets.length} bets in stream:
  Filter: $_selectedFilter
  User ID: $userId
  Bet IDs: ${bets.map((b) => b.id).join(', ')}
''');

          for (final bet in bets) {
            debugPrint('''
📊 Bet details for ${bet.id}:
  Status: ${bet.status}
  Participant: ${bet.participantId ?? 'Self-bet'}
  Window: ${bet.windowStart.toIso8601String()} to ${bet.windowEnd.toIso8601String()}
  Last check-in: ${bet.lastCheckIn?.toIso8601String() ?? 'None'}
  Jokers: ${bet.jokerCount}
  Streak: ${bet.streakCount}
  Completion: ${bet.completionCount}
''');
          }

          if (mounted) {
            setState(() {
              _currentBets = bets;
              _isLoading = false;
              debugPrint('✅ Updated _currentBets list with ${bets.length} bets');
            });
          }

          // Monitor window states for active bets
          if (_selectedFilter == BetStatus.active) {
            debugPrint('''
🎯 Monitoring window states for active bets:
  Current bets: ${bets.length}
''');

            // Stop monitoring all bets first
            for (final bet in _currentBets) {
              _windowStateNotifier?.stopMonitoring(bet.id);
            }

            // Start monitoring new active bets
            for (final bet in bets) {
              debugPrint('''
🎯 Starting monitoring for bet ${bet.id}:
  Window: ${bet.windowStart.toIso8601String()} to ${bet.windowEnd.toIso8601String()}
  Last check-in: ${bet.lastCheckIn?.toIso8601String() ?? 'None'}
''');
              _windowStateNotifier?.monitorBet(bet.id);
            }
          } else {
            debugPrint('''
⏸️ Not monitoring window states for non-active filter:
  Filter: $_selectedFilter
  Stopping all window monitoring
''');
            // Stop monitoring all bets when not in active filter
            for (final bet in _currentBets) {
              _windowStateNotifier?.stopMonitoring(bet.id);
            }
          }
        },
        onError: (error, stackTrace) {
          debugPrint('''
❌ Error in bet stream:
  Filter: $_selectedFilter
  Error: $error
  Stack trace: $stackTrace
''');
          if (mounted) {
            setState(() {
              _currentBets = [];
              _isLoading = false;
              _error = error.toString();
            });
          }
        },
      );
    }).catchError((error, stackTrace) {
      debugPrint('''
❌ Error getting auth state:
  Error: $error
  Stack trace: $stackTrace
''');
      if (mounted) {
        setState(() {
          _currentBets = [];
          _isLoading = false;
          _error = error.toString();
        });
      }
    });
  }

  String _getEmptyStateMessage() {
    switch (_selectedFilter) {
      case BetStatus.active:
        return 'No Active Bets';
      case BetStatus.completed:
        return 'No Completed Bets';
      case BetStatus.failed:
        return 'No Failed Bets';
      default:
        return 'No Bets';
    }
  }

  IconData _getEmptyStateIcon() {
    switch (_selectedFilter) {
      case BetStatus.active:
        return Icons.emoji_events_outlined;
      case BetStatus.completed:
        return Icons.emoji_events;
      case BetStatus.failed:
        return Icons.sentiment_dissatisfied_outlined;
      default:
        return Icons.emoji_events_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: Column(
        children: [
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Active'),
                  selected: _selectedFilter == BetStatus.active,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedFilter = BetStatus.active);
                      _setupBetStream();
                    }
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Completed'),
                  selected: _selectedFilter == BetStatus.completed,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedFilter = BetStatus.completed);
                      _setupBetStream();
                    }
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Failed'),
                  selected: _selectedFilter == BetStatus.failed,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedFilter = BetStatus.failed);
                      _setupBetStream();
                    }
                  },
                ),
              ],
            ),
          ),
          
          // Bet list
          Expanded(
            child: _isLoading
                ? const LoadingIndicator(
                    message: 'Loading bets...',
                  )
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 48,
                              color: theme.colorScheme.error,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _error!,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      )
                    : _currentBets.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _getEmptyStateIcon(),
                                  size: 48,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _getEmptyStateMessage(),
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                if (_selectedFilter == BetStatus.active) ...[
                                  const SizedBox(height: 24),
                                  FilledButton.icon(
                                    onPressed: () => context.push('/bet/create'),
                                    icon: const Icon(Icons.add),
                                    label: const Text('Create New Bet'),
                                  ),
                                ],
                              ],
                            ),
                          )
                        : ListenableBuilder(
                            listenable: _windowStateNotifier!,
                            builder: (context, _) {
                              return ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: _currentBets.length,
                                itemBuilder: (context, index) {
                                  final bet = _currentBets[index];
                                  final windowState = _windowStateNotifier?.getWindowState(bet.id);
                                  
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: ActiveBetCard(
                                      key: ValueKey(bet.id),
                                      bet: bet,
                                      windowState: windowState,
                                      onCheckIn: (String betId) async {
                                        try {
                                          final authState = await Provider.of<AuthService>(context, listen: false).getAuthState();
                                          if (!authState.isAuthenticated) {
                                            throw AppError.permission('Please sign in to check in');
                                          }
                                          await widget.betService.performCheckIn(betId, authState.firebaseUser!.uid);
                                        } catch (e) {
                                          if (mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text(e.toString()),
                                                backgroundColor: theme.colorScheme.error,
                                              ),
                                            );
                                          }
                                        }
                                      },
                                      onAddReward: () => context.push('/bet/${bet.id}/rewards/add'),
                                      rewardService: Provider.of<RewardService>(context, listen: false),
                                      userRepository: Provider.of<UserRepository>(context, listen: false),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
} 