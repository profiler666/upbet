import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'domain/auth/services/auth_service.dart';
import 'domain/auth/repositories/firebase_auth_repository.dart';
import 'domain/user/repositories/user_repository.dart';
import 'domain/user/repositories/firestore_user_repository.dart';
import 'domain/bet/services/lifecycle_service.dart';
import 'domain/bet/services/reward_service.dart';
import 'domain/bet/services/karma_service.dart';
import 'domain/bet/services/wishlist_service.dart';
import 'domain/bet/repositories/bet_repository.dart';
import 'domain/bet/repositories/firestore_bet_repository.dart';
import 'domain/bet/repositories/firestore_wishlist_repository.dart';
import 'domain/notification/services/notification_service.dart';
import 'domain/notification/repositories/firestore_notification_repository.dart';
import 'core/network/network_service.dart';
import 'core/network/api_client.dart';
import 'presentation/app/app.dart';
import 'core/storage/offline_queue.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'domain/notification/providers/notification_provider.dart';
import 'core/services/fcm_service.dart';
import 'core/services/local_notification_service.dart';

/// Error screen shown when app initialization fails
class ErrorScreen extends StatelessWidget {
  final String error;

  /// Create a new instance of ErrorScreen
  const ErrorScreen({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 48,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Failed to initialize app',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  error,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ⚠️ CRITICAL AUTHENTICATION WARNING ⚠️
// 
// The anonymous sign-in functionality in this file is CRITICAL for the app's user experience.
// It MUST NOT be removed or modified without explicit discussion and approval.
//
// This automatic anonymous sign-in:
// 1. Is the primary authentication method for new users
// 2. Must happen during app initialization
// 3. Must occur before BetLifecycleService creation
// 4. Is essential for the app's core functionality
//
// DO NOT:
// - Remove the anonymous sign-in code
// - Move it to a different location
// - Change its behavior without discussion
// - Modify the initialization order
//
// If you need to change this, you MUST:
// 1. Discuss the change with the team
// 2. Get explicit approval
// 3. Document the reason for the change
// 4. Test thoroughly
//
// This warning exists because this functionality was once accidentally removed,
// breaking the app's core user experience. Don't let it happen again.

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Initialize Firebase instances
    final firestore = FirebaseFirestore.instance;
    final auth = FirebaseAuth.instance;
    
    // Initialize core services
    final prefs = await SharedPreferences.getInstance();
    final offlineQueue = OfflineQueue(prefs);
    await offlineQueue.initialize(); // Ensure OfflineQueue is initialized
    
    final networkService = NetworkService();
    final apiClient = ApiClient(firestore);
    
    // Initialize repositories
    final userRepository = FirestoreUserRepository(
      firestore: firestore,
      auth: auth,
    );
    
    // Initialize FCM (push notification) service
    final fcmService = FCMService(userRepository: userRepository);
    await fcmService.initialize();
    
    // Initialize local notification service
    final localNotificationService = LocalNotificationService();
    await localNotificationService.initialize();
    
    // Initialize auth service
    final authRepository = FirestoreAuthRepository(
      userRepository: userRepository,
      prefs: prefs,
      auth: auth,
    );
    final betRepository = FirestoreBetRepository(apiClient);
    
    final authService = AuthService(
      authRepository: authRepository,
      userRepository: userRepository,
    );
    
    // Attempt anonymous sign-in if not already authenticated
    final authState = await authService.getAuthState();
    if (!authState.isAuthenticated) {
      try {
        await authService.signInAnonymously();
      } catch (e) {
        debugPrint('Failed to sign in anonymously during initialization: $e');
      }
    }
    
    // Get current user ID after sign-in attempt
    final currentUser = auth.currentUser;
    final userId = currentUser?.uid ?? 'anonymous';
    
    // Create BetLifecycleService after OfflineQueue is initialized
    final notificationRepository = FirestoreNotificationRepository();
    final notificationService = NotificationService(
      repository: notificationRepository,
      userRepository: userRepository,
    );
    await notificationService.initialize();
    
    // Create notification provider
    final notificationProvider = NotificationProvider(
      notificationService: notificationService,
      userId: userId,
    );
    
    final rewardService = RewardService(
      betRepository,
      notificationService: notificationService,
      notificationProvider: notificationProvider,
    );
    
    final karmaService = KarmaService(
      firestore: firestore,
      notificationService: notificationService,
      userRepository: userRepository,
    );
    
    // Initialize wishlist service
    final wishlistRepository = FirestoreWishlistRepository();
    final wishlistService = WishlistService(repository: wishlistRepository);
    
    final betService = BetLifecycleService(
      repository: betRepository,
      userRepository: userRepository,
      offlineQueue: offlineQueue,
      userId: userId,
      notificationService: notificationService,
      karmaService: karmaService,
    );
    
    // Run app with providers
    runApp(
      MultiProvider(
        providers: [
          Provider<AuthService>.value(value: authService),
          Provider<BetLifecycleService>.value(value: betService),
          Provider<RewardService>.value(value: rewardService),
          Provider<KarmaService>.value(value: karmaService),
          Provider<WishlistService>.value(value: wishlistService),
          Provider<BetRepository>.value(value: betRepository),
          Provider<UserRepository>.value(value: userRepository),
          Provider<OfflineQueue>.value(value: offlineQueue),
          Provider<NetworkService>.value(value: networkService),
          Provider<ApiClient>.value(value: apiClient),
          Provider<FirebaseAuth>.value(value: auth),
          Provider<FirebaseFirestore>.value(value: firestore),
          Provider<NotificationService>.value(value: notificationService),
          ChangeNotifierProvider<NotificationProvider>.value(value: notificationProvider),
        ],
        child: const BetPotApp(),
      ),
    );
  } catch (e) {
    // Show error screen if initialization fails
    runApp(ErrorScreen(error: e.toString()));
  }
}
