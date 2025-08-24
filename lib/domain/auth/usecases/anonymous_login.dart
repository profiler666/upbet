import 'package:firebase_auth/firebase_auth.dart';
import 'package:upbet/core/utils/error_handling.dart';

/// Use case for anonymous user login
class AnonymousLoginUseCase {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Sign in anonymously
  Future<UserCredential> execute() async {
    try {
      final credential = await _auth.signInAnonymously();
      return credential;
    } catch (e) {
      throw AppError.network('Failed to sign in anonymously: $e');
    }
  }
} 