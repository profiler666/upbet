import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/auth_state.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  AuthState _state = const AuthState();
  bool _isLoading = false;

  AuthProvider(this._authService) {
    _init();
  }

  AuthState get state => _state;
  bool get isLoading => _isLoading;

  void _init() {
    _authService.authStateChanges.listen((User? user) async {
      if (user == null) {
        _state = const AuthState(status: AuthStatus.unauthenticated);
      } else {
        final isProfileComplete = await _authService.isProfileComplete();
        _state = AuthState(
          status: AuthStatus.authenticated,
          user: user,
          isProfileComplete: isProfileComplete,
        );
      }
      notifyListeners();
    });
  }

  Future<void> signInAnonymously() async {
    _setLoading(true);
    try {
      await _authService.signInAnonymously();
    } catch (e) {
      _state = AuthState(
        status: AuthStatus.error,
        error: e.toString(),
      );
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signInWithGoogle() async {
    _setLoading(true);
    try {
      await _authService.signInWithGoogle();
    } catch (e) {
      _state = AuthState(
        status: AuthStatus.error,
        error: e.toString(),
      );
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authService.signOut();
    } catch (e) {
      _state = AuthState(
        status: AuthStatus.error,
        error: e.toString(),
      );
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateProfile({
    String? displayName,
    String? photoURL,
  }) async {
    _setLoading(true);
    try {
      await _authService.updateProfile(
        displayName: displayName,
        photoURL: photoURL,
      );
      
      final isProfileComplete = await _authService.isProfileComplete();
      _state = _state.copyWith(isProfileComplete: isProfileComplete);
    } catch (e) {
      _state = AuthState(
        status: AuthStatus.error,
        error: e.toString(),
      );
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) {
      _state = _state.copyWith(status: AuthStatus.loading);
    }
    notifyListeners();
  }
} 