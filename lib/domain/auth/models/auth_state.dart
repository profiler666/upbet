import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

/// Type of authentication provider
enum AuthProvider {
  /// Anonymous authentication
  anonymous,

  /// Google authentication
  google,

  /// Email/password authentication
  emailPassword,
}

/// Represents the current authentication state
class AuthState {
  /// The Firebase Auth user
  final firebase_auth.User? firebaseUser;

  /// The authentication provider
  final AuthProvider? provider;

  /// Whether the user is authenticated
  final bool isAuthenticated;

  /// Whether the authentication is in progress
  final bool isLoading;

  /// Any error that occurred during authentication
  final String? error;

  /// Create a new instance of AuthState
  const AuthState({
    this.firebaseUser,
    this.provider,
    this.isAuthenticated = false,
    this.isLoading = false,
    this.error,
  });

  /// Create an unauthenticated state
  const AuthState.unauthenticated()
      : firebaseUser = null,
        provider = null,
        isAuthenticated = false,
        isLoading = false,
        error = null;

  /// Create a loading state
  const AuthState.loading()
      : firebaseUser = null,
        provider = null,
        isAuthenticated = false,
        isLoading = true,
        error = null;

  /// Create an error state
  const AuthState.error(String error)
      : firebaseUser = null,
        provider = null,
        isAuthenticated = false,
        isLoading = false,
        error = error;

  /// Create an authenticated state
  const AuthState.authenticated({
    required firebase_auth.User firebaseUser,
    required AuthProvider provider,
  })  : firebaseUser = firebaseUser,
        provider = provider,
        isAuthenticated = true,
        isLoading = false,
        error = null;

  /// Create a copy of this AuthState with some fields replaced
  AuthState copyWith({
    firebase_auth.User? firebaseUser,
    AuthProvider? provider,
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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthState &&
          runtimeType == other.runtimeType &&
          firebaseUser?.uid == other.firebaseUser?.uid &&
          provider == other.provider &&
          isAuthenticated == other.isAuthenticated &&
          isLoading == other.isLoading &&
          error == other.error;

  @override
  int get hashCode =>
      firebaseUser?.uid.hashCode ??
      0 ^
      provider.hashCode ^
      isAuthenticated.hashCode ^
      isLoading.hashCode ^
      error.hashCode;
} 