import 'dart:convert';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'user_preferences.freezed.dart';
part 'user_preferences.g.dart';

@freezed
sealed class UserPreferences with _$UserPreferences {
  const factory UserPreferences({
    @Default(false) bool hasCompletedOnboarding,
    @Default(false) bool hasAcceptedTerms,
    @Default('en') String preferredLanguage,
    @Default('system') String themeMode,
    @Default(true) bool notificationsEnabled,
    @Default({}) Map<String, dynamic> customSettings,
  }) = _UserPreferences;

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesFromJson(json);

  const UserPreferences._();

  static const String _onboardingKey = 'hasCompletedOnboarding';
  static const String _termsKey = 'hasAcceptedTerms';
  static const String _languageKey = 'preferredLanguage';
  static const String _themeKey = 'themeMode';
  static const String _notificationsKey = 'notificationsEnabled';
  static const String _customSettingsKey = 'customSettings';

  static Future<UserPreferences> load(SharedPreferences prefs) async {
    return UserPreferences(
      hasCompletedOnboarding: prefs.getBool(_onboardingKey) ?? false,
      hasAcceptedTerms: prefs.getBool(_termsKey) ?? false,
      preferredLanguage: prefs.getString(_languageKey) ?? 'en',
      themeMode: prefs.getString(_themeKey) ?? 'system',
      notificationsEnabled: prefs.getBool(_notificationsKey) ?? true,
      customSettings: prefs.getString(_customSettingsKey) != null
          ? Map<String, dynamic>.from(
              jsonDecode(prefs.getString(_customSettingsKey)!))
          : {},
    );
  }

  Future<void> save(SharedPreferences prefs) async {
    await prefs.setBool(_onboardingKey, hasCompletedOnboarding);
    await prefs.setBool(_termsKey, hasAcceptedTerms);
    await prefs.setString(_languageKey, preferredLanguage);
    await prefs.setString(_themeKey, themeMode);
    await prefs.setBool(_notificationsKey, notificationsEnabled);
    await prefs.setString(
      _customSettingsKey,
      jsonEncode(customSettings),
    );
  }
} 