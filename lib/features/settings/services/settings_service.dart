import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';

@injectable
class SettingsService {
  final SharedPreferences _prefs;
  AppSettings _settings;

  SettingsService(this._prefs) : _settings = const AppSettings();

  AppSettings get settings => _settings;

  Future<void> loadSettings() async {
    _settings = await AppSettings.load(_prefs);
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    await newSettings.save(_prefs);
    _settings = newSettings;
  }

  Future<void> toggleDarkMode(bool value) async {
    final newSettings = _settings.copyWith(isDarkMode: value);
    await updateSettings(newSettings);
  }

  Future<void> toggleNotifications(bool value) async {
    final newSettings = _settings.copyWith(notificationsEnabled: value);
    await updateSettings(newSettings);
  }

  Future<void> setLanguage(String? languageCode) async {
    final newSettings = _settings.copyWith(languageCode: languageCode);
    await updateSettings(newSettings);
  }

  Future<void> toggleSystemTheme(bool value) async {
    final newSettings = _settings.copyWith(useSystemTheme: value);
    await updateSettings(newSettings);
  }

  Future<void> toggleSystemLanguage(bool value) async {
    final newSettings = _settings.copyWith(useSystemLanguage: value);
    await updateSettings(newSettings);
  }

  Future<void> resetToDefaults() async {
    const defaultSettings = AppSettings();
    await updateSettings(defaultSettings);
  }
} 