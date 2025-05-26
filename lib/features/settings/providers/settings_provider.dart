import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../services/settings_service.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsService _settingsService;
  bool _isLoading = false;
  String? _error;

  SettingsProvider(this._settingsService);

  AppSettings get settings => _settingsService.settings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadSettings() async {
    _setLoading(true);
    try {
      await _settingsService.loadSettings();
      _error = null;
    } catch (e) {
      _error = 'Failed to load settings: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> toggleDarkMode(bool value) async {
    _setLoading(true);
    try {
      await _settingsService.toggleDarkMode(value);
      _error = null;
    } catch (e) {
      _error = 'Failed to update theme: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> toggleNotifications(bool value) async {
    _setLoading(true);
    try {
      await _settingsService.toggleNotifications(value);
      _error = null;
    } catch (e) {
      _error = 'Failed to update notifications: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> setLanguage(String? languageCode) async {
    _setLoading(true);
    try {
      await _settingsService.setLanguage(languageCode);
      _error = null;
    } catch (e) {
      _error = 'Failed to update language: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> toggleSystemTheme(bool value) async {
    _setLoading(true);
    try {
      await _settingsService.toggleSystemTheme(value);
      _error = null;
    } catch (e) {
      _error = 'Failed to update system theme: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> toggleSystemLanguage(bool value) async {
    _setLoading(true);
    try {
      await _settingsService.toggleSystemLanguage(value);
      _error = null;
    } catch (e) {
      _error = 'Failed to update system language: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> resetToDefaults() async {
    _setLoading(true);
    try {
      await _settingsService.resetToDefaults();
      _error = null;
    } catch (e) {
      _error = 'Failed to reset settings: $e';
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
} 