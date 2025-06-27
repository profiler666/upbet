import 'package:betpot/core/utils/error_handling.dart';
import '../models/auth_state.dart';
import '../repositories/auth_repository.dart';
import '../../user/repositories/user_repository.dart';
import '../../user/models/user.dart' as user;
import '../../../user/services/anon_profile_picker.dart';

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
      var userProfile = await _userRepository.getUser(authState.firebaseUser!.uid);
      if (userProfile == null) {
        // Create the user profile with consistent structure
        try {
          final now = DateTime.now();
          final anonProfile = await AnonProfilePicker.getRandomProfile();
          final newUser = user.User(
            id: authState.firebaseUser!.uid,
            username: 'user_${authState.firebaseUser!.uid.substring(0, 8)}',
            displayName: anonProfile['displayName'],
            photoUrl: anonProfile['avatarUrl'],
            avatarUrl: anonProfile['avatarUrl'] ?? 'https://ui-avatars.com/api/?name=User&background=random',
            accountType: user.AccountType.guest,
            friendCount: 0,
            karmaPoints: 0,
            createdAt: now,
            lastActive: now,
            updatedAt: now,
          );
          await _userRepository.createUser(newUser);
          userProfile = newUser;
        } catch (e) {
          throw AppError.state('Failed to create user profile after anonymous sign in: $e');
        }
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
      var userProfile = await _userRepository.getUser(authState.firebaseUser!.uid);
      if (userProfile == null) {
        // Create the user profile with consistent structure
        try {
          final now = DateTime.now();
          final firebaseUser = authState.firebaseUser!;
          final newUser = user.User(
            id: firebaseUser.uid,
            username: 'user_${firebaseUser.uid.substring(0, 8)}',
            displayName: firebaseUser.displayName ?? 'User',
            photoUrl: firebaseUser.photoURL,
            avatarUrl: firebaseUser.photoURL ?? 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(firebaseUser.displayName ?? 'User')}&background=random',
            accountType: user.AccountType.google,
            friendCount: 0,
            karmaPoints: 0,
            createdAt: now,
            lastActive: now,
            updatedAt: now,
          );
          await _userRepository.createUser(newUser);
          userProfile = newUser;
        } catch (e) {
          throw AppError.state('Failed to create user profile after Google sign in: $e');
        }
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