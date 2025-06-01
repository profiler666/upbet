import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/domain/bet/repositories/bet_repository.dart';
import 'package:betpot/presentation/screens/friends/widgets/friend_bet_card.dart';

class FriendsScreen extends StatefulWidget {
  final String userId;
  final BetRepository betRepository;

  const FriendsScreen({
    super.key,
    required this.userId,
    required this.betRepository,
  });

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  late final BetLifecycleService _betService;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _betService = BetLifecycleService(repository: widget.betRepository);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: _showAddFriendDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search friends...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (value) {
                // TODO: Implement friend search
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Bet>>(
              stream: widget.betRepository.getActiveBets(widget.userId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final bets = snapshot.data!
                    .where((bet) => bet.visibility == BetVisibility.friends)
                    .toList();

                if (bets.isEmpty) {
                  return const Center(
                    child: Text('No friend bets available'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: bets.length,
                  itemBuilder: (context, index) {
                    final bet = bets[index];
                    return FriendBetCard(
                      bet: bet,
                      friendName: bet.creatorId, // TODO: Get friend name from user service
                      onJoin: () {
                        // TODO: Implement join bet
                      },
                      onViewProfile: () {
                        // TODO: Navigate to friend profile
                      },
                      onSendMessage: () {
                        // TODO: Navigate to chat
                      },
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

  Future<void> _showAddFriendDialog() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Friend'),
        content: TextField(
          decoration: const InputDecoration(
            labelText: 'Friend ID',
            hintText: 'Enter your friend\'s ID',
          ),
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              Navigator.pop(context, value);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (_searchController.text.isNotEmpty) {
                Navigator.pop(context, _searchController.text);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (result != null) {
      // TODO: Implement add friend functionality
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Friend request sent!')),
        );
      }
    }
  }
} 