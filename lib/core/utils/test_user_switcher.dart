import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/error_handling.dart';
import '../../domain/user/models/user.dart';
import '../../domain/auth/models/auth_state.dart';

/// Test user configuration for development
class TestUser {
  final String username;
  final String displayName;
  final String avatarUrl;
  final AccountType accountType;
  final String email;
  final String password;

  const TestUser({
    required this.username,
    required this.displayName,
    required this.avatarUrl,
    required this.accountType,
    required this.email,
    required this.password,
  });
}

/// Simple utility class for switching between test user accounts
/// Uses email/password authentication for reliable persistence
class TestUserSwitcher {
  final FirebaseFirestore _firestore;
  final firebase_auth.FirebaseAuth _auth;

  TestUserSwitcher._({
    required FirebaseFirestore firestore,
    required firebase_auth.FirebaseAuth auth,
  })  : _firestore = firestore,
        _auth = auth;

  /// Create a TestUserSwitcher instance
  static Future<TestUserSwitcher> create({
    FirebaseFirestore? firestore,
    firebase_auth.FirebaseAuth? auth,
  }) async {
    return TestUserSwitcher._(
      firestore: firestore ?? FirebaseFirestore.instance,
      auth: auth ?? firebase_auth.FirebaseAuth.instance,
    );
  }

  /// Predefined test users
  static const TestUser donut = TestUser(
    username: 'donut',
    displayName: 'Donut',
    avatarUrl: 'https://ui-avatars.com/api/?name=Donut&background=ff6b6b&color=fff',
    accountType: AccountType.google,
    email: 'donut@test.com',
    password: 'testpassword',
  );

  static const TestUser caramelo = TestUser(
    username: 'caramelo',
    displayName: 'Caramelo',
    avatarUrl: 'https://ui-avatars.com/api/?name=Caramelo&background=4ecdc4&color=fff',
    accountType: AccountType.google,
    email: 'caramelo@test.com',
    password: 'testpassword',
  );

  static const TestUser waffle = TestUser(
    username: 'waffle',
    displayName: 'Waffle',
    avatarUrl: 'https://ui-avatars.com/api/?name=Waffle&background=ffd93d&color=000',
    accountType: AccountType.google,
    email: 'waffle@test.com',
    password: 'testpassword',
  );

  /// Get all available test users
  static List<TestUser> get availableTestUsers => [donut, caramelo, waffle];

  /// Switch to a test user account
  /// This will sign in with email/password for persistence
  Future<AuthState> switchToTestUser(TestUser testUser) async {
    try {
      // Sign out current user
      await _auth.signOut();

      // Sign in to the existing test user
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: testUser.email,
        password: testUser.password,
      );

      final firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        throw AppError.state('Failed to sign in as test user');
      }

      // Ensure user profile exists with correct data
      await _ensureUserProfile(firebaseUser.uid, testUser);

      print('Successfully switched to test user: ${testUser.displayName}');
      
      // Return proper AuthState with emailPassword provider
      return AuthState.authenticated(
        firebaseUser: firebaseUser,
        provider: AuthProvider.emailPassword,
      );
    } catch (e) {
      throw AppError.network('Failed to switch to user ${testUser.username}: $e');
    }
  }

  /// Ensure the user profile exists with correct data
  Future<void> _ensureUserProfile(String uid, TestUser testUser) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      
      if (!userDoc.exists) {
        // Create new profile
        final now = DateTime.now();
        final user = User(
          id: uid,
          username: testUser.username,
          displayName: testUser.displayName,
          photoUrl: testUser.avatarUrl,
          avatarUrl: testUser.avatarUrl,
          accountType: testUser.accountType,
          friendCount: 0,
          createdAt: now,
          lastActive: now,
          updatedAt: now,
        );

        await _firestore.collection('users').doc(uid).set(user.toFirestore());
        print('Created profile for ${testUser.displayName}');
      } else {
        // Update existing profile to ensure correct data
        final existingUser = User.fromFirestore(userDoc);
        final updatedUser = existingUser.copyWith(
          username: testUser.username,
          displayName: testUser.displayName,
          photoUrl: testUser.avatarUrl,
          avatarUrl: testUser.avatarUrl,
          accountType: testUser.accountType,
          lastActive: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await _firestore.collection('users').doc(uid).set(updatedUser.toFirestore());
        print('Updated profile for ${testUser.displayName}');
      }
    } catch (e) {
      print('Error ensuring user profile: $e');
      // Don't throw - profile creation is not critical for switching
    }
  }

  /// Get the current test user (if any)
  Future<TestUser?> getCurrentTestUser() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return null;

    try {
      // Check if current user's email matches any test user
      for (final testUser in availableTestUsers) {
        if (testUser.email == currentUser.email) {
          return testUser;
        }
      }
    } catch (e) {
      print('Error getting current test user: $e');
    }

    return null;
  }

  /// Check if the current user is a test user
  Future<bool> get isTestUser async {
    final currentTestUser = await getCurrentTestUser();
    return currentTestUser != null;
  }

  /// Get the display name of the current test user
  Future<String?> get currentTestUserName async {
    final currentTestUser = await getCurrentTestUser();
    return currentTestUser?.displayName;
  }

  /// Switch back to anonymous user
  Future<void> switchToAnonymous() async {
    try {
      // Sign out current user
      await _auth.signOut();

      // Sign in anonymously
      await _auth.signInAnonymously();

      print('Successfully switched to anonymous user');
    } catch (e) {
      throw AppError.network('Failed to switch to anonymous user: $e');
    }
  }
} 