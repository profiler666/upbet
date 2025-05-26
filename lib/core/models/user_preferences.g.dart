// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_preferences.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserPreferencesImpl _$$UserPreferencesImplFromJson(
        Map<String, dynamic> json) =>
    _$UserPreferencesImpl(
      hasCompletedOnboarding: json['hasCompletedOnboarding'] as bool? ?? false,
      hasAcceptedTerms: json['hasAcceptedTerms'] as bool? ?? false,
      preferredLanguage: json['preferredLanguage'] as String? ?? 'en',
      themeMode: json['themeMode'] as String? ?? 'system',
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      customSettings:
          json['customSettings'] as Map<String, dynamic>? ?? const {},
    );

Map<String, dynamic> _$$UserPreferencesImplToJson(
        _$UserPreferencesImpl instance) =>
    <String, dynamic>{
      'hasCompletedOnboarding': instance.hasCompletedOnboarding,
      'hasAcceptedTerms': instance.hasAcceptedTerms,
      'preferredLanguage': instance.preferredLanguage,
      'themeMode': instance.themeMode,
      'notificationsEnabled': instance.notificationsEnabled,
      'customSettings': instance.customSettings,
    };
