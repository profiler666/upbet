import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../providers/checkin_provider.dart';
import '../../domain/models/checkin_bet.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'dart:async';

class CheckinScreen extends StatefulWidget {
  const CheckinScreen({super.key});

  @override
  State<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends State<CheckinScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Load bets when screen is first shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CheckinProvider>().loadBets();
    });
    // Refresh every minute to update countdowns
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            floating: true,
            snap: true,
            title: const Text('Check-ins'),
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Active'),
                Tab(text: 'Missed'),
                Tab(text: 'History'),
              ],
            ),
          ),
        ],
        body: Consumer<CheckinProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (provider.error != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(provider.error!, style: TextStyle(color: Colors.red[700])),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => provider.loadBets(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            return TabBarView(
              controller: _tabController,
              children: [
                _buildBetList(provider.activeBets, provider),
                _buildBetList(provider.missedBets, provider),
                _buildBetList([...provider.completedBets, ...provider.failedBets], provider),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBetList(List<CheckinBet> bets, CheckinProvider provider) {
    if (bets.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 64.w,
              color: Colors.grey[400],
            ),
            SizedBox(height: 16.h),
            Text(
              'No bets to show',
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: bets.length,
      itemBuilder: (context, index) {
        final bet = bets[index];
        return _BetCard(
          bet: bet,
          onCheckIn: () => _handleCheckIn(bet, provider),
        );
      },
    );
  }

  Future<void> _handleCheckIn(CheckinBet bet, CheckinProvider provider) async {
    final success = await provider.checkIn(bet.id);
    if (!mounted) return;
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8.w),
              const Text('Check-in successful!'),
            ],
          ),
          backgroundColor: Colors.green[700],
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to check in'),
          backgroundColor: Colors.red[700],
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

class _BetCard extends StatelessWidget {
  final CheckinBet bet;
  final VoidCallback onCheckIn;

  const _BetCard({
    required this.bet,
    required this.onCheckIn,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 16.h),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bet.challengeText,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              bet.category,
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              bet.frequency,
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(context),
              ],
            ),
            SizedBox(height: 16.h),
            _buildCountdown(context),
            SizedBox(height: 16.h),
            _buildProgressBar(context),
            SizedBox(height: 16.h),
            Row(
              children: [
                _buildStat(
                  context,
                  Icons.local_fire_department,
                  '${bet.streakCount}',
                  Colors.orange,
                ),
                SizedBox(width: 16.w),
                _buildJokerStat(context),
                SizedBox(width: 16.w),
                _buildStat(
                  context,
                  Icons.savings,
                  '\$${bet.piggyBankTotal}',
                  Colors.green,
                ),
                SizedBox(width: 16.w),
                _buildStat(
                  context,
                  Icons.card_giftcard,
                  '${bet.giftBoxCount}',
                  Colors.blue,
                ),
              ],
            ),
            if (bet.canCheckIn) ...[
              SizedBox(height: 16.h),
              ElevatedButton.icon(
                onPressed: onCheckIn,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Check in'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 48.h),
                ),
              ),
            ],
            if (bet.lastCheckIn != null) ...[
              SizedBox(height: 8.h),
              Text(
                'Last check-in: ${timeago.format(bet.lastCheckIn!)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCountdown(BuildContext context) {
    final isMissed = bet.timeLeft.isNegative;
    final willFail = isMissed && bet.jokersLeft <= 0;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: willFail ? Colors.red.withOpacity(0.1) : 
               isMissed ? Colors.orange.withOpacity(0.1) : 
               Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            willFail ? Icons.error_outline : 
            isMissed ? Icons.timer_off : 
            Icons.timer,
            size: 20.w,
            color: willFail ? Colors.red : 
                   isMissed ? Colors.orange : 
                   Colors.blue,
          ),
          SizedBox(width: 8.w),
          Text(
            willFail ? 'Failed' :
            isMissed ? 'Missed (${bet.jokersLeft} jokers left)' :
            'Next check-in in ${bet.formattedTimeLeft}',
            style: TextStyle(
              color: willFail ? Colors.red : 
                     isMissed ? Colors.orange : 
                     Colors.blue,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJokerStat(BuildContext context) {
    final hasJokers = bet.jokersLeft > 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.style,
          size: 20.w,
          color: hasJokers ? Colors.purple : Colors.grey,
        ),
        SizedBox(width: 4.w),
        Text(
          '${bet.jokersLeft}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: hasJokers ? Colors.purple : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    Color color;
    String text;
    IconData icon;

    if (bet.isFailed || (bet.isMissed && bet.jokersLeft <= 0)) {
      color = Colors.red;
      text = 'Failed';
      icon = Icons.error_outline;
    } else if (bet.isMissed) {
      color = Colors.orange;
      text = 'Missed';
      icon = Icons.warning_amber_rounded;
    } else if (bet.hasCheckedIn) {
      color = Colors.green;
      text = 'Checked in';
      icon = Icons.check_circle;
    } else {
      color = Colors.blue;
      text = 'Active';
      icon = Icons.timer;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16.w, color: color),
          SizedBox(width: 4.w),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Progress',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              '${bet.progressPercent.toStringAsFixed(0)}%',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: bet.progressPercent / 100,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(
              bet.isFailed ? Colors.red : Colors.green,
            ),
            minHeight: 8.h,
          ),
        ),
      ],
    );
  }

  Widget _buildStat(BuildContext context, IconData icon, String value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20.w, color: color),
        SizedBox(width: 4.w),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
} 