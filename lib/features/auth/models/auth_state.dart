import 'package:firebase_auth/firebase_auth.dart';

enum AuthStatus {
  initial,
  authenticated,
  unauthenticated,
  loading,
  error,
}

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? error;
  final bool isProfileComplete;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.error,
    this.isProfileComplete = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? error,
    bool? isProfileComplete,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error ?? this.error,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
    );
  }

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isAnonymous => user?.isAnonymous ?? false;
  String get displayName => user?.displayName ?? 'Anonymous';
  String? get photoUrl => user?.photoURL;
  String get uid => user?.uid ?? '';
} 