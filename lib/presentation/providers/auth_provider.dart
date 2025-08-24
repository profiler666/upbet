import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:upbet/domain/auth/repositories/auth_repository.dart';
import 'package:upbet/domain/auth/usecases/anonymous_login.dart';

/// Auth provider for managing authentication state
class AuthProvider extends ChangeNotifier {
  final AnonymousLoginUseCase _anonymousLoginUseCase = AnonymousLoginUseCase();
  
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  /// Initialize auth state
  Future<void> initialize() async {
    _setLoading(true);
    try {
      final auth = FirebaseAuth.instance;
      _user = auth.currentUser;
      
      // Listen to auth state changes
      auth.authStateChanges().listen((User? user) {
        _user = user;
        notifyListeners();
      });
    } catch (e) {
      _setError('Failed to initialize auth: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Sign in anonymously
  Future<void> signInAnonymously() async {
    _setLoading(true);
    _clearError();
    
    try {
      await _anonymousLoginUseCase.execute();
      // User will be set via authStateChanges listener
    } catch (e) {
      _setError('Failed to sign in anonymously: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Sign out
  Future<void> signOut() async {
    _setLoading(true);
    try {
      await FirebaseAuth.instance.signOut();
      _user = null;
    } catch (e) {
      _setError('Failed to sign out: $e');
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
} 