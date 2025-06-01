import 'package:cloud_firestore/cloud_firestore.dart';

/// Utility functions for Firestore operations
class FirestoreUtils {
  /// Convert a DateTime to a Firestore Timestamp
  static Timestamp toTimestamp(DateTime dateTime) {
    return Timestamp.fromDate(dateTime);
  }

  /// Convert a Firestore Timestamp to a DateTime
  static DateTime fromTimestamp(Timestamp timestamp) {
    return timestamp.toDate();
  }

  /// Convert a nullable Firestore Timestamp to a nullable DateTime
  static DateTime? fromTimestampNullable(Timestamp? timestamp) {
    return timestamp?.toDate();
  }

  /// Get a server timestamp
  static FieldValue serverTimestamp() {
    return FieldValue.serverTimestamp();
  }

  /// Create a document reference
  static DocumentReference docRef(FirebaseFirestore firestore, String collection, String id) {
    return firestore.collection(collection).doc(id);
  }

  /// Create a collection reference
  static CollectionReference collectionRef(FirebaseFirestore firestore, String collection) {
    return firestore.collection(collection);
  }
} 