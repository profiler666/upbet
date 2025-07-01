import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/feed_bet_preview.dart';
import 'package:betpot/domain/bet/services/lifecycle_service.dart';
import 'package:betpot/domain/bet/services/reward_service.dart';
import 'package:betpot/domain/bet/services/wishlist_service.dart';
import 'package:betpot/domain/user/repositories/user_repository.dart';
import 'package:betpot/presentation/screens/explore/widgets/social_feed_bet_card.dart';
import 'package:betpot/features/create_bet/presentation/screens/create_bet_screen.dart';

/// Screen showing social feed of public bets and bet creation
class ExploreScreen extends StatefulWidget {
  final String userId;
  final BetLifecycleService betService;
  final RewardService rewardService;
  final WishlistService wishlistService;
  final UserRepository userRepository;

  const ExploreScreen({
    super.key,
    required this.userId,
    required this.betService,
    required this.rewardService,
    required this.wishlistService,
    required this.userRepository,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final List<FeedBetPreview> _bets = [];
  final Set<String> _loadedBetIds = {}; // Track loaded bet IDs to prevent duplicates
  dynamic _lastDocument; // DocumentSnapshot for cursor-based pagination
  bool _isLoading = false;
  bool _hasMoreBets = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadInitialBets();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadMoreBets();
    }
  }

  Future<void> _loadInitialBets() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      debugPrint('🔄 [ExploreScreen] Loading initial bets for user ${widget.userId}');
      
      final result = await widget.betService.getSocialFeedInfinite(
        userId: widget.userId,
        limit: 3,
        lastDocument: null, // First load
      );

      final bets = result['bets'] as List<FeedBetPreview>;
      final lastDoc = result['lastDocument'];

      debugPrint('📥 [ExploreScreen] Received ${bets.length} initial bets');

      setState(() {
        _bets.clear();
        _loadedBetIds.clear(); // Clear loaded IDs for fresh start
        _bets.addAll(bets);
        _loadedBetIds.addAll(bets.map((bet) => bet.id)); // Track loaded bet IDs
        _lastDocument = lastDoc; // Store the last document for cursor
        _hasMoreBets = bets.length == 3 && lastDoc != null; // More precise logic for determining if there are more bets
        _isLoading = false;
      });
      
      debugPrint('✅ [ExploreScreen] Loaded ${_bets.length} initial bets, hasMoreBets: $_hasMoreBets');
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      debugPrint('❌ [ExploreScreen] Error loading initial bets: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load feed: $e')),
        );
      }
    }
  }

  Future<void> _loadMoreBets() async {
    if (_isLoading || !_hasMoreBets || _lastDocument == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      debugPrint('🔄 [ExploreScreen] Loading more bets, current count: ${_bets.length}');
      
      final result = await widget.betService.getSocialFeedInfinite(
        userId: widget.userId,
        limit: 3,
        lastDocument: _lastDocument,
      );

      final bets = result['bets'] as List<FeedBetPreview>;
      final lastDoc = result['lastDocument'];

      debugPrint('📥 [ExploreScreen] Received ${bets.length} new bets from repository');

      // Filter out duplicates based on bet ID
      final newBets = bets.where((bet) => !_loadedBetIds.contains(bet.id)).toList();
      
      if (newBets.length < bets.length) {
        debugPrint('⚠️ [ExploreScreen] Filtered out ${bets.length - newBets.length} duplicate bets');
      }

      setState(() {
        _bets.addAll(newBets);
        _loadedBetIds.addAll(newBets.map((bet) => bet.id)); // Track new bet IDs
        _lastDocument = lastDoc; // Store the last document for cursor
        _hasMoreBets = bets.length == 3 && lastDoc != null; // More precise logic
        _isLoading = false;
      });
      
      debugPrint('✅ [ExploreScreen] Added ${newBets.length} new bets, total: ${_bets.length}, hasMoreBets: $_hasMoreBets');
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      debugPrint('❌ [ExploreScreen] Error loading more bets: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load more bets: $e')),
        );
      }
    }
  }

  void _onTryIt(FeedBetPreview bet) {
    // Navigate to create bet screen with prefilled data
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateBetScreen(
          lifecycleService: widget.betService,
          userId: widget.userId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadInitialBets,
        child: _bets.isEmpty && !_isLoading
            ? const Center(
                child: Text('No bets available in your feed'),
              )
            : ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                itemCount: _bets.length + (_hasMoreBets ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _bets.length) {
                    // Loading indicator for more bets
                    return _hasMoreBets
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          )
                        : const SizedBox.shrink();
                  }

                  final bet = _bets[index];
                  return SocialFeedBetCard(
                    bet: bet,
                    rewardService: widget.rewardService,
                    userRepository: widget.userRepository,
                    wishlistService: widget.wishlistService,
                    currentUserId: widget.userId,
                    onTryIt: () => _onTryIt(bet),
                  );
                },
              ),
      ),
    );
  }
} 