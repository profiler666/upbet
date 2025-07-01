import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';

/// Secure storage utility for sensitive data
class SecureStorage {
  static const _storage = FlutterSecureStorage();
  
  // Keys
  static const String _authTokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';
  static const String _lastSyncKey = 'last_sync';
  
  /// Store auth token
  Future<void> setAuthToken(String token) async {
    await _storage.write(key: _authTokenKey, value: token);
  }
  
  /// Get auth token
  Future<String?> getAuthToken() async {
    return await _storage.read(key: _authTokenKey);
  }
  
  /// Store user ID
  Future<void> setUserId(String userId) async {
    await _storage.write(key: _userIdKey, value: userId);
  }
  
  /// Get user ID
  Future<String?> getUserId() async {
    return await _storage.read(key: _userIdKey);
  }
  
  /// Store last sync timestamp
  Future<void> setLastSync(DateTime timestamp) async {
    await _storage.write(
      key: _lastSyncKey,
      value: timestamp.toIso8601String(),
    );
  }
  
  /// Get last sync timestamp
  Future<DateTime?> getLastSync() async {
    final value = await _storage.read(key: _lastSyncKey);
    if (value == null) return null;
    return DateTime.parse(value);
  }
  
  /// Clear all stored data
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
  
  /// Check if data needs sync
  Future<bool> needsSync() async {
    final lastSync = await getLastSync();
    if (lastSync == null) return true;
    
    final now = DateTime.now().toUtc();
    final difference = now.difference(lastSync);
    return difference > AppConfig.cacheDuration;
  }
  
  /// Store a value for any key (generic)
  Future<void> setValue(String key, String value) async {
    await _storage.write(key: key, value: value);
  }
  
  /// Get a value for any key (generic)
  Future<String?> getValue(String key) async {
    return await _storage.read(key: key);
  }
} 