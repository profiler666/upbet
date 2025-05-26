import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final bool isDarkMode;
  final bool notificationsEnabled;
  final String? languageCode;
  final bool useSystemTheme;
  final bool useSystemLanguage;

  const AppSettings({
    this.isDarkMode = false,
    this.notificationsEnabled = true,
    this.languageCode,
    this.useSystemTheme = true,
    this.useSystemLanguage = true,
  });

  AppSettings copyWith({
    bool? isDarkMode,
    bool? notificationsEnabled,
    String? languageCode,
    bool? useSystemTheme,
    bool? useSystemLanguage,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      languageCode: languageCode ?? this.languageCode,
      useSystemTheme: useSystemTheme ?? this.useSystemTheme,
      useSystemLanguage: useSystemLanguage ?? this.useSystemLanguage,
    );
  }

  Map<String, dynamic> toJson() => {
    'isDarkMode': isDarkMode,
    'notificationsEnabled': notificationsEnabled,
    'languageCode': languageCode,
    'useSystemTheme': useSystemTheme,
    'useSystemLanguage': useSystemLanguage,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    isDarkMode: json['isDarkMode'] as bool? ?? false,
    notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
    languageCode: json['languageCode'] as String?,
    useSystemTheme: json['useSystemTheme'] as bool? ?? true,
    useSystemLanguage: json['useSystemLanguage'] as bool? ?? true,
  );

  static const String _darkModeKey = 'isDarkMode';
  static const String _notificationsKey = 'notificationsEnabled';
  static const String _languageKey = 'languageCode';
  static const String _systemThemeKey = 'useSystemTheme';
  static const String _systemLanguageKey = 'useSystemLanguage';

  static Future<AppSettings> load(SharedPreferences prefs) async {
    return AppSettings(
      isDarkMode: prefs.getBool(_darkModeKey) ?? false,
      notificationsEnabled: prefs.getBool(_notificationsKey) ?? true,
      languageCode: prefs.getString(_languageKey),
      useSystemTheme: prefs.getBool(_systemThemeKey) ?? true,
      useSystemLanguage: prefs.getBool(_systemLanguageKey) ?? true,
    );
  }

  Future<void> save(SharedPreferences prefs) async {
    await prefs.setBool(_darkModeKey, isDarkMode);
    await prefs.setBool(_notificationsKey, notificationsEnabled);
    if (languageCode != null) {
      await prefs.setString(_languageKey, languageCode!);
    }
    await prefs.setBool(_systemThemeKey, useSystemTheme);
    await prefs.setBool(_systemLanguageKey, useSystemLanguage);
  }
} 