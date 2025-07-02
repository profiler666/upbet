import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/domain/user/repositories/user_repository.dart';
import 'package:betpot/domain/bet/services/reward_service.dart';
import 'package:betpot/domain/auth/services/auth_service.dart';
import 'package:betpot/core/utils/error_handling.dart';
import 'package:betpot/presentation/shared/common.dart';
import 'package:betpot/presentation/shared/dialogs.dart';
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

class _TrackScreenState extends State<TrackScreen> with WidgetsBindingObserver {
  StreamSubscription<List<Bet>>? _betSubscription;
  List<Bet> _currentBets = [];
  bool _isLoading = true;
  String? _error;
  BetStatus _selectedFilter = BetStatus.active;
  final bool _isInitialized = false;
  AuthService? _authService;
  late BetRepository _betRepository;
  late WindowStateNotifier _windowStateNotifier;

  @override
  void initState() {
    super.initState();
    debugPrint('🔄 [TrackScreen] Initializing with filter: $_selectedFilter');
    WidgetsBinding.instance.addObserver(this);
    _authService = Provider.of<AuthService>(context, listen: false);
    _betRepository = Provider.of<BetRepository>(context, listen: false);
    
    try {
      // This will throw if not initialized
      _windowStateNotifier = WindowStateManager.instance;
    } catch (e) {
      // Initialize if not already initialized
      WindowStateManager.initialize(_betRepository);
      _windowStateNotifier = WindowStateManager.instance;
    }
    
    _loadBets();
  }

  @override
  void dispose() {
    debugPrint('🧹 [TrackScreen] Disposing');
    _betSubscription?.cancel();
    // Don't dispose the singleton - other parts of the app might use it
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint('🔄 [TrackScreen] App lifecycle state changed: $state');
    if (state == AppLifecycleState.resumed) {
      // When app resumes, check window states for active bets
      if (_selectedFilter == BetStatus.active) {
        debugPrint('🔄 [TrackScreen] App resumed, checking window states for ${_currentBets.length} active bets');
        for (final bet in _currentBets) {
          debugPrint('🎯 [TrackScreen] Checking window state for bet ${bet.id}:');
          debugPrint('  Window: ${bet.windowStart.toIso8601String()} to ${bet.windowEnd.toIso8601String()}');
          debugPrint('  Last check-in: ${bet.lastCheckIn?.toIso8601String() ?? 'None'}');
          _windowStateNotifier.monitorBet(bet.id);
        }
      }
    }
  }

  /// Show the completion dialog for a completed bet
  void _showCompletionDialog(Bet completedBet) {
    showDialog(
      context: context,
      barrierDismissible: false, // Only dismissible with X button
      builder: (context) => CompletionDialog(
        betTitle: completedBet.challengeText,
        betId: completedBet.id,
        rewardService: widget.rewardService,
        userRepository: widget.userRepository,
        onDismiss: () {
          Navigator.of(context).pop();
        },
      ),
    );
  }

  Future<void> _loadBets() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authState = await _authService?.getAuthState();
      if (authState == null || !authState.isAuthenticated) {
        throw AppError.permission('Please sign in to view bets');
      }

      final userId = authState.firebaseUser?.uid;
      if (userId == null) {
        throw AppError.permission('User not found');
      }

      // Cancel existing subscription
      _betSubscription?.cancel();

      // Load bets based on selected filter
      Stream<List<Bet>> betsStream;
      switch (_selectedFilter) {
        case BetStatus.active:
          betsStream = _betRepository.getActiveBetsStream(userId);
          break;
        case BetStatus.completed:
          betsStream = _betRepository.getCompletedBets(userId);
          break;
        case BetStatus.failed:
          betsStream = _betRepository.getFailedBets(userId);
          break;
        default:
          betsStream = _betRepository.getActiveBetsStream(userId);
      }

