import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/bet/models/reward_category.dart';
import '../../domain/bet/services/wishlist_service.dart';
import '../../domain/auth/services/auth_service.dart';

/// A reusable heart icon component for wishlist functionality
class WishlistIcon extends StatefulWidget {
  /// The reward title to check/add to wishlist
  final String title;
  
  /// The reward category
  final RewardCategory category;
  
  /// The user ID (optional, will be retrieved from context if not provided)
  final String? userId;
  
  /// Size of the icon (default: 24)
  final double size;
  
  /// Color of the unfilled heart (default: Colors.grey)
  final Color? unfilledColor;
  
  /// Color of the filled heart (default: Colors.red)
  final Color? filledColor;
  
  /// Callback when wishlist status changes
  final VoidCallback? onStatusChanged;

  const WishlistIcon({
    super.key,
    required this.title,
    required this.category,
    this.userId,
    this.size = 24,
    this.unfilledColor,
    this.filledColor,
    this.onStatusChanged,
  });

  @override
  State<WishlistIcon> createState() => _WishlistIconState();
}

class _WishlistIconState extends State<WishlistIcon> {
  bool _isInWishlist = false;
  bool _isLoading = true;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _checkWishlistStatus();
  }

  @override
  void didUpdateWidget(WishlistIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.title != widget.title || 
        oldWidget.category != widget.category ||
        oldWidget.userId != widget.userId) {
      _checkWishlistStatus();
    }
  }

  Future<void> _checkWishlistStatus() async {
    if (!mounted) return;
    
    setState(() => _isLoading = true);
    
    try {
      final wishlistService = Provider.of<WishlistService>(context, listen: false);
      final userId = widget.userId ?? await _getCurrentUserId();
      
      if (userId != null) {
        final isInWishlist = await wishlistService.isInWishlist(
          userId,
          widget.title,
          widget.category,
        );
        
        if (mounted) {
          setState(() {
            _isInWishlist = isInWishlist;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<String?> _getCurrentUserId() async {
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final authState = await authService.getAuthState();
      return authState.firebaseUser?.uid;
    } catch (e) {
      return null;
    }
  }

  Future<void> _toggleWishlist() async {
    if (_isUpdating) return;
    
    setState(() => _isUpdating = true);
    
    try {
      final wishlistService = Provider.of<WishlistService>(context, listen: false);
      final userId = widget.userId ?? await _getCurrentUserId();
      
      if (userId != null) {
        if (_isInWishlist) {
          // Remove from wishlist
          final itemId = await _getWishlistItemId(userId);
          if (itemId != null) {
            await wishlistService.removeFromWishlist(itemId, userId);
          }
        } else {
          // Add to wishlist
          await wishlistService.addToWishlist(
            userId,
            widget.title,
            widget.category,
          );
        }
        
        if (mounted) {
          setState(() {
            _isInWishlist = !_isInWishlist;
            _isUpdating = false;
          });
          
          widget.onStatusChanged?.call();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  Future<String?> _getWishlistItemId(String userId) async {
    try {
      final wishlistService = Provider.of<WishlistService>(context, listen: false);
      final wishlist = await wishlistService.getUserWishlist(userId);
      
      final item = wishlist.firstWhere(
        (item) => item.title == widget.title && item.category == widget.category,
        orElse: () => throw Exception('Item not found'),
      );
      
      return item.id;
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: const CircularProgressIndicator(strokeWidth: 2),
      );
    }

    return GestureDetector(
      onTap: _toggleWishlist,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: _isUpdating
            ? SizedBox(
                width: widget.size,
                height: widget.size,
                child: const CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(
                _isInWishlist ? Icons.favorite : Icons.favorite_border,
                size: widget.size,
                color: _isInWishlist 
                    ? (widget.filledColor ?? Colors.red)
                    : (widget.unfilledColor ?? Colors.grey),
                key: ValueKey(_isInWishlist),
              ),
      ),
    );
  }
} 