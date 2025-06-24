import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/network/connectivity_service.dart';
import '../../core/storage/offline_queue.dart';
import 'app_router.dart';
import 'app_theme.dart';
import '../../domain/auth/services/auth_service.dart';
import '../../domain/bet/services/lifecycle_service.dart';
import '../../domain/bet/repositories/bet_repository.dart';
import '../../domain/user/repositories/user_repository.dart';
import '../../domain/notification/services/notification_service.dart';

class BetPotApp extends StatefulWidget {
  const BetPotApp({super.key});

  @override
  State<BetPotApp> createState() => _BetPotAppState();
}

class _BetPotAppState extends State<BetPotApp> with WidgetsBindingObserver {
  late final ConnectivityService _connectivityService;
  BetLifecycleService? _betService;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeServices();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    // Get bet service from context
    final betService = context.read<BetLifecycleService>();
    
    switch (state) {
      case AppLifecycleState.resumed:
        debugPrint('🔄 App resumed - restarting bet service timer');
        // Restart timer when app comes to foreground
        betService.scheduleNextCheck();
        break;
      case AppLifecycleState.paused:
        debugPrint('⏸️ App paused - stopping bet service timer');
        // Stop timer when app goes to background
        betService.cancelWindowCheckTimer();
        break;
      case AppLifecycleState.inactive:
        debugPrint('⏸️ App inactive - stopping bet service timer');
        // Stop timer when app becomes inactive
        betService.cancelWindowCheckTimer();
        break;
      case AppLifecycleState.detached:
        debugPrint('🛑 App detached - stopping bet service timer');
        // Stop timer when app is detached
        betService.cancelWindowCheckTimer();
        break;
      default:
        break;
    }
  }

  Future<void> _initializeServices() async {
    // Get offline queue from widget tree
    final offlineQueue = context.read<OfflineQueue>();

    // Initialize connectivity service
    _connectivityService = ConnectivityService(offlineQueue: offlineQueue);
    await _connectivityService.initialize();
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.read<AuthService>();
    final betService = context.read<BetLifecycleService>();
    final betRepository = context.read<BetRepository>();
    final userRepository = context.read<UserRepository>();
    final notificationService = context.read<NotificationService>();
    final offlineQueue = context.read<OfflineQueue>();  // Get offline queue from widget tree

    return MultiProvider(
      providers: [
        Provider<ConnectivityService>.value(value: _connectivityService),
        // ... other providers
      ],
      child: MaterialApp.router(
        title: 'BetPot',
        theme: AppTheme.theme,
        routerConfig: createAppRouter(
          authService: authService,
          betService: betService,
          betRepository: betRepository,
          userRepository: userRepository,
          notificationService: notificationService,
        ),
        builder: (context, child) {
          return Stack(
            children: [
              if (child != null) child,
              // Show offline banner when offline
              Consumer<ConnectivityService>(
                builder: (context, connectivity, _) {
                  if (connectivity.isOnline) return const SizedBox.shrink();
                  return Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Material(
                      color: Colors.red,
                      child: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              const Icon(Icons.cloud_off, color: Colors.white),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'You\'re offline. Actions will be saved and synced when you\'re back online.',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                              if (connectivity.isProcessing)
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
} 