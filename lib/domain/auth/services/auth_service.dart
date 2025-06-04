import 'package:betpot/core/utils/error_handling.dart';
import '../models/auth_state.dart';
import '../repositories/auth_repository.dart';
import '../../user/repositories/user_repository.dart';
import '../../user/models/user.dart' as user;

/// Authentication service that coordinates between auth and user domains
class AuthService {
  final AuthRepository _authRepository;
  final UserRepository _userRepository;

  AuthService({
    required AuthRepository authRepository,
    required UserRepository userRepository,
  })  : _authRepository = authRepository,
        _userRepository = userRepository;

  /// Get the current authentication state
  Future<AuthState> getAuthState() => _authRepository.getAuthState();

  /// Sign in anonymously
  Future<AuthState> signInAnonymously() async {
    final authState = await _authRepository.signInAnonymously();
    if (authState.isAuthenticated) {
      // Profile creation is handled by FirestoreAuthRepository
      // We just need to ensure it exists
      final userProfile = await _userRepository.getUser(authState.firebaseUser!.uid);
      if (userProfile == null) {
        throw AppError.state(
          'User profile not created during anonymous sign in',
        );
      }
      // Update last active time
      await _userRepository.updateLastActive(authState.firebaseUser!.uid);
    }
    return authState;
  }

  /// Sign in with Google
  Future<AuthState> signInWithGoogle() async {
    final authState = await _authRepository.signInWithGoogle();
    if (authState.isAuthenticated) {
      // Profile creation/update is handled by FirestoreAuthRepository
      // We just need to ensure it exists
      final userProfile = await _userRepository.getUser(authState.firebaseUser!.uid);
      if (userProfile == null) {
        throw AppError.state(
          'User profile not created during Google sign in',
        );
      }
      // Update last active time
      await _userRepository.updateLastActive(authState.firebaseUser!.uid);
    }
    return authState;
  }

  /// Sign out
  Future<void> signOut() => _authRepository.signOut();

  /// Delete account
  Future<void> deleteAccount() async {
    final authState = await _authRepository.getAuthState();
    if (!authState.isAuthenticated) {
      throw AppError.permission('No user signed in');
    }

    // Delete account (this will also delete the user profile)
    await _authRepository.deleteAccount();
  }

  /// Get the current user profile
  Future<user.User?> getCurrentUserProfile() async {
    final authState = await _authRepository.getAuthState();
    if (!authState.isAuthenticated) return null;
    return _userRepository.getUser(authState.firebaseUser!.uid);
  }
} 