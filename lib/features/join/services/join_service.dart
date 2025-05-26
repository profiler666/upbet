import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import '../models/invite_data.dart';

@injectable
class JoinService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  JoinService(this._firestore, this._auth);

  // Get bet details by invite code
  Future<InviteData> getBetByInviteCode(String inviteCode) async {
    final betQuery = await _firestore
        .collection('bets')
        .where('inviteCode', isEqualTo: inviteCode)
        .where('status', isEqualTo: 'pending')
        .get();

    if (betQuery.docs.isEmpty) {
      throw Exception('Invalid or expired invite code');
    }

    final betData = betQuery.docs.first.data();
    return InviteData.fromMap(betData);
  }

  // Join a bet using invite code
  Future<void> joinBet(String inviteCode) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User must be signed in to join a bet');
    }

    final betQuery = await _firestore
        .collection('bets')
        .where('inviteCode', isEqualTo: inviteCode)
        .where('status', isEqualTo: 'pending')
        .get();

    if (betQuery.docs.isEmpty) {
      throw Exception('Invalid or expired invite code');
    }

    final betDoc = betQuery.docs.first;
    final betData = betDoc.data();

    // Allow self-join for testing: if user is creator, allow joining
    final isSelfJoin = betData['creatorId'] == user.uid;

    // Check if user is already a participant
    if (betData['participantId'] == user.uid) {
      throw Exception('You are already a participant in this bet');
    }

    // Calculate start and end dates
    final now = DateTime.now();
    final durationInDays = betData['durationInDays'] as int;
    final endDate = now.add(Duration(days: durationInDays));

    // Update bet with participant and start date
    await betDoc.reference.update({
      'participantId': user.uid,
      'status': 'active',
      'startDate': now,
      'endDate': endDate,
    });

    // Create a check-in record for the participant
    final checkinRef = _firestore.collection('checkins').doc();
    await checkinRef.set({
      'id': checkinRef.id,
      'betId': betDoc.id,
      'userId': user.uid,
      'timestamp': Timestamp.now(),
      'usedJoker': false,
      'inGracePeriod': false,
    });

    // Update bet's checkins array
    await betDoc.reference.update({
      'checkins': FieldValue.arrayUnion([checkinRef.id]),
    });

    // Add both users as friends (creator and participant)
    await _addFriends(betData['creatorId'], user.uid);
  }

  // Add both users as friends in Firestore
  Future<void> _addFriends(String userA, String userB) async {
    final usersRef = _firestore.collection('users');
    await usersRef.doc(userA).set({
      'friends': FieldValue.arrayUnion([userB])
    }, SetOptions(merge: true));
    await usersRef.doc(userB).set({
      'friends': FieldValue.arrayUnion([userA])
    }, SetOptions(merge: true));
  }

  // Get user's active bets
  Future<List<InviteData>> getUserActiveBets() async {
    final user = _auth.currentUser;
    if (user == null) return [];

    final betsQuery = await _firestore
        .collection('bets')
        .where('participantId', isEqualTo: user.uid)
        .where('status', isEqualTo: 'active')
        .get();

    return betsQuery.docs
        .map((doc) => InviteData.fromMap(doc.data()))
        .toList();
  }

  // Get user's pending invites
  Future<List<InviteData>> getUserPendingInvites() async {
    final user = _auth.currentUser;
    if (user == null) return [];

    final betsQuery = await _firestore
        .collection('bets')
        .where('inviteCode', isNull: false)
        .where('status', isEqualTo: 'pending')
        .get();

    return betsQuery.docs
        .map((doc) => InviteData.fromMap(doc.data()))
        .toList();
  }
} 