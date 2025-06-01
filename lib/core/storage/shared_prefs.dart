import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

/// Shared preferences utility for non-sensitive data
class SharedPrefs {
  static SharedPreferences? _prefs;
  
  // Keys
  static const String _themeKey = 'theme_mode';
  static const String _lastViewedBetKey = 'last_viewed_bet';
  static const String _onboardingCompletedKey = 'onboarding_completed';
  
  /// Initialize shared preferences
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  /// Get shared preferences instance
  static SharedPreferences get instance {
    if (_prefs == null) {
      throw StateError('SharedPrefs not initialized. Call init() first.');
    }
    return _prefs!;
  }
  
  /// Store theme mode
  Future<void> setThemeMode(String mode) async {
    await instance.setString(_themeKey, mode);
  }
  
  /// Get theme mode
  String? getThemeMode() {
    return instance.getString(_themeKey);
  }
  
  /// Store last viewed bet ID
  Future<void> setLastViewedBet(String betId) async {
    await instance.setString(_lastViewedBetKey, betId);
  }
  
  /// Get last viewed bet ID
  String? getLastViewedBet() {
    return instance.getString(_lastViewedBetKey);
  }
  
  /// Mark onboarding as completed
  Future<void> setOnboardingCompleted() async {
    await instance.setBool(_onboardingCompletedKey, true);
  }
  
  /// Check if onboarding is completed
  bool isOnboardingCompleted() {
    return instance.getBool(_onboardingCompletedKey) ?? false;
  }
  
  /// Clear all stored data
  Future<void> clearAll() async {
    await instance.clear();
  }
  
  /// Check if cache is expired
  bool isCacheExpired(DateTime lastUpdate) {
    final now = DateTime.now().toUtc();
    final difference = now.difference(lastUpdate);
    return difference > AppConfig.cacheDuration;
  }
} 