      // Start monitoring window states for active bets
      _betSubscription = betsStream.listen((bets) {
        debugPrint('📊 [TrackScreen] Received ${bets.length} ${_selectedFilter.name} bets');
        
        // Sort bets by check-in urgency for active bets
        List<Bet> sortedBets = bets;
        if (_selectedFilter == BetStatus.active) {
          sortedBets = _sortBetsByCheckInUrgency(bets);
        }
        
        // Update current bets
        setState(() {
          _currentBets = sortedBets;
          _isLoading = false;
        });

        // Start monitoring window states for active bets
        for (final bet in sortedBets) {
          if (bet.status == BetStatus.active) {
            debugPrint('📊 [TrackScreen] Monitoring bet ${bet.id}:');
            debugPrint('  Window: ${bet.windowStart.toIso8601String()} to ${bet.windowEnd.toIso8601String()}');
            debugPrint('  Last check-in: ${bet.lastCheckIn?.toIso8601String() ?? 'None'}');
            _windowStateNotifier.monitorBet(bet.id);
          }
        }
      }, onError: (error) {
        debugPrint('❌ [TrackScreen] Error loading bets: $error');
        setState(() {
          _error = error.toString();
          _isLoading = false;
        });
      });
    } catch (e) {
      debugPrint('❌ [TrackScreen] Error in _loadBets: $e');
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  /// Sort bets by check-in urgency
  /// 
  /// Priority order:
  /// 1. Bets that need a check-in (sorted by deadline - closest first)
  /// 2. Bets that are already checked in (sorted by next window start - closest first)
  List<Bet> _sortBetsByCheckInUrgency(List<Bet> bets) {
    final now = DateTime.now();
    
    // Separate bets into two groups
    final betsNeedingCheckIn = <Bet>[];
    final betsAlreadyCheckedIn = <Bet>[];
    
    for (final bet in bets) {
      // Check if bet needs a check-in
      final needsCheckIn = bet.lastCheckIn == null || 
          bet.lastCheckIn!.isBefore(bet.windowStart) || 
          bet.lastCheckIn!.isAfter(bet.windowEnd);
      
      if (needsCheckIn) {
        betsNeedingCheckIn.add(bet);
      } else {
        betsAlreadyCheckedIn.add(bet);
      }
    }
    
    // Sort bets needing check-in by deadline (closest first)
    betsNeedingCheckIn.sort((a, b) => a.windowEnd.compareTo(b.windowEnd));
    
    // Sort bets already checked in by next window start (closest first)
    betsAlreadyCheckedIn.sort((a, b) => a.windowEnd.compareTo(b.windowEnd));
    
    // Combine: needs check-in first, then already checked in
    final sortedBets = [...betsNeedingCheckIn, ...betsAlreadyCheckedIn];
    
    debugPrint('''
📊 [TrackScreen] Sorted ${bets.length} active bets:
  Bets needing check-in: ${betsNeedingCheckIn.length}
  Bets already checked in: ${betsAlreadyCheckedIn.length}
  Total sorted: ${sortedBets.length}
''');
    
    return sortedBets;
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

  Widget _buildBody(BuildContext context) {
    return ListenableBuilder(
      listenable: WindowStateManager.instance,
      builder: (context, _) {
        debugPrint('''
🎯 [TrackScreen] Window state update:
  Time: ${DateTime.now().toIso8601String()}
  Active bets: ${_currentBets.length}
  Filter: $_selectedFilter
''');

        // Get window states for all bets
        final windowStates = _currentBets.map((bet) {
          final state = WindowStateManager.instance.getWindowState(bet.id);
          debugPrint('''
📊 [TrackScreen] Bet ${bet.id} window state:
  Status: ${bet.status}
  Window: ${bet.windowStart.toIso8601String()} to ${bet.windowEnd.toIso8601String()}
  Last check-in: ${bet.lastCheckIn?.toIso8601String() ?? 'None'}
  Window state: ${state?.isActive == true ? 'ACTIVE' : 'EXPIRED'}
  Current time: ${DateTime.now().toIso8601String()}
  Time until end: ${state?.timeUntilEnd.inMinutes ?? 'N/A'} minutes
  Time remaining: ${state?.timeRemaining.inMinutes ?? 'N/A'} minutes
''');
          return state;
        }).toList();

        debugPrint('''
🎨 [TrackScreen] Building ListView with:
  Bet count: ${_currentBets.length}
  Window states: ${windowStates.map((s) => s?.isExpired).join(', ')}
''');

        if (_isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_error!),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadBets,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (_currentBets.isEmpty) {
          String emptyMessage;
          switch (_selectedFilter) {
            case BetStatus.active:
              emptyMessage = 'No active bets yet. Create one to get started!';
              break;
            case BetStatus.completed:
              emptyMessage = 'No completed bets yet. Keep checking in to complete your challenges!';
              break;
            case BetStatus.failed:
              emptyMessage = 'No failed bets. Great job staying on track!';
              break;
            default:
              emptyMessage = 'No bets found.';
          }
          
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _getEmptyStateIcon(),
                  size: 64,
                  color: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(height: 16),
                Text(
                  emptyMessage,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                if (_selectedFilter == BetStatus.active) ...[
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => context.push('/create-bet'),
                    icon: const Icon(Icons.add),
                    label: const Text('Create New Bet'),
                  ),
                ],
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _currentBets.length,
          itemBuilder: (context, index) {
            final bet = _currentBets[index];
            final windowState = windowStates[index];
            
            debugPrint('''
🎨 [TrackScreen] Building card for bet ${bet.id}:
  Window State: ${windowState?.isExpired == true ? 'EXPIRED' : 'ACTIVE'}
  Current Time: ${DateTime.now().toIso8601String()}
  Window End: ${windowState?.windowEnd.toIso8601String()}
''');

            return ActiveBetCard(
              key: ValueKey('${bet.id}_${windowState?.isActive == true}'),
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
                        backgroundColor: Theme.of(context).colorScheme.error,
                      ),
                    );
                  }
                }
              },
              onAddReward: () => context.push('/bet/${bet.id}/rewards/add'),
              rewardService: Provider.of<RewardService>(context, listen: false),
              userRepository: Provider.of<UserRepository>(context, listen: false),
              onBetCompleted: (Bet completedBet) {
                // Show completion dialog
                _showCompletionDialog(completedBet);
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('Active'),
                  selected: _selectedFilter == BetStatus.active,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedFilter = BetStatus.active);
                      _loadBets();
                    }
                  },
                ),
                FilterChip(
                  label: const Text('Completed'),
                  selected: _selectedFilter == BetStatus.completed,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedFilter = BetStatus.completed);
                      _loadBets();
                    }
                  },
                ),
                FilterChip(
                  label: const Text('Failed'),
                  selected: _selectedFilter == BetStatus.failed,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedFilter = BetStatus.failed);
                      _loadBets();
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const LoadingIndicator(message: 'Loading bets...')
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _getEmptyStateIcon(),
                              size: 48,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 24),
                            FilledButton.icon(
                              onPressed: _loadBets,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Retry'),
                            ),
                            if (_selectedFilter == BetStatus.active) ...[
                              const SizedBox(height: 24),
                              FilledButton.icon(
                                onPressed: () => context.push('/create-bet'),
                                icon: const Icon(Icons.add),
                                label: const Text('Create New Bet'),
                              ),
                            ],
                          ],
                        ),
                      )
                    : _buildBody(context),
          ),
        ],
      ),
    );
  }
} 