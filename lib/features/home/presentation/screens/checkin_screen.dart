import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:betpot/core/utils/checkin_window_utils.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text('Sign in to see your bets.'));
    }
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('bets')
          .where('participantId', isEqualTo: user.uid)
          .orderBy('startDate', descending: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final bets = snapshot.data!.docs;
        if (bets.isEmpty) return const Center(child: Text('No bets.'));
        return ListView.builder(
          itemCount: bets.length,
          itemBuilder: (context, index) {
            final data = bets[index].data() as Map<String, dynamic>;
            final betId = bets[index].id;
            final streak = data['streakCount'] ?? 0;
            final jokers = data['jokerCount'] ?? 0;
            final startDate = (data['startDate'] as Timestamp).toDate();
            final endDate = (data['endDate'] as Timestamp).toDate();
            final frequency = data['frequency'] as String;
            final now = DateTime.now();

            return FutureBuilder<QuerySnapshot>(
              future: FirebaseFirestore.instance
                  .collection('bets')
                  .doc(betId)
                  .collection('checkins')
                  .where('userId', isEqualTo: user.uid)
                  .get(),
              builder: (context, checkinSnap) {
                if (!checkinSnap.hasData) return const SizedBox.shrink();
                final checkins = checkinSnap.data!.docs.map((d) => d.data() as Map<String, dynamic>).toList();
                // Calculate all check-in windows
                final List<DateTime> windowEnds = [];
                DateTime windowStart = startDate;
                while (windowStart.isBefore(endDate)) {
                  final windowEnd = CheckinWindowUtils.currentWindowEnd(
                    startDate: Timestamp.fromDate(startDate),
                    frequency: frequency,
                    now: windowStart,
                  );
                  windowEnds.add(windowEnd);
                  windowStart = windowEnd;
                }
                // For each window, check if there is a check-in
                int jokersLeft = jokers;
                bool failed = false;
                for (final windowEnd in windowEnds) {
                  if (windowEnd.isAfter(now)) break; // Don't check future windows
                  final windowStart = CheckinWindowUtils.currentWindowStart(
                    startDate: Timestamp.fromDate(startDate),
                    frequency: frequency,
                    now: windowEnd.subtract(const Duration(seconds: 1)),
                  );
                  final checkedIn = checkins.any((c) {
                    final t = (c['timestamp'] as Timestamp).toDate();
                    return t.isAfter(windowStart) && t.isBefore(windowEnd);
                  });
                  if (!checkedIn) {
                    if (jokersLeft > 0) {
                      jokersLeft--;
                    } else {
                      failed = true;
                      break;
                    }
                  }
                }
                // Current window
                final currentWindowEnd = CheckinWindowUtils.currentWindowEnd(
                  startDate: Timestamp.fromDate(startDate),
                  frequency: frequency,
                  now: now,
                );
                final currentWindowStart = CheckinWindowUtils.currentWindowStart(
                  startDate: Timestamp.fromDate(startDate),
                  frequency: frequency,
                  now: now,
                );
                final hasCheckedIn = checkins.any((c) {
                  final t = (c['timestamp'] as Timestamp).toDate();
                  return t.isAfter(currentWindowStart) && t.isBefore(currentWindowEnd);
                });
                // Calculate percent complete
                final totalWindows = windowEnds.length;
                final percent = ((checkins.length / totalWindows) * 100).clamp(0, 100).toInt();
                return Card(
                  margin: const EdgeInsets.all(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(data['challengeText'] ?? '', style: Theme.of(context).textTheme.titleLarge),
                            const Spacer(),
                            if (failed)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text('Failed', style: TextStyle(color: Colors.red)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: percent / 100,
                          minHeight: 8,
                          backgroundColor: Colors.grey[200],
                          valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
                        ),
                        const SizedBox(height: 4),
                        Text('$percent% complete'),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.local_fire_department, color: Colors.orange, size: 22),
                            const SizedBox(width: 4),
                            Text('$streak'),
                            const SizedBox(width: 16),
                            const Icon(Icons.style, color: Colors.purple, size: 22),
                            const SizedBox(width: 4),
                            Text('$jokersLeft'),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text('Time left: '
                          '${currentWindowEnd.difference(now).isNegative ? '00:00:00' : currentWindowEnd.difference(now).toString().split('.').first}'),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            if (failed)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text('Failed', style: TextStyle(color: Colors.red)),
                              )
                            else if (hasCheckedIn)
                              ElevatedButton(
                                onPressed: null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey[300],
                                  foregroundColor: Colors.grey[600],
                                ),
                                child: const Text('Checked in'),
                              )
                            else
                              ElevatedButton(
                                onPressed: () async {
                                  await FirebaseFirestore.instance
                                      .collection('bets')
                                      .doc(betId)
                                      .collection('checkins')
                                      .add({
                                    'userId': user.uid,
                                    'timestamp': Timestamp.now(),
                                  });
                                  await FirebaseFirestore.instance
                                      .collection('bets')
                                      .doc(betId)
                                      .update({'streakCount': streak + 1});
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Check-in successful!')),
                                  );
                                  setState(() {});
                                },
                                child: const Text('Done'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
