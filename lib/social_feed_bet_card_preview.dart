import 'package:flutter/material.dart';
import 'presentation/screens/explore/widgets/social_feed_bet_card.dart';
import 'domain/bet/models/feed_bet_preview.dart';
import 'domain/bet/models/bet.dart';
import 'domain/bet/models/reward.dart';
import 'domain/bet/models/reward_category.dart' as rc;
import 'domain/bet/services/reward_service.dart';
import 'domain/user/models/user.dart';
import 'domain/user/models/friend.dart';
import 'domain/user/repositories/user_repository.dart';
import 'domain/bet/services/wishlist_service.dart';
import 'domain/bet/models/wishlist_item.dart';

// --- Mock Services ---
class MockRewardService implements RewardService {
  @override
  Stream<List<Reward>> getRewards(String betId) async* {
    if (betId == 'bet1') {
      yield [
        Reward(
          id: '1',
          betId: betId,
          userId: 'user1',
          title: 'Day at the SPA',
          category: rc.RewardCategory.selfCare,
          description: '',
          createdAt: DateTime.now(),
        ),
        Reward(
          id: '2',
          betId: betId,
          userId: 'user2',
          title: 'Dinner at a fancy restaurant',
          category: rc.RewardCategory.celebration,
          description: '',
          createdAt: DateTime.now(),
        ),
        Reward(
          id: '3',
          betId: betId,
          userId: 'user3',
          title: 'A very long reward title to test wrapping and ellipsis in the preview row',
          category: rc.RewardCategory.adventure,
          description: '',
          createdAt: DateTime.now(),
        ),
      ];
    } else {
      yield [
        Reward(
          id: '4',
          betId: betId,
          userId: 'user4',
          title: 'Cash bonus',
          category: rc.RewardCategory.cash,
          description: '',
          createdAt: DateTime.now(),
        ),
        Reward(
          id: '5',
          betId: betId,
          userId: 'user5',
          title: 'Art supplies',
          category: rc.RewardCategory.lifestyle,
          description: '',
          createdAt: DateTime.now(),
        ),
      ];
    }
  }
  @override
  Future<void> addReward({required String betId, required rc.RewardCategory category, required String description, required String title, required String userId}) async {}
  @override
  Future<void> validateCanAddReward(String betId) async {}
}

class MockUserRepository implements UserRepository {
  @override
  Future<User> getUser(String userId) async {
    if (userId == 'user1') {
      return User(
        id: userId,
        username: 'william',
        displayName: 'William',
        avatarUrl: 'https://ui-avatars.com/api/?name=William',
        accountType: AccountType.guest,
        friendCount: 0,
        karmaPoints: 7,
        createdAt: DateTime.now(),
      );
    } else {
      return User(
        id: userId,
        username: 'carla',
        displayName: 'Carla',
        avatarUrl: 'https://ui-avatars.com/api/?name=Carla',
        accountType: AccountType.google,
        friendCount: 2,
        karmaPoints: 0,
        createdAt: DateTime.now(),
      );
    }
  }
  @override
  Future<User> createUser(User user) async => user;
  @override
  Future<User> updateUser(String userId, {required String? displayName, int? karmaPoints, String? photoUrl}) async {
    return await getUser(userId);
  }
  @override
  Future<void> deleteUser(String userId) async {}
  @override
  Future<List<User>> getUsers(List<String> userIds) async => [];
  @override
  Future<List<User>> searchUsers(String query) async => [];
  @override
  Future<List<Friend>> getFriends() async => [];
  @override
  Future<Friend> createFriendship(String userId1, String userId2) async => Friend(id: 'f', userId1: userId1, userId2: userId2, createdAt: DateTime.now());
  @override
  Future<bool> areFriends(String userId1, String userId2) async => false;
  @override
  Future<List<Bet>> getUserBets(String userId) async => [];
  @override
  String? validateDisplayName(String? displayName) => null;
  @override
  String? validateUsername(String? username) => null;
  @override
  Future<List<Bet>> getUserParticipantBets(String userId) async => [];
  @override
  Future<void> updateFCMToken(String userId, String? fcmToken) async {}
  @override
  Future<void> updateLastActive(String userId) async {}
}

class MockWishlistService implements WishlistService {
  @override
  Future<bool> isInWishlist(String userId, String title, rc.RewardCategory category) async => false;
  @override
  Future<void> addToWishlist(String userId, String title, rc.RewardCategory category) async {}
  @override
  Future<List<WishlistItem>> getUserWishlist(String userId, {int page = 0, rc.RewardCategory? filter}) async => [];
  @override
  Future<int> getWishlistCount(String userId, {rc.RewardCategory? filter}) async => 0;
  @override
  Future<WishlistItem> getWishlistItem(String itemId) async => WishlistItem(id: 'w', userId: 'user1', title: 'Wish', category: rc.RewardCategory.selfCare, createdAt: DateTime.now());
  @override
  Future<void> removeFromWishlist(String userId, String itemId) async {}
  @override
  Stream<List<WishlistItem>> watchUserWishlist(String userId, {rc.RewardCategory? filter}) => Stream.value([]);
}

// --- Main Preview App ---
void main() {
  runApp(MaterialApp(
    home: Scaffold(
      backgroundColor: Colors.pink[50],
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                SocialFeedBetCard(
                  bet: FeedBetPreview(
                    id: 'bet1',
                    challengeText: 'No added sugar, gluten or dairy',
                    category: BetCategory.nutrition,
                    frequency: BetFrequency.daily,
                    durationInWeeks: 2,
                    rewardCount: 3,
                    creatorId: 'user1',
                    createdAt: DateTime.now(),
                    visibilityScore: 1,
                    location: 'world',
                    completionCount: 13,
                  ),
                  rewardService: MockRewardService(),
                  userRepository: MockUserRepository(),
                  wishlistService: MockWishlistService(),
                  currentUserId: 'user1',
                  onTryIt: () {},
                ),
                const SizedBox(height: 32),
                SocialFeedBetCard(
                  bet: FeedBetPreview(
                    id: 'bet2',
                    challengeText: 'Save at least 20% of your income every week for 3 months',
                    category: BetCategory.finances,
                    frequency: BetFrequency.weekly,
                    durationInWeeks: 3,
                    rewardCount: 2,
                    creatorId: 'user2',
                    createdAt: DateTime.now(),
                    visibilityScore: 1,
                    location: 'world',
                    completionCount: 2,
                  ),
                  rewardService: MockRewardService(),
                  userRepository: MockUserRepository(),
                  wishlistService: MockWishlistService(),
                  currentUserId: 'user1',
                  onTryIt: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  ));
} 