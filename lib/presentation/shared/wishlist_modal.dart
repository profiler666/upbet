import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/bet/models/wishlist_item.dart';
import '../../domain/bet/models/reward_category.dart';
import '../../domain/bet/services/wishlist_service.dart';
import '../../core/utils/error_handling.dart';
import 'cards.dart';

/// Helper function to show wishlist modal
void showWishlistModal(
  BuildContext context, {
  required String userId,
  String? userDisplayName,
  bool isOwnWishlist = false,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => WishlistModal(
      userId: userId,
      userDisplayName: userDisplayName,
      isOwnWishlist: isOwnWishlist,
    ),
  );
}

/// Modal for viewing and managing a user's wishlist
class WishlistModal extends StatefulWidget {
  final String userId;
  final String? userDisplayName;
  final bool isOwnWishlist;

  const WishlistModal({
    super.key,
    required this.userId,
    this.userDisplayName,
    this.isOwnWishlist = false,
  });

  @override
  State<WishlistModal> createState() => _WishlistModalState();
}

class _WishlistModalState extends State<WishlistModal> {
  List<WishlistItem> _wishlistItems = [];
  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;
  RewardCategory? _selectedFilter;

  @override
  void initState() {
    super.initState();
    _loadWishlist();
  }

  Future<void> _loadWishlist() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = null;
    });

    try {
      final wishlistService = Provider.of<WishlistService>(context, listen: false);
      final items = await wishlistService.getUserWishlist(
        widget.userId,
        filter: _selectedFilter,
      );

      if (mounted) {
        setState(() {
          _wishlistItems = items;
          _isLoading = false;
        });
      }
    } on AppError catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = e.message;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = 'An unexpected error occurred';
        });
      }
    }
  }

  Future<void> _removeItem(WishlistItem item) async {
    try {
      final wishlistService = Provider.of<WishlistService>(context, listen: false);
      await wishlistService.removeFromWishlist(item.id, widget.userId);
      
      if (mounted) {
        setState(() {
          _wishlistItems.removeWhere((i) => i.id == item.id);
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Item removed from wishlist')),
        );
      }
    } on AppError catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to remove item')),
        );
      }
    }
  }

  void _onFilterChanged(RewardCategory? category) {
    setState(() {
      _selectedFilter = category;
    });
    _loadWishlist();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayName = widget.userDisplayName ?? 'User';
    final title = widget.isOwnWishlist ? 'My Wishlist' : '$displayName\'s Wishlist';

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurfaceVariant.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(
                  Icons.favorite,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),

          // Filter chips
          if (_wishlistItems.isNotEmpty || !_isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: _selectedFilter == null,
                      onSelected: (_) => _onFilterChanged(null),
                    ),
                    const SizedBox(width: 8),
                    ...RewardCategory.values.map((category) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(category.name),
                        selected: _selectedFilter == category,
                        onSelected: (_) => _onFilterChanged(category),
                      ),
                    )),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Content
          Expanded(
            child: _buildContent(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(ThemeData theme) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_hasError) {
      return Center(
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
              _errorMessage ?? 'An error occurred',
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadWishlist,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_wishlistItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              _selectedFilter != null 
                  ? 'No ${_selectedFilter!.name} items in wishlist'
                  : 'No items in wishlist',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final listView = ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _wishlistItems.length,
      itemBuilder: (context, index) {
        final item = _wishlistItems[index];
        return _WishlistItemCard(
          item: item,
          canDelete: widget.isOwnWishlist,
          onDelete: () => _removeItem(item),
        );
      },
    );

    // Only show RefreshIndicator for friend wishlists, not own wishlist
    if (widget.isOwnWishlist) {
      return listView;
    } else {
      return RefreshIndicator(
        onRefresh: _loadWishlist,
        child: listView,
      );
    }
  }
}

/// Card widget for displaying a wishlist item
class _WishlistItemCard extends StatelessWidget {
  final WishlistItem item;
  final bool canDelete;
  final VoidCallback? onDelete;

  const _WishlistItemCard({
    required this.item,
    required this.canDelete,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: BetPotCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Category icon
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getCategoryColor(item.category, theme).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getCategoryIcon(item.category),
                  size: 20,
                  color: _getCategoryColor(item.category, theme),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.category.name,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Delete button (only for own wishlist)
              if (canDelete)
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.close),
                  color: theme.colorScheme.error,
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(RewardCategory category) {
    switch (category) {
      case RewardCategory.selfCare:
        return Icons.spa;
      case RewardCategory.adventure:
        return Icons.explore;
      case RewardCategory.experience:
        return Icons.star;
      case RewardCategory.lifestyle:
        return Icons.style;
      case RewardCategory.celebration:
        return Icons.celebration;
      case RewardCategory.cash:
        return Icons.attach_money;
    }
  }

  Color _getCategoryColor(RewardCategory category, ThemeData theme) {
    switch (category) {
      case RewardCategory.selfCare:
        return Colors.purple;
      case RewardCategory.adventure:
        return Colors.green;
      case RewardCategory.experience:
        return Colors.orange;
      case RewardCategory.lifestyle:
        return Colors.blue;
      case RewardCategory.celebration:
        return Colors.pink;
      case RewardCategory.cash:
        return Colors.green;
    }
  }
} 