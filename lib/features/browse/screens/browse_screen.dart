import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/browse_service.dart';
import '../widgets/bet_card.dart';
import '../models/bet_preview.dart';
import '../../../features/create/screens/place_bet_screen.dart';
import '../../../features/support/widgets/contribution_modal.dart';

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({Key? key}) : super(key: key);

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  final _browseService = BrowseService(FirebaseFirestore.instance, FirebaseAuth.instance);
  final _scrollController = ScrollController();
  
  List<BetPreview> _bets = [];
  List<String> _categories = [];
  String? _selectedCategory;
  String? _selectedStatus;
  bool _isLoading = false;
  bool _hasMore = true;
  DocumentSnapshot? _lastDocument;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final categories = await _browseService.getCategories();
      final bets = await _browseService.getPublicBets(
        category: _selectedCategory,
        status: _selectedStatus,
      );

      setState(() {
        _categories = categories;
        _bets = bets;
        _lastDocument = bets.isNotEmpty
            ? FirebaseFirestore.instance.collection('bets').doc(bets.last.id).get() as DocumentSnapshot<Object?>
            : null;
        _hasMore = bets.length >= 20;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore || _lastDocument == null) return;

    setState(() => _isLoading = true);

    try {
      final bets = await _browseService.getPublicBets(
        category: _selectedCategory,
        status: _selectedStatus,
        lastDocument: _lastDocument,
      );

      setState(() {
        _bets.addAll(bets);
        _lastDocument = bets.isNotEmpty
            ? FirebaseFirestore.instance.collection('bets').doc(bets.last.id).get() as DocumentSnapshot<Object?>
            : null;
        _hasMore = bets.length >= 20;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  void _handleCopy(BetPreview bet) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PlaceBetScreen(),
      ),
    );
  }

  void _handleContribute(BetPreview bet) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => ContributionModal(
        betId: bet.id,
        bet: bet.toMap(),
      ),
    );
  }

  void _handleTap(BetPreview bet) {
    // TODO: Navigate to bet details screen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Browse Bets'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_categories.isNotEmpty)
            Container(
              height: 48.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: EdgeInsets.only(right: 8.w),
                      child: FilterChip(
                        label: const Text('All'),
                        selected: _selectedCategory == null,
                        onSelected: (selected) {
                          setState(() => _selectedCategory = null);
                          _loadInitialData();
                        },
                      ),
                    );
                  }
                  final category = _categories[index - 1];
                  return Padding(
                    padding: EdgeInsets.only(right: 8.w),
                    child: FilterChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      onSelected: (selected) {
                        setState(() => _selectedCategory = selected ? category : null);
                        _loadInitialData();
                      },
                    ),
                  );
                },
              ),
            ),
          Expanded(
            child: _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Error loading bets',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          _error!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.error,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16.h),
                        ElevatedButton(
                          onPressed: _loadInitialData,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : _bets.isEmpty && !_isLoading
                    ? Center(
                        child: Text(
                          'No bets found',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadInitialData,
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: EdgeInsets.all(16.w),
                          itemCount: _bets.length + (_hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == _bets.length) {
                              return Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16.w),
                                  child: const CircularProgressIndicator(),
                                ),
                              );
                            }

                            final bet = _bets[index];
                            return Padding(
                              padding: EdgeInsets.only(bottom: 16.h),
                              child: BetCard(
                                bet: bet,
                                onTap: () => _handleTap(bet),
                                onCopy: () => _handleCopy(bet),
                                onContribute: () => _handleContribute(bet),
                                isLoading: _isLoading,
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Bets'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Status'),
              trailing: DropdownButton<String>(
                value: _selectedStatus,
                items: const [
                  DropdownMenuItem(
                    value: null,
                    child: Text('All'),
                  ),
                  DropdownMenuItem(
                    value: 'active',
                    child: Text('Active'),
                  ),
                  DropdownMenuItem(
                    value: 'completed',
                    child: Text('Completed'),
                  ),
                  DropdownMenuItem(
                    value: 'failed',
                    child: Text('Failed'),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _selectedStatus = value);
                  Navigator.pop(context);
                  _loadInitialData();
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _selectedStatus = null;
                _selectedCategory = null;
              });
              Navigator.pop(context);
              _loadInitialData();
            },
            child: const Text('Clear All'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
} 