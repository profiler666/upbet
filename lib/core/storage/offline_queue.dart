import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../utils/error_handling.dart';
import 'package:flutter/foundation.dart';

/// Represents the sync status of an offline action
enum SyncStatus {
  pending,    // Action is queued but not yet attempted
  retrying,   // Action failed and is being retried
  failed,     // Action failed after max retries
  synced      // Action was successfully synced
}

/// Represents an offline action with its sync status
class OfflineAction {
  final String id;
  final String type;
  final Map<String, dynamic> data;
  final DateTime timestamp;
  final int retryCount;
  final SyncStatus status;
  final String? error;

  OfflineAction({
    String? id,
    required this.type,
    required this.data,
    required this.timestamp,
    this.retryCount = 0,
    this.status = SyncStatus.pending,
    this.error,
  })  : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'data': data,
        'timestamp': timestamp.toIso8601String(),
        'retryCount': retryCount,
        'status': status.name,
        'error': error,
      };

  factory OfflineAction.fromJson(Map<String, dynamic> json) => OfflineAction(
        id: json['id'] as String,
        type: json['type'] as String,
        data: json['data'] as Map<String, dynamic>,
        timestamp: DateTime.parse(json['timestamp'] as String),
        retryCount: json['retryCount'] as int? ?? 0,
        status: SyncStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => SyncStatus.pending,
        ),
        error: json['error'] as String?,
      );

  OfflineAction copyWith({
    String? type,
    Map<String, dynamic>? data,
    DateTime? timestamp,
    int? retryCount,
    SyncStatus? status,
    String? error,
  }) =>
      OfflineAction(
        id: id,
        type: type ?? this.type,
        data: data ?? this.data,
        timestamp: timestamp ?? this.timestamp,
        retryCount: retryCount ?? this.retryCount,
        status: status ?? this.status,
        error: error ?? this.error,
      );
}

/// Manages offline actions with persistence and retry logic
class OfflineQueue {
  static const _queueKey = 'offline_queue';
  static const _maxRetries = 3;
  final SharedPreferences _prefs;
  static const Duration _retryCooldown = Duration(minutes: 5);
  bool _isInitialized = false;

  OfflineQueue(this._prefs);

