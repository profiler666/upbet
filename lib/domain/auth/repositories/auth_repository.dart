import '../models/auth_state.dart';

/// Repository interface for authentication operations
abstract class AuthRepository {
  /// Get the current authentication state
  Future<AuthState> getAuthState();

  /// Sign in anonymously
  Future<AuthState> signInAnonymously();

  /// Sign in with Google
  Future<AuthState> signInWithGoogle();

  /// Sign out the current user
  Future<void> signOut();

  /// Delete the current user's account
  Future<void> deleteAccount();
} 