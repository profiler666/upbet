import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Simple Firebase API client for Upbet
class FirebaseApiClient {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get Firestore instance
  FirebaseFirestore get firestore => _firestore;

  /// Get Auth instance
  FirebaseAuth get auth => _auth;

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Check if user is authenticated
  bool get isAuthenticated => _auth.currentUser != null;
} 