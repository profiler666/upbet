import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import '../models/bet_preview.dart';

@injectable
class BrowseService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  BrowseService(this._firestore, this._auth);

  // Get public bets with optional filters
  Future<List<BetPreview>> getPublicBets({
    String? category,
    String? status,
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    Query query = _firestore
        .collection('bets')
        .where('isPublic', isEqualTo: true)
        .orderBy('startDate', descending: true);

    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }

    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    final snapshot = await query.limit(limit).get();
    
    // Get creator names for the bets
    final creatorIds = snapshot.docs
        .map((doc) => doc.data() as Map<String, dynamic>)
        .map((data) => data['creatorId'] as String)
        .toSet();

    final userDocs = await Future.wait(
      creatorIds.map((id) => _firestore.collection('users').doc(id).get()),
    );

    final userNames = {
      for (var doc in userDocs)
        doc.id: doc.data()?['displayName'] as String? ?? 'Anonymous'
    };

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      data['id'] = doc.id;
      data['creatorName'] = userNames[data['creatorId']];
      return BetPreview.fromMap(data);
    }).toList();
  }

  // Get available categories
  Future<List<String>> getCategories() async {
    final snapshot = await _firestore
        .collection('bets')
        .where('isPublic', isEqualTo: true)
        .get();

    return snapshot.docs
        .map((doc) => doc.data()['category'] as String)
        .toSet()
        .toList()
      ..sort();
  }

  // Get trending bets (most participants)
  Future<List<BetPreview>> getTrendingBets({int limit = 5}) async {
    final snapshot = await _firestore
        .collection('bets')
        .where('isPublic', isEqualTo: true)
        .where('status', isEqualTo: 'active')
        .orderBy('participantCount', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => BetPreview.fromMap({...doc.data(), 'id': doc.id}))
        .toList();
  }

  // Get user's contributed bets
  Future<List<BetPreview>> getUserContributedBets() async {
    final user = _auth.currentUser;
    if (user == null) return [];

    final contributionsSnapshot = await _firestore
        .collection('contributions')
        .where('userId', isEqualTo: user.uid)
        .get();

    final betIds = contributionsSnapshot.docs
        .map((doc) => doc.data()['betId'] as String)
        .toSet();

    if (betIds.isEmpty) return [];

    final betsSnapshot = await _firestore
        .collection('bets')
        .where(FieldPath.documentId, whereIn: betIds.toList())
        .get();

    return betsSnapshot.docs
        .map((doc) => BetPreview.fromMap({...doc.data(), 'id': doc.id}))
        .toList();
  }

  // Get bet details for preview
  Future<BetPreview?> getBetDetails(String betId) async {
    final doc = await _firestore.collection('bets').doc(betId).get();
    if (!doc.exists) return null;

    final data = doc.data()!;
    final creatorDoc = await _firestore
        .collection('users')
        .doc(data['creatorId'] as String)
        .get();

    return BetPreview.fromMap({
      ...data,
      'id': doc.id,
      'creatorName': creatorDoc.data()?['displayName'] as String? ?? 'Anonymous',
    });
  }
} 