  /// Initialize the offline queue
  /// This should be called before using any other methods
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Verify we can read/write to SharedPreferences
      await _getQueue();
      _isInitialized = true;
    } catch (e) {
      throw AppError.state('Failed to initialize OfflineQueue: $e');
    }
  }

  /// Add an action to the offline queue
  Future<void> enqueue(OfflineAction action) async {
    if (!_isInitialized) {
      throw AppError.state('OfflineQueue not initialized. Call initialize() first.');
    }
    final queue = await _getQueue();
    queue.add(action.toJson());
    await _saveQueue(queue);
  }

  /// Get all pending actions
  Future<List<OfflineAction>> getPendingActions() async {
    if (!_isInitialized) {
      throw AppError.state('OfflineQueue not initialized. Call initialize() first.');
    }
    final queue = await _getQueue();
    return queue.map((json) => OfflineAction.fromJson(json)).toList();
  }

  /// Mark an action as completed
  Future<void> complete(String actionId) async {
    if (!_isInitialized) {
      throw AppError.state('OfflineQueue not initialized. Call initialize() first.');
    }
    final queue = await _getQueue();
    queue.removeWhere((json) => json['id'] == actionId);
    await _saveQueue(queue);
  }

  /// Mark an action as failed and increment retry count
  Future<void> markFailed(String actionId, String error) async {
    if (!_isInitialized) {
      throw AppError.state('OfflineQueue not initialized. Call initialize() first.');
    }
    final queue = await _getQueue();
    final index = queue.indexWhere((json) => json['id'] == actionId);
    if (index != -1) {
      final action = OfflineAction.fromJson(queue[index]);
      if (action.retryCount < _maxRetries) {
        final updatedAction = action.copyWith(
          retryCount: action.retryCount + 1,
          error: error,
        );
        queue[index] = updatedAction.toJson();
      } else {
        // Remove action after max retries
        queue.removeAt(index);
      }
      await _saveQueue(queue);
    }
  }

  /// Process all pending actions
  Future<void> processPendingActions(Future<void> Function(OfflineAction) processor) async {
    if (!_isInitialized) {
      throw AppError.state('OfflineQueue not initialized. Call initialize() first.');
    }
    final queue = await _getQueue();
    if (queue.isEmpty) return;

    final newQueue = <Map<String, dynamic>>[];
    for (final json in queue) {
      final action = OfflineAction.fromJson(json);
      if (action.status == SyncStatus.synced) continue;
      
      // Check retry limits
      if (action.retryCount >= _maxRetries) {
        debugPrint('Offline Queue: Max retries exceeded for ${action.type}');
        newQueue.add(action.copyWith(
          status: SyncStatus.failed,
          error: 'Maximum retry attempts exceeded',
        ).toJson());
        continue;
      }

      // Check retry cooldown
      if (action.status == SyncStatus.retrying) {
        final timeSinceLastRetry = DateTime.now().difference(action.timestamp);
        if (timeSinceLastRetry < _retryCooldown) {
          debugPrint('Offline Queue: In cooldown for ${action.type}');
          newQueue.add(action.toJson());
          continue;
        }
      }

      try {
        debugPrint('Offline Queue: Processing ${action.type} (attempt ${action.retryCount + 1})');
        // Update status to retrying
        newQueue.add(action.copyWith(
          status: SyncStatus.retrying,
          retryCount: action.retryCount + 1,
        ).toJson());
        await _saveQueue(newQueue);

        // Process the action
        await processor(action);

        // Update status to synced
        newQueue.removeLast();
        newQueue.add(action.copyWith(
          status: SyncStatus.synced,
          error: null,
        ).toJson());
        debugPrint('Offline Queue: Successfully synced ${action.type}');
      } catch (e) {
        debugPrint('Offline Queue: Error processing ${action.type}: $e');
        // Update status to failed or retrying
        newQueue.removeLast();
        newQueue.add(action.copyWith(
          status: action.retryCount >= _maxRetries - 1 ? SyncStatus.failed : SyncStatus.retrying,
          error: e.toString(),
        ).toJson());
      }
    }

    await _saveQueue(newQueue);
  }

  /// Add an action to the offline queue
  Future<void> addAction({
    required String type,
    required Map<String, dynamic> data,
  }) async {
    final action = OfflineAction(
      type: type,
      data: data,
      timestamp: DateTime.now().toUtc(),
    );
    await enqueue(action);
  }

  /// Get the current queue from storage
  Future<List<Map<String, dynamic>>> _getQueue() async {
    final queueJson = _prefs.getString(_queueKey);
    if (queueJson == null) return [];
    
    try {
      final List<dynamic> decoded = jsonDecode(queueJson);
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      print('Error decoding offline queue: $e');
      return [];
    }
  }

  /// Save the queue to storage
  Future<void> _saveQueue(List<Map<String, dynamic>> queue) async {
    try {
      await _prefs.setString(_queueKey, jsonEncode(queue));
    } catch (e) {
      print('Error saving offline queue: $e');
    }
  }

  /// Get current sync status
  Future<Map<SyncStatus, int>> getSyncStatus() async {
    final queue = await _getQueue();
    final status = <SyncStatus, int>{};
    for (final json in queue) {
      final action = OfflineAction.fromJson(json);
      status[action.status] = (status[action.status] ?? 0) + 1;
    }
    return status;
  }

  /// Get failed actions
  Future<List<OfflineAction>> getFailedActions() async {
    final queue = await _getQueue();
    return queue.map((json) => OfflineAction.fromJson(json))
        .where((a) => a.status == SyncStatus.failed)
        .toList();
  }

  /// Clear synced actions
  Future<void> clearSyncedActions() async {
    final queue = await _getQueue();
    final newQueue = queue.where((json) => json['status'] != SyncStatus.synced.name).toList();
    await _saveQueue(newQueue);
  }
} 