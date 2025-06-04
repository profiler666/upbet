import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/error_handling.dart';

/// Base API client for Firebase operations
class ApiClient {
  final FirebaseFirestore _firestore;

  ApiClient(this._firestore);

  /// Get a document from Firestore
  Future<DocumentSnapshot> getDocument(String collection, String documentId) async {
    try {
      return await _firestore.collection(collection).doc(documentId).get();
    } catch (e) {
      throw AppError(
        message: 'Failed to get document',
        type: ErrorType.network,
        originalError: e,
      );
    }
  }

  /// Get a collection from Firestore
  Future<QuerySnapshot> getCollection(String collection) async {
    try {
      return await _firestore.collection(collection).get();
    } catch (e) {
      throw AppError(
        message: 'Failed to get collection',
        type: ErrorType.network,
        originalError: e,
      );
    }
  }

  /// Add a document to Firestore
  Future<DocumentReference> addDocument(String collection, Map<String, dynamic> data) async {
    try {
      return await _firestore.collection(collection).add(data);
    } catch (e) {
      throw AppError(
        message: 'Failed to add document',
        type: ErrorType.network,
        originalError: e,
      );
    }
  }

  /// Update a document in Firestore
  Future<void> updateDocument(String collection, String documentId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(collection).doc(documentId).update(data);
    } catch (e) {
      throw AppError(
        message: 'Failed to update document',
        type: ErrorType.network,
        originalError: e,
      );
    }
  }

  /// Set a document in Firestore (create or overwrite)
  Future<void> setDocument(String collection, String documentId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(collection).doc(documentId).set(data);
    } catch (e) {
      throw AppError(
        message: 'Failed to set document',
        type: ErrorType.network,
        originalError: e,
      );
    }
  }

  /// Stream a document from Firestore
  Stream<DocumentSnapshot> streamDocument(String collection, String documentId) {
    return _firestore.collection(collection).doc(documentId).snapshots();
  }

  /// Stream a collection from Firestore
  Stream<QuerySnapshot> streamCollection(String collection) {
    return _firestore.collection(collection).snapshots();
  }

  /// Placeholder for current user ID (should be provided by domain/auth layer)
  String? get currentUserId => throw UnimplementedError('currentUserId should be provided by the domain/auth layer, not core.');
} 