import 'package:shared_preferences/shared_preferences.dart';

/// Simple local storage service for Upbet
class LocalStorage {
  static SharedPreferences? _prefs;

  /// Initialize storage
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Get stored string
  static String? getString(String key) => _prefs?.getString(key);

  /// Set string value
  static Future<bool> setString(String key, String value) async {
    return await _prefs?.setString(key, value) ?? false;
  }

  /// Get stored bool
  static bool? getBool(String key) => _prefs?.getBool(key);

  /// Set bool value
  static Future<bool> setBool(String key, bool value) async {
    return await _prefs?.setBool(key, value) ?? false;
  }

  /// Remove value
  static Future<bool> remove(String key) async {
    return await _prefs?.remove(key) ?? false;
  }

  /// Clear all data
  static Future<bool> clear() async {
    return await _prefs?.clear() ?? false;
  }
} 