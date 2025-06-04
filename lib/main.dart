import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'domain/auth/services/auth_service.dart';
import 'domain/auth/repositories/firebase_auth_repository.dart';
import 'domain/user/repositories/user_repository.dart';
import 'domain/user/repositories/firestore_user_repository.dart';
import 'domain/bet/services/lifecycle_service.dart';
import 'domain/bet/repositories/bet_repository.dart';
import 'domain/bet/repositories/firestore_bet_repository.dart';
import 'core/network/network_service.dart';
import 'presentation/app/app_router.dart';
import 'presentation/app/app_theme.dart';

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

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Initialize core services
    final networkService = NetworkService();
    final apiClient = networkService.apiClient;
    
    // Initialize domain services
    final userRepository = FirestoreUserRepository();
    final authRepository = FirestoreAuthRepository(userRepository: userRepository);
    final authService = AuthService(
      authRepository: authRepository,
      userRepository: userRepository,
    );
    final betRepository = FirestoreBetRepository(apiClient);
    final betService = BetLifecycleService(
      repository: betRepository,
      userRepository: userRepository,
    );
    
    // Run app with providers
    runApp(
      MultiProvider(
        providers: [
          Provider<AuthService>.value(value: authService),
          Provider<UserRepository>.value(value: userRepository),
          Provider<BetLifecycleService>.value(value: betService),
          Provider<BetRepository>.value(value: betRepository),
          Provider<NetworkService>.value(value: networkService),
        ],
        child: const BetPotApp(),
      ),
    );
  } catch (e) {
    // Show error screen
    runApp(ErrorScreen(error: e.toString()));
  }
}

/// Main app widget
class BetPotApp extends StatelessWidget {
  const BetPotApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.read<AuthService>();
    final betService = context.read<BetLifecycleService>();
    final betRepository = context.read<BetRepository>();
    final userRepository = context.read<UserRepository>();
    
    return MaterialApp.router(
      title: 'BetPot',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: createAppRouter(
        authService: authService,
        betService: betService,
        betRepository: betRepository,
        userRepository: userRepository,
      ),
    );
  }
}
