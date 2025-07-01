import 'package:flutter/material.dart';
import 'package:betpot/domain/auth/services/auth_service.dart';
import 'package:betpot/domain/user/models/user.dart';
import 'package:betpot/domain/bet/repositories/bet_repository.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/features/view_progress/presentation/widgets/bet_list.dart';
import 'package:betpot/presentation/shared/common.dart';
import 'package:betpot/presentation/shared/wishlist_modal.dart';

/// Screen that displays the user's profile and their active bets
class ProfileScreen extends StatelessWidget {
  final AuthService _authService;
  final BetRepository _betRepository;

  const ProfileScreen({
    super.key,
    required AuthService authService,
    required BetRepository betRepository,
  })  : _authService = authService,
        _betRepository = betRepository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () async {
              final user = await _authService.getCurrentUserProfile();
              if (user != null && context.mounted) {
                showWishlistModal(
                  context,
                  userId: user.id,
                  userDisplayName: user.displayNameOrUsername,
                  isOwnWishlist: true,
                );
              }
            },
            tooltip: 'View Wishlist',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _authService.signOut();
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed('/login');
              }
            },
          ),
        ],
      ),
      body: FutureBuilder<User?>(
        future: _authService.getCurrentUserProfile(),
        builder: (context, userSnapshot) {
          if (userSnapshot.hasError) {
            return Center(
              child: Text('Error: ${userSnapshot.error}'),
            );
          }

          if (!userSnapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final user = userSnapshot.data!;
          return StreamBuilder<List<Bet>>(
            stream: _betRepository.getActiveBetsStream(user.id),
            builder: (context, betsSnapshot) {
              if (betsSnapshot.hasError) {
                return Center(
                  child: Text('Error: ${betsSnapshot.error}'),
                );
              }

              if (!betsSnapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final bets = betsSnapshot.data!;
              if (bets.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'No active bets yet',
                        style: TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pushNamed('/create-bet');
                        },
                        child: const Text('Create Your First Bet'),
                      ),
                    ],
                  ),
                );
              }

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          BetPotAvatar(
                            imageUrl: user.photoUrl,
                            initials: user.displayNameOrUsername.substring(0, 1).toUpperCase(),
                            size: 60,
                            karmaPoints: user.karmaPoints,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.displayNameOrUsername,
                                  style: Theme.of(context).textTheme.headlineSmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '@${user.username}',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Karma Points: ${user.karmaPoints}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.tertiary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Active Bets',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    BetList(
                      bets: bets,
                      onBetTap: (bet) {
                        Navigator.of(context).pushNamed(
                          '/bet-details',
                          arguments: bet,
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed('/create-bet');
        },
        child: const Icon(Icons.add),
      ),
    );
  }
} 