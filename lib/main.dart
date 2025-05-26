import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart' as provider;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'firebase_options.dart';
import 'core/di/injection.dart';
import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/services/auth_service.dart';
import 'features/auth/models/auth_state.dart';
import 'features/navigate/app_navigation.dart';
import 'features/checkin/providers/checkin_provider.dart';
import 'features/create/providers/bet_creation_provider.dart';
import 'features/create/services/bet_creation_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize Firebase Analytics
  final analytics = FirebaseAnalytics.instance;
  await analytics.setAnalyticsCollectionEnabled(true);
  
  // Initialize Firebase Performance Monitoring
  final performance = FirebasePerformance.instance;
  await performance.setPerformanceCollectionEnabled(true);
  
  // Initialize dependency injection
  configureDependencies();
  
  // Initialize screen utilities
  await ScreenUtil.ensureScreenSize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return provider.MultiProvider(
      providers: [
        provider.ChangeNotifierProvider(
          create: (_) => AuthProvider(getIt<AuthService>()),
        ),
        provider.ChangeNotifierProvider(create: (_) => CheckinProvider()),
        provider.ChangeNotifierProvider<BetCreationNotifier>(
          create: (_) => BetCreationNotifier(getIt<BetCreationService>()),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.light,
            navigatorObservers: [
              FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
            ],
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    // Sign in anonymously when the app starts
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authProvider = context.read<AuthProvider>();
      if (authProvider.state.status == AuthStatus.unauthenticated) {
        await authProvider.signInAnonymously();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return provider.Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        // Show loading indicator only during initial sign-in
        if (authProvider.isLoading && authProvider.state.status == AuthStatus.unauthenticated) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Show error only if anonymous sign-in fails
        if (authProvider.state.error != null && authProvider.state.status == AuthStatus.unauthenticated) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${authProvider.state.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => authProvider.signInAnonymously(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        // Show app navigation for both anonymous and authenticated users
        return const AppNavigation();
      },
    );
  }
}
