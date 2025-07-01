import 'package:flutter/material.dart';
import 'package:betpot/domain/user/models/user.dart';
import 'package:betpot/domain/user/repositories/user_repository.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/repositories/bet_repository.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/domain/bet/services/reward_service.dart';
import 'package:betpot/presentation/shared/common.dart';
import 'package:betpot/presentation/screens/friends/widgets/friend_bet_card.dart';
import 'package:betpot/presentation/shared/wishlist_modal.dart';

class FriendProfileScreen extends StatefulWidget {
  final String userId;
  final String friendId;
  final UserRepository userRepository;
  final BetRepository betRepository;
  final BetLifecycleService betService;
  final RewardService rewardService;

  const FriendProfileScreen({
    super.key,
    required this.userId,
    required this.friendId,
    required this.userRepository,
    required this.betRepository,
    required this.betService,
    required this.rewardService,
  });

  @override
  State<FriendProfileScreen> createState() => _FriendProfileScreenState();
}

class _FriendProfileScreenState extends State<FriendProfileScreen> {
  User? _friend;
  List<Bet> _activeBets = [];
  List<Bet> _completedBets = [];
  List<Bet> _failedBets = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFriendProfile();
  }

  Future<void> _loadFriendProfile() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Load friend profile
      final friend = await widget.userRepository.getUser(widget.friendId);
      if (friend == null) {
        throw Exception('Friend not found');
      }

      // Load friend's bets
      final bets = await widget.userRepository.getUserParticipantBets(widget.friendId);
      
      // Filter bets based on visibility and status
      final visibleBets = bets.where((bet) {
        // Show all public bets
        if (bet.visibility == BetVisibility.public) return true;
        // For private bets, only show if current user is creator or participant
        return bet.creatorId == widget.userId || bet.participantId == widget.userId;
      }).toList();

      // Sort bets by status
      final activeBets = visibleBets.where((bet) => bet.status == BetStatus.active).toList();
      final completedBets = visibleBets.where((bet) => bet.status == BetStatus.completed).toList();
      final failedBets = visibleBets.where((bet) => bet.status == BetStatus.failed).toList();

      setState(() {
        _friend = friend;
        _activeBets = activeBets;
        _completedBets = completedBets;
        _failedBets = failedBets;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: LoadingIndicator(message: 'Loading profile...'),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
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
                'Error loading profile',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadFriendProfile,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (_friend == null) {
      return const Scaffold(
        body: Center(
          child: Text('Friend not found'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundImage: _friend!.photoUrl != null
                  ? NetworkImage(_friend!.photoUrl!)
                  : null,
              child: _friend!.photoUrl == null && 
                     _friend!.displayName?.isNotEmpty == true
                  ? Text(_friend!.displayName![0].toUpperCase())
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _friend!.displayName ?? '',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '@${_friend!.username}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              showWishlistModal(
                context,
                userId: widget.friendId,
                userDisplayName: _friend!.displayNameOrUsername,
                isOwnWishlist: false,
              );
            },
            tooltip: 'View Wishlist',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadFriendProfile,
        child: CustomScrollView(
          slivers: [
            // Profile Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        // Profile Picture
                        CircleAvatar(
                          radius: 40,
                          backgroundImage: _friend!.photoUrl != null
                              ? NetworkImage(_friend!.photoUrl!)
                              : null,
                          child: _friend!.photoUrl == null
                              ? Text(
                                  (_friend!.displayName ?? _friend!.username)
                                      .substring(0, 1)
                                      .toUpperCase(),
                                  style: Theme.of(context).textTheme.headlineMedium,
                                )
                              : null,
                        ),
                        const SizedBox(width: 16),

                        // User Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _friend!.displayName ?? 'User',
                                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  if (_friend!.karmaPoints > 0) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.amber.withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: Colors.amber.withValues(alpha: 0.3),
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.star,
                                            size: 16,
                                            color: Colors.amber[700],
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${_friend!.karmaPoints} KP',
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: Colors.amber[700],
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '@${_friend!.username}',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _friend!.accountType == AccountType.google
                                      ? Colors.blue.withValues(alpha: 0.1)
                                      : Colors.grey.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _friend!.accountType == AccountType.google
                                      ? 'Google Account'
                                      : 'Guest Account',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: _friend!.accountType == AccountType.google
                                        ? Colors.blue
                                        : Colors.grey,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Active Bets Section
            if (_activeBets.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    'Active Bets',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: FriendBetCard(
                      bet: _activeBets[index],
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/bet/${_activeBets[index].id}',
                      ),
                      rewardService: widget.rewardService,
                      userRepository: widget.userRepository,
                      currentUserId: widget.userId,
                    ),
                  ),
                  childCount: _activeBets.length,
                ),
              ),
            ],

            // Completed Bets Section
            if (_completedBets.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  child: Text(
                    'Completed Bets',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: FriendBetCard(
                      bet: _completedBets[index],
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/bet/${_completedBets[index].id}',
                      ),
                      rewardService: widget.rewardService,
                      userRepository: widget.userRepository,
                      currentUserId: widget.userId,
                    ),
                  ),
                  childCount: _completedBets.length,
                ),
              ),
            ],

            // Failed Bets Section
            if (_failedBets.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  child: Text(
                    'Failed Bets',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: FriendBetCard(
                      bet: _failedBets[index],
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/bet/${_failedBets[index].id}',
                      ),
                      rewardService: widget.rewardService,
                      userRepository: widget.userRepository,
                      currentUserId: widget.userId,
                    ),
                  ),
                  childCount: _failedBets.length,
                ),
              ),
            ],

            // Empty State
            if (_activeBets.isEmpty && 
                _completedBets.isEmpty && 
                _failedBets.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.emoji_events_outlined,
                        size: 48,
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No bets yet',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'When ${_friend!.displayName} creates or joins bets,\nthey will appear here',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
} 