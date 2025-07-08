import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../config/app_config.dart';
import '../utils/error_handling.dart';
import 'api_client.dart';

/// Service for handling network operations and connectivity
class NetworkService {
  final _connectivity = Connectivity();
  final _connectivityController = StreamController<ConnectivityResult>.broadcast();
  final _offlineQueue = <Future<void> Function()>[];
  late final ApiClient _apiClient;
  Timer? _syncTimer;

  /// Get the API client instance
  ApiClient get apiClient => _apiClient;

  /// Stream of connectivity status changes
  Stream<ConnectivityResult> get connectivityStream => _connectivityController.stream;

  /// Current connectivity status
  ConnectivityResult? _currentStatus;
  ConnectivityResult get currentStatus => _currentStatus ?? ConnectivityResult.none;

  /// Whether the device is currently online
  bool get isOnline => currentStatus != ConnectivityResult.none;

  /// Private constructor
  NetworkService._();

  /// Factory constructor
  factory NetworkService() {
    final service = NetworkService._();
    service._initialize();
    return service;
  }

  /// Initialize network service
  void _initialize() {
    _apiClient = ApiClient(FirebaseFirestore.instance);
    _initConnectivity();
    _setupConnectivityListener();
    if (AppConfig.enableOfflineSupport) {
      _startOfflineSync();
    }
  }

  /// Initialize connectivity status
  Future<void> _initConnectivity() async {
    try {
      _currentStatus = await _connectivity.checkConnectivity();
      _connectivityController.add(_currentStatus!);
    } catch (error) {
      throw AppError.network(
        'Failed to initialize connectivity',
        error,
      );
    }
  }

  /// Setup connectivity listener
  void _setupConnectivityListener() {
    _connectivity.onConnectivityChanged.listen((ConnectivityResult result) {
      _currentStatus = result;
      _connectivityController.add(result);

      // Process offline queue when back online
      if (result != ConnectivityResult.none) {
        _processOfflineQueue();
      }
    });
  }

  /// Start offline sync timer
  void _startOfflineSync() {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(
      AppConfig.offlineQueueSyncInterval,
      (_) => _processOfflineQueue(),
    );
  }

  /// Add operation to offline queue
  void addToOfflineQueue(Future<void> Function() operation) {
    if (!AppConfig.enableOfflineSupport) {
      throw const AppError(
        message: 'Offline support is disabled',
        type: ErrorType.unknown,
      );
    }

    _offlineQueue.add(operation);
    if (isOnline) {
      _processOfflineQueue();
    }
  }

  /// Process offline queue
  Future<void> _processOfflineQueue() async {
    if (!isOnline || _offlineQueue.isEmpty) return;

    final operations = List<Future<void> Function()>.from(_offlineQueue);
    _offlineQueue.clear();

    for (final operation in operations) {
      try {
        await operation();
      } catch (error) {
        // Re-add failed operations to queue
        _offlineQueue.add(operation);
        throw AppError.network(
          'Failed to process offline operation',
          error,
        );
      }
    }
  }

  /// Dispose network service
  void dispose() {
    _syncTimer?.cancel();
    _connectivityController.close();
  }
} 