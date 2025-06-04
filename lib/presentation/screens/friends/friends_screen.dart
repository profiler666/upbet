import 'package:flutter/material.dart';
import '../../../domain/user/models/user.dart';
import '../../../domain/user/models/friend.dart';
import '../../../domain/user/repositories/user_repository.dart';
import '../../../domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/domain/bet/repositories/bet_repository.dart';
import 'package:betpot/presentation/screens/friends/widgets/friend_bet_list.dart';

class FriendsScreen extends StatefulWidget {
  final String userId;
  final BetRepository betRepository;
  final UserRepository userRepository;

  const FriendsScreen({
    super.key,
    required this.userId,
    required this.betRepository,
    required this.userRepository,
  });

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> with SingleTickerProviderStateMixin {
  late final BetLifecycleService _betService;
  final _searchController = TextEditingController();
  late TabController _tabController;
  User? _selectedFriend;
  List<User> _friends = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _betService = BetLifecycleService(
      repository: widget.betRepository,
      userRepository: widget.userRepository,
    );
    _tabController = TabController(length: 3, vsync: this);
    _loadFriends();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadFriends() async {
    try {
      // Get friend relationships
      final friendRelations = await widget.userRepository.getFriends();
      
      // Get user IDs from friend relationships
      final userIds = friendRelations.map((friend) {
        // If current user is requester, get addressee ID, and vice versa
        return friend.userId1 == widget.userId 
            ? friend.userId2 
            : friend.userId1;
      }).toList();

      // Fetch user profiles
      final users = await widget.userRepository.getUsers(userIds);
      
      // Sort by last active (most recent first)
      users.sort((a, b) => (b.lastActive ?? b.createdAt)
          .compareTo(a.lastActive ?? a.createdAt));
      
      setState(() => _friends = users);
    } catch (e) {
      // Handle error
    }
  }

  void _onSearchChanged(String query) {
    setState(() => _isSearching = query.isNotEmpty);
  }

  void _onFriendSelected(User friend) {
    setState(() {
      _selectedFriend = friend;
      _searchController.clear();
      _isSearching = false;
    });
  }

  void _onBackPressed() {
    setState(() => _selectedFriend = null);
  }

  List<User> _getFilteredFriends() {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) return _friends;
    
    return _friends.where((friend) {
      final displayName = friend.displayName?.toLowerCase() ?? '';
      final username = friend.username.toLowerCase();
      return displayName.contains(query) || username.contains(query);
    }).toList();
  }

  Future<User?> _getOtherUser(Friend friend) async {
    // Get the other user's ID (the one that's not the current user)
    final otherUserId = friend.userId1 == widget.userId 
        ? friend.userId2 
        : friend.userId1;

    // Get user details
    final users = await widget.userRepository.getUsers([otherUserId]);
    return users.isNotEmpty ? users.first : null;
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedFriend != null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _onBackPressed,
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _selectedFriend!.displayName ?? '',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                '@${_selectedFriend!.username}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
            ],
          ),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Active'),
              Tab(text: 'Completed'),
              Tab(text: 'Failed'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            FriendBetList(
              userId: _selectedFriend!.id,
              betRepository: widget.betRepository,
              status: BetStatus.active,
            ),
            FriendBetList(
              userId: _selectedFriend!.id,
              betRepository: widget.betRepository,
              status: BetStatus.completed,
            ),
            FriendBetList(
              userId: _selectedFriend!.id,
              betRepository: widget.betRepository,
              status: BetStatus.failed,
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Search friends...',
              leading: const Icon(Icons.search),
              trailing: [
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      _onSearchChanged('');
                    },
                  ),
              ],
              onChanged: _onSearchChanged,
            ),
          ),
          // Friends list or search results
          Expanded(
            child: _isSearching
                ? _buildSearchResults()
                : _buildFriendsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    final filteredFriends = _getFilteredFriends();
    
    if (filteredFriends.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No friends found',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: filteredFriends.length,
      itemBuilder: (context, index) => _buildFriendCard(filteredFriends[index]),
    );
  }

  Widget _buildFriendsList() {
    if (_friends.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No friends yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Add friends to see their bets',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _friends.length,
      itemBuilder: (context, index) => _buildFriendCard(_friends[index]),
    );
  }

  Widget _buildFriendCard(User friend) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => _onFriendSelected(friend),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 24,
                backgroundImage: friend.photoUrl != null
                    ? NetworkImage(friend.photoUrl!)
                    : null,
                child: friend.photoUrl == null && friend.displayName?.isNotEmpty == true
                    ? Text(friend.displayName![0].toUpperCase())
                    : null,
              ),
              const SizedBox(width: 16),
              // Name and username
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      friend.displayName ?? '',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '@${friend.username}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.secondary,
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
                    color: colorScheme.secondary,
                  ),
                ),
              ],
              const SizedBox(width: 8),
              // Chevron
              Icon(
                Icons.chevron_right,
                color: colorScheme.secondary,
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

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${(difference.inDays / 7).floor()}w ago';
    }
  }
} 