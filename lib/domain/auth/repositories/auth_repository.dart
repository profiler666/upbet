import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:upbet/core/enums/app_enums.dart';

/// Interface for authentication operations
abstract class AuthRepository {
  /// Get current authentication state
  Future<AuthState> getAuthState();

  /// Sign in anonymously
  Future<UserCredential> signInAnonymously();

  /// Sign in with Google
  Future<UserCredential> signInWithGoogle();

  /// Sign out current user
  Future<void> signOut();

  /// Get current Firebase user
  User? getCurrentUser();

  /// Check if user is signed in
  bool get isSignedIn;
}

/// Authentication state model
class AuthState {
  final User? firebaseUser;
  final AppAuthProvider provider;
  final bool isAuthenticated;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.firebaseUser,
    required this.provider,
    required this.isAuthenticated,
    this.isLoading = false,
    this.error,
  });

  /// Create unauthenticated state
  factory AuthState.unauthenticated() {
    return const AuthState(
      provider: AppAuthProvider.anonymous,
      isAuthenticated: false,
    );
  }

  /// Create loading state
  factory AuthState.loading() {
    return const AuthState(
      provider: AppAuthProvider.anonymous,
      isAuthenticated: false,
      isLoading: true,
    );
  }

  /// Create error state
  factory AuthState.error(String message) {
    return const AuthState(
      provider: AppAuthProvider.anonymous,
      isAuthenticated: false,
      error: '',
    ).copyWith(error: message);
  }

  /// Create authenticated state
  factory AuthState.authenticated(User user, AppAuthProvider provider) {
    return AuthState(
      firebaseUser: user,
      provider: provider,
      isAuthenticated: true,
    );
  }

  /// Create a copy with updated fields
  AuthState copyWith({
    User? firebaseUser,
    AppAuthProvider? provider,
    bool? isAuthenticated,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      firebaseUser: firebaseUser ?? this.firebaseUser,
      provider: provider ?? this.provider,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
} 