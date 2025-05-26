import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import '../services/checkin_service.dart';
import '../utils/checkin_window_utils.dart';

class CheckinScreen extends StatefulWidget {
  const CheckinScreen({super.key});

  @override
  State<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends State<CheckinScreen> {
  final _checkinService = CheckinService();
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _activeBets = [];
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _loadBets();
    // Refresh every 30 seconds to keep times accurate
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) => _loadBets());
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadBets() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final bets = await _checkinService.getActiveBets();
      if (!mounted) return;

      // Sort bets by next check-in window deadline
      bets.sort((a, b) {
        final aTime = a['nextCheckinTime'] as String;
        final bTime = b['nextCheckinTime'] as String;
        
        // If either bet has ended window, sort it to the end
        if (aTime == 'Window ended') return 1;
        if (bTime == 'Window ended') return -1;
        
        // Otherwise sort by time remaining
        return aTime.compareTo(bTime);
      });

      setState(() {
        _activeBets = bets;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load active bets';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleCheckin(String betId) async {
    try {
      await _checkinService.addCheckin(betId: betId, usedJoker: false);
      await _loadBets(); // Refresh the list
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Check-in successful')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error checking in: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Check-ins'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBets,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadBets,
        child: _isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(),
                    SizedBox(height: 16.h),
                    Text(
                      'Loading active bets...',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              )
            : _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48.w,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          _error!,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        TextButton(
                          onPressed: _loadBets,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : _activeBets.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 48.w,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'No active bets to check in',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.all(16.w),
                        itemCount: _activeBets.length,
                        itemBuilder: (context, index) {
                          final bet = _activeBets[index];
                          final isCheckedIn = bet['hasCheckedIn'] as bool;
                          final isWindowActive = bet['isWindowActive'] as bool;
                          final canCheckIn = isWindowActive && !isCheckedIn;

                          return Card(
                            child: Padding(
                              padding: EdgeInsets.all(16.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              bet['challengeText'] as String,
                                              style: Theme.of(context).textTheme.titleMedium,
                                            ),
                                            SizedBox(height: 4.h),
                                            Text(
                                              bet['category'] as String,
                                              style: Theme.of(context).textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (bet['streak'] as int > 0)
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8.w,
                                            vertical: 4.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Theme.of(context).colorScheme.primaryContainer,
                                            borderRadius: BorderRadius.circular(12.r),
                                          ),
                                          child: Text(
                                            '🔥 ${bet['streak']}',
                                            style: TextStyle(
                                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  SizedBox(height: 12.h),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        bet['nextCheckinTime'] as String,
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: canCheckIn
                                              ? Theme.of(context).colorScheme.primary
                                              : Theme.of(context).colorScheme.onSurface,
                                        ),
                                      ),
                                      FilledButton(
                                        onPressed: canCheckIn
                                            ? () => _handleCheckin(bet['id'] as String)
                                            : null,
                                        child: const Text('Done'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
      ),
    );
  }
} 