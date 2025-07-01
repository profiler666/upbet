import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:betpot/domain/bet/models/wishlist_item.dart';
import 'package:betpot/domain/bet/models/reward_category.dart';
import 'package:betpot/domain/bet/repositories/wishlist_repository.dart';
import 'package:betpot/domain/bet/services/wishlist_service.dart';
import 'package:betpot/core/utils/error_handling.dart';

class MockWishlistRepository extends Mock implements WishlistRepository {}

void main() {
  group('WishlistService', () {
    late MockWishlistRepository mockRepository;
    late WishlistService service;
    const userId = 'user_1';
    const itemId = 'item_1';
    const title = 'Reward Title';
    const category = RewardCategory.adventure;
    final now = DateTime.now();
    final item = WishlistItem(
      id: itemId,
      userId: userId,
      title: title,
      category: category,
      createdAt: now,
    );

    setUp(() {
      mockRepository = MockWishlistRepository();
      service = WishlistService(repository: mockRepository);
    });

    test('addToWishlist calls repository with valid input', () async {
      when(mockRepository.addToWishlist(userId, title, category))
          .thenAnswer((_) async {});
      await service.addToWishlist(userId, title, category);
      verify(mockRepository.addToWishlist(userId, title, category)).called(1);
    });

    test('addToWishlist throws validation error for short title', () async {
      expect(
        () => service.addToWishlist(userId, 'a', category),
        throwsA(isA<AppError>().having((e) => e.type, 'type', ErrorType.validation)),
      );
    });

    test('removeFromWishlist throws permission error if not owner', () async {
      when(mockRepository.getWishlistItem(itemId)).thenAnswer((_) async => item.copyWith(userId: 'other'));
      expect(
        () => service.removeFromWishlist(itemId, userId),
        throwsA(isA<AppError>().having((e) => e.type, 'type', ErrorType.permission)),
      );
    });

    test('removeFromWishlist calls repository if owner', () async {
      when(mockRepository.getWishlistItem(itemId)).thenAnswer((_) async => item);
      when(mockRepository.removeFromWishlist(itemId)).thenAnswer((_) async {});
      await service.removeFromWishlist(itemId, userId);
      verify(mockRepository.removeFromWishlist(itemId)).called(1);
    });

    test('getUserWishlist calls repository', () async {
      when(mockRepository.getUserWishlist(userId, page: 0, filter: null))
          .thenAnswer((_) async => [item]);
      final result = await service.getUserWishlist(userId);
      expect(result, [item]);
    });

    test('isInWishlist calls repository', () async {
      when(mockRepository.isInWishlist(userId, title, category)).thenAnswer((_) async => true);
      final result = await service.isInWishlist(userId, title, category);
      expect(result, true);
    });

    test('getWishlistCount calls repository', () async {
      when(mockRepository.getWishlistCount(userId, filter: null)).thenAnswer((_) async => 1);
      final count = await service.getWishlistCount(userId);
      expect(count, 1);
    });
  });
} 