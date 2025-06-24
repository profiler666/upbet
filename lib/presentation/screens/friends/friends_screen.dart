import 'package:flutter/material.dart';
import '../../../domain/user/models/user.dart';
import '../../../domain/user/repositories/user_repository.dart';
import '../../../domain/bet/models/bet.dart';
import '../../../domain/bet/repositories/bet_repository.dart';
import '../../../domain/bet/services/reward_service.dart';
import 'widgets/friend_bet_card.dart';

class FriendsScreen extends StatefulWidget {
  final String userId;
  final BetRepository betRepository;
  final UserRepository userRepository;
  final RewardService rewardService;

  const FriendsScreen({
    super.key,
    required this.userId,
    required this.betRepository,
    required this.userRepository,
    required this.rewardService,
  });

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  User? _selectedFriend;
  List<User> _friends = [];
  final Map<String, List<Bet>> _friendBets = {};
  final Map<String, int> _activeBetCounts = {};

  @override
  void initState() {
    super.initState();
    _loadFriends();
  }

  Future<void> _loadFriends() async {
    try {
      final friendRelations = await widget.userRepository.getFriends();
      final userIds = friendRelations.map((friend) {
        return friend.userId1 == widget.userId 
            ? friend.userId2 
            : friend.userId1;
      }).toList();

      final users = await widget.userRepository.getUsers(userIds);
      users.sort((a, b) => (b.lastActive ?? b.createdAt)
          .compareTo(a.lastActive ?? a.createdAt));
      
      setState(() => _friends = users);
      
      // Load active bet counts for all friends
      for (final friend in users) {
        await _loadFriendActiveBetCount(friend.id);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading friends: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _loadFriendActiveBetCount(String friendId) async {
    try {
      final bets = await widget.userRepository.getUserParticipantBets(friendId);
      final activeCount = bets.where((b) => b.status == BetStatus.active).length;
      setState(() => _activeBetCounts[friendId] = activeCount);
    } catch (e) {
      // Silently handle errors for bet counts
    }
  }

  Future<void> _loadFriendBets(String friendId) async {
    try {
      final bets = await widget.userRepository.getUserParticipantBets(friendId);
      setState(() => _friendBets[friendId] = bets);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading bets: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _onFriendSelected(User friend) {
    setState(() => _selectedFriend = friend);
    _loadFriendBets(friend.id);
  }

  void _onBackPressed() {
    setState(() => _selectedFriend = null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    if (_selectedFriend != null) {
      final friendBets = _friendBets[_selectedFriend!.id] ?? [];
      final activeBets = friendBets.where((b) => b.status == BetStatus.active).toList();
      final completedBets = friendBets.where((b) => b.status == BetStatus.completed).toList();
      final failedBets = friendBets.where((b) => b.status == BetStatus.failed).toList();
      
      return Scaffold(
        body: Column(
          children: [
            // Friend header
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: _onBackPressed,
                  ),
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: _selectedFriend!.photoUrl != null
                        ? NetworkImage(_selectedFriend!.photoUrl!)
                        : null,
                    child: _selectedFriend!.photoUrl == null && 
                           _selectedFriend!.displayName?.isNotEmpty == true
                        ? Text(_selectedFriend!.displayName![0].toUpperCase())
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedFriend!.displayName ?? '',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '@${_selectedFriend!.username}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Stats summary
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('Active', activeBets.length, Icons.play_circle_outline, Colors.green),
                  _buildStatItem('Completed', completedBets.length, Icons.check_circle_outline, Colors.blue),
                  _buildStatItem('Failed', failedBets.length, Icons.cancel_outlined, Colors.red),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Bets list
            Expanded(
              child: friendBets.isEmpty
                  ? _buildEmptyState('No bets yet', Icons.emoji_events_outlined)
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: friendBets.length,
                      itemBuilder: (context, index) {
                        final bet = friendBets[index];
                        return FriendBetCard(
                          bet: bet,
                          rewardService: widget.rewardService,
                          userRepository: widget.userRepository,
                          currentUserId: widget.userId,
                        );
                      },
                    ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.people,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Friends',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          
          // Friends list
          Expanded(
            child: _friends.isEmpty
                ? _buildEmptyState('No friends yet', Icons.people_outline)
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _friends.length,
                    itemBuilder: (context, index) => _buildFriendCard(_friends[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int count, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          count.toString(),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 48,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFriendCard(User friend) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final activeCount = _activeBetCounts[friend.id] ?? 0;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => _onFriendSelected(friend),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar with progress indicator
              Stack(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: friend.photoUrl != null
                        ? NetworkImage(friend.photoUrl!)
                        : null,
                    child: friend.photoUrl == null && friend.displayName?.isNotEmpty == true
                        ? Text(friend.displayName![0].toUpperCase())
                        : null,
                  ),
                  if (activeCount > 0)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colorScheme.surface,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          activeCount.toString(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              
              // Name and username
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      friend.displayName ?? '',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '@${friend.username}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Last active indicator
              if (friend.lastActive != null) ...[
                const SizedBox(width: 8),
                Text(
                  _getLastActiveText(friend.lastActive!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getLastActiveText(DateTime lastActive) {
    final now = DateTime.now();
    final difference = now.difference(lastActive);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
} 