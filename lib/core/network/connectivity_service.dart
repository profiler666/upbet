import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../storage/offline_queue.dart';
import '../utils/error_handling.dart';
import '../config/app_config.dart';

/// Manages network connectivity and offline action processing
class ConnectivityService {
  final OfflineQueue _offlineQueue;
  final Connectivity _connectivity;
  final _connectivityController = StreamController<ConnectivityResult>.broadcast();
  Timer? _syncTimer;
  
  bool _isOnline = true;
  bool _isProcessing = false;
  ConnectivityResult? _currentStatus;
  bool _isInitialized = false;

  ConnectivityService({
    required OfflineQueue offlineQueue,
    Connectivity? connectivity,
  })  : _offlineQueue = offlineQueue,
        _connectivity = connectivity ?? Connectivity();

  /// Stream of connectivity status changes
  Stream<ConnectivityResult> get connectivityStream => _connectivityController.stream;

  /// Current connectivity status
  ConnectivityResult get currentStatus => _currentStatus ?? ConnectivityResult.none;

  /// Whether the device is currently online
  bool get isOnline => _isOnline;

  /// Whether offline actions are being processed
  bool get isProcessing => _isProcessing;

  /// Whether the service is initialized
  bool get isInitialized => _isInitialized;

  /// Initialize connectivity monitoring
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Ensure OfflineQueue is initialized
      await _offlineQueue.initialize();

      // Set initial state
      _currentStatus = await _connectivity.checkConnectivity();
      _isOnline = _currentStatus != ConnectivityResult.none;
      _connectivityController.add(_currentStatus!);

      // Listen for changes
      _connectivity.onConnectivityChanged.listen(_handleConnectivityChange);

      // Start periodic sync if enabled
      if (AppConfig.enableOfflineSupport) {
        _startPeriodicSync();
      }

      _isInitialized = true;
    } catch (error) {
      throw AppError.network(
        'Failed to initialize connectivity monitoring',
        error,
      );
    }
  }

  /// Start periodic sync timer
  void _startPeriodicSync() {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(
      const Duration(minutes: 5), // Sync every 5 minutes
      (_) => _processPendingActions(),
    );
  }

  /// Handle connectivity changes
  Future<void> _handleConnectivityChange(ConnectivityResult result) async {
    final wasOffline = !_isOnline;
    _currentStatus = result;
    _isOnline = result != ConnectivityResult.none;
    _connectivityController.add(result);

    // If we're back online and were offline, process pending actions
    if (_isOnline && wasOffline) {
      await _processPendingActions();
    }
  }

  /// Process offline actions
  Future<void> processOfflineActions() async {
    if (!_isInitialized) {
      throw AppError.state('ConnectivityService not initialized. Call initialize() first.');
    }
    if (_isProcessing) return;

    try {
      _isProcessing = true;
      await _offlineQueue.processPendingActions((action) async {
        // Process action based on type
        switch (action.type) {
          case 'check_in':
            // Handle check-in action
            break;
          // Add other action types as needed
        }
      });
    } finally {
      _isProcessing = false;
    }
  }

  /// Process any pending offline actions
  Future<void> _processPendingActions() async {
    if (_isProcessing || !_isOnline) return;

    try {
      _isProcessing = true;
      await _offlineQueue.processPendingActions((action) async {
        switch (action.type) {
          case 'check_in':
            // The BetLifecycleService will handle this
            break;
          case 'add_reward':
            // The RewardService will handle this
            break;
          case 'update_profile':
            // The UserService will handle this
            break;
          default:
            throw AppError.state('Unknown action type: ${action.type}');
        }
      });
    } finally {
      _isProcessing = false;
    }
  }

  /// Force process pending actions (e.g., when user manually retries)
  Future<void> retryPendingActions() async {
    if (!_isOnline) {
      throw AppError.state('Cannot process actions while offline');
    }
    await _processPendingActions();
  }

  /// Add an action to the offline queue
  Future<void> queueAction({
    required String type,
    required Map<String, dynamic> data,
  }) async {
    if (!AppConfig.enableOfflineSupport) {
      throw const AppError(
        message: 'Offline support is disabled',
        type: ErrorType.state,
      );
    }

    await _offlineQueue.addAction(
      type: type,
      data: data,
    );
    
    // Try to process immediately if online
    if (_isOnline) {
      await _processPendingActions();
    }
  }

  /// Get the current queue size
  Future<int> getQueueSize() async {
    final actions = await _offlineQueue.getPendingActions();
    return actions.length;
  }

  /// Clear the offline queue
  Future<void> clearQueue() async {
    final actions = await _offlineQueue.getPendingActions();
    for (final action in actions) {
      await _offlineQueue.complete(action.id);
    }
  }

  /// Dispose the service
  void dispose() {
    _syncTimer?.cancel();
    _connectivityController.close();
  }
} 