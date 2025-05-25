import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:betpot/features/home/presentation/screens/home_screen.dart';
import 'package:flutter/foundation.dart';

class JoinBetScreen extends StatefulWidget {
  const JoinBetScreen({super.key});

  @override
  State<JoinBetScreen> createState() => _JoinBetScreenState();
}

class _JoinBetScreenState extends State<JoinBetScreen> {
  final _codeController = TextEditingController();
  Map<String, dynamic>? _betData;
  String? _betId;
  String? _error;
  bool _loading = false;
  bool _joined = false;

  Future<void> _findBet() async {
    setState(() {
      _loading = true;
      _error = null;
      _betData = null;
      _betId = null;
    });
    try {
      final query = await FirebaseFirestore.instance
          .collection('bets')
          .where('inviteCode', isEqualTo: _codeController.text.trim())
          .limit(1)
          .get();
      if (query.docs.isEmpty) {
        setState(() {
          _error = 'No bet found for this code.';
        });
        return;
      }
      final doc = query.docs.first;
      final data = doc.data();
      final user = FirebaseAuth.instance.currentUser;
      final participantId = data['participantId'] as String? ?? '';
      final creatorId = data['creatorId'] as String? ?? '';
      if (participantId.isNotEmpty && participantId != user?.uid) {
        setState(() {
          _error = 'This bet has already been joined by someone else.';
        });
        return;
      }
      if (user != null && user.uid == creatorId && !kDebugMode) {
        setState(() {
          _error = 'You cannot join your own bet.';
        });
        return;
      }
      setState(() {
        _betData = data;
        _betId = doc.id;
      });
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _joinBet() async {
    if (_betId == null || _betData == null) return;
    setState(() { _loading = true; _error = null; });
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Not signed in');
      await FirebaseFirestore.instance.collection('bets').doc(_betId).update({
        'participantId': user.uid,
        'status': 'active',
      });
      setState(() { _joined = true; });
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen(initialTab: 1)),
        (route) => false,
      );
    } catch (e) {
      setState(() { _error = 'Failed to join bet: $e'; });
    } finally {
      setState(() { _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Join a Bet')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _codeController,
              decoration: const InputDecoration(
                labelText: 'Invite Code',
                hintText: 'e.g. dramatic-cookie-827',
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loading ? null : _findBet,
              child: _loading ? const CircularProgressIndicator() : const Text('Find Bet'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            if (_betData != null) ...[
              const SizedBox(height: 24),
              Text('Challenge: ${_betData!['challengeText']}', style: Theme.of(context).textTheme.titleLarge),
              Text('Category: ${_betData!['category']}', style: Theme.of(context).textTheme.bodyLarge),
              Text('Frequency: ${_betData!['frequency']}', style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loading ? null : _joinBet,
                child: const Text('Join Bet'),
              ),
            ],
            if (_joined) ...[
              const SizedBox(height: 24),
              Text('You have joined the bet! You can now check in.', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            ],
          ],
        ),
      ),
    );
  }
} 