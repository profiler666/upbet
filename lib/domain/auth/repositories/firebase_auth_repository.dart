import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../user/models/user.dart' as user;
import '../../user/repositories/user_repository.dart';
import '../models/auth_state.dart';
import 'auth_repository.dart';
import '../../../core/utils/error_handling.dart';
import '../../../user/services/anon_profile_picker.dart';

/// Firebase implementation of AuthRepository
class FirestoreAuthRepository implements AuthRepository {
  final firebase_auth.FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final UserRepository _userRepository;
  final SharedPreferences _prefs;

  /// Create a new instance of FirestoreAuthRepository
  FirestoreAuthRepository({
    required UserRepository userRepository,
    required SharedPreferences prefs,
    firebase_auth.FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? firebase_auth.FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn(),
        _userRepository = userRepository,
        _prefs = prefs;

  /// Get the stored persistent anonymous UID
  String? _getStoredAnonymousUid() {
    return _prefs.getString('persistent_anonymous_uid');
  }

  /// Store the persistent anonymous UID
  Future<void> _storeAnonymousUid(String uid) async {
    await _prefs.setString('persistent_anonymous_uid', uid);
  }

  /// Clear the stored anonymous UID (when user signs in with Google)
  Future<void> _clearStoredAnonymousUid() async {
    await _prefs.remove('persistent_anonymous_uid');
  }

  @override
  Future<AuthState> getAuthState() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) {
      return const AuthState.unauthenticated();
    }

    // Determine the auth provider
    final provider = _getAuthProvider(firebaseUser);
    if (provider == null) {
      return const AuthState.error('Unknown auth provider');
    }

    return AuthState.authenticated(
      firebaseUser: firebaseUser,
      provider: provider,
    );
  }

  @override
  Future<AuthState> signInAnonymously() async {
    try {
      // Check if we have a stored anonymous UID
      String? storedUid = _getStoredAnonymousUid();
      
      if (storedUid != null) {
        // Try to sign in with the stored UID by checking if the user exists
        try {
          // Check if the user document exists in Firestore
          final existingUser = await _userRepository.getUser(storedUid);
          if (existingUser != null) {
            // The stored UID exists, we can use it
            // Note: Firebase Auth doesn't allow us to sign in with a specific UID,
            // so we'll create a new anonymous user but use the stored UID for the profile
            final firebaseUser = await _auth.signInAnonymously();
            
            // Create user profile using the stored UID
            await _createOrUpdateUserProfile(
              id: storedUid,
              accountType: user.AccountType.guest,
            );

            return AuthState.authenticated(
              firebaseUser: firebaseUser.user!,
              provider: AuthProvider.anonymous,
            );
          }
        } catch (e) {
          // If there's an error, fall back to creating a new anonymous user
          print('Error using stored UID, creating new anonymous user: $e');
        }
      }

      // No stored UID or it doesn't exist, create a new one
      final firebaseUser = await _auth.signInAnonymously();
      final newUid = firebaseUser.user!.uid;
      
      // Store the new UID for future use
      await _storeAnonymousUid(newUid);
      
      // Create user profile
      await _createOrUpdateUserProfile(
        id: newUid,
        accountType: user.AccountType.guest,
      );

      return AuthState.authenticated(
        firebaseUser: firebaseUser.user!,
        provider: AuthProvider.anonymous,
      );
    } catch (e) {
      return AuthState.error('Failed to sign in anonymously: $e');
    }
  }

  @override
  Future<AuthState> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return const AuthState.error('Google sign in was cancelled');
      }

      final googleAuth = await googleUser.authentication;
      final credential = firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final firebaseUser = await _auth.signInWithCredential(credential);
      
      // Create or update user profile
      await _createOrUpdateUserProfile(
        id: firebaseUser.user!.uid,
        accountType: user.AccountType.google,
        displayName: firebaseUser.user!.displayName,
        photoUrl: firebaseUser.user!.photoURL,
      );

      return AuthState.authenticated(
        firebaseUser: firebaseUser.user!,
        provider: AuthProvider.google,
      );
    } catch (e) {
      return AuthState.error('Failed to sign in with Google: $e');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
    } catch (e) {
      throw AppError.network(
        'Failed to sign out',
        e,
      );
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      final firebaseUser = _auth.currentUser;
      if (firebaseUser == null) {
        throw AppError.permission('No user signed in');
      }

      // Delete user profile first
      await _userRepository.deleteUser(firebaseUser.uid);

      // Then delete Firebase Auth user
      await firebaseUser.delete();
    } catch (e) {
      throw AppError.network(
        'Failed to delete account',
        e,
      );
    }
  }

  /// Create or update a user profile in the user domain
  Future<void> _createOrUpdateUserProfile({
    required String id,
    required user.AccountType accountType,
    String? displayName,
    String? photoUrl,
  }) async {
    try {
      // Check if user profile exists
      final existingUser = await _userRepository.getUser(id);
      if (existingUser != null) {
        // Update existing profile
        await _userRepository.updateUser(
          id,
          displayName: displayName ?? existingUser.displayName,
          photoUrl: photoUrl ?? existingUser.photoUrl,
        );
      } else {
        // Create new profile
        final now = DateTime.now();
        String? finalDisplayName = displayName;
        String? finalAvatarUrl = photoUrl;
        if (accountType == user.AccountType.guest) {
          final anonProfile = await AnonProfilePicker.getRandomProfile();
          finalDisplayName = anonProfile['displayName'];
          finalAvatarUrl = anonProfile['avatarUrl'];
        }
        final newUser = user.User(
          id: id,
          username: 'user_${id.substring(0, 8)}',
          displayName: finalDisplayName,
          photoUrl: finalAvatarUrl,
          avatarUrl: finalAvatarUrl ?? 'https://ui-avatars.com/api/?name=User&background=random',
          accountType: accountType,
          friendCount: 0,
          karmaPoints: 0,
          createdAt: now,
          lastActive: now,
        );
        await _userRepository.createUser(newUser);
      }
    } catch (e) {
      // Log error but don't fail auth - we can retry profile creation later
      print('Failed to create/update user profile: $e');
    }
  }

  /// Get the AuthProvider from a Firebase User
  AuthProvider? _getAuthProvider(firebase_auth.User user) {
    if (user.isAnonymous) return AuthProvider.anonymous;
    if (user.providerData.any((info) => info.providerId == 'google.com')) {
      return AuthProvider.google;
    }
    if (user.providerData.any((info) => info.providerId == 'password')) {
      return AuthProvider.emailPassword;
    }
    return null;
  }
} 