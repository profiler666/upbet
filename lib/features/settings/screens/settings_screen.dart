import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:betpot/features/auth/providers/auth_provider.dart' as auth;
import '../providers/settings_provider.dart';
import '../widgets/setting_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = firebase_auth.FirebaseAuth.instance.currentUser;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.restore),
            onPressed: () => _showResetDialog(context),
            tooltip: 'Reset to defaults',
          ),
        ],
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(child: Text(provider.error!));
          }

          final settings = provider.settings;

          return ListView(
            padding: EdgeInsets.all(16.w),
            children: [
              _buildSection(
                context,
                'Account',
                [
                  if (user == null)
                    SettingTile(
                      title: 'Sign In',
                      subtitle: 'Sign in with Google to sync your data across devices',
                      leading: const Icon(Icons.login),
                      onTap: () => context.read<auth.AuthProvider>().signInWithGoogle(),
                    )
                  else ...[
                    SettingTile(
                      title: 'Signed in as',
                      subtitle: user.email ?? 'Anonymous User',
                      leading: const Icon(Icons.account_circle),
                    ),
                    SettingTile(
                      title: 'Sign Out',
                      subtitle: 'Sign out of your account',
                      leading: const Icon(Icons.logout),
                      onTap: () => context.read<auth.AuthProvider>().signOut(),
                    ),
                  ],
                ],
              ),
              SizedBox(height: 16.h),
              _buildSection(
                context,
                'Appearance',
                [
                  SettingTile(
                    title: 'Dark Mode',
                    subtitle: 'Use dark theme',
                    leading: const Icon(Icons.dark_mode),
                    trailing: Switch(
                      value: settings.isDarkMode,
                      onChanged: (value) => provider.toggleDarkMode(value),
                    ),
                  ),
                  SettingTile(
                    title: 'Use System Theme',
                    subtitle: 'Follow system theme settings',
                    leading: const Icon(Icons.settings_suggest),
                    trailing: Switch(
                      value: settings.useSystemTheme,
                      onChanged: (value) => provider.toggleSystemTheme(value),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              _buildSection(
                context,
                'Notifications',
                [
                  SettingTile(
                    title: 'Enable Notifications',
                    subtitle: 'Receive bet reminders and updates',
                    leading: const Icon(Icons.notifications),
                    trailing: Switch(
                      value: settings.notificationsEnabled,
                      onChanged: (value) => provider.toggleNotifications(value),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              _buildSection(
                context,
                'Language',
                [
                  SettingTile(
                    title: 'Use System Language',
                    subtitle: 'Follow system language settings',
                    leading: const Icon(Icons.language),
                    trailing: Switch(
                      value: settings.useSystemLanguage,
                      onChanged: (value) => provider.toggleSystemLanguage(value),
                    ),
                  ),
                  if (!settings.useSystemLanguage)
                    SettingTile(
                      title: 'Select Language',
                      subtitle: settings.languageCode ?? 'English',
                      leading: const Icon(Icons.translate),
                      onTap: () => _showLanguageDialog(context, provider),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
        ),
        Card(
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Future<void> _showResetDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text(
          'Are you sure you want to reset all settings to their default values?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<SettingsProvider>().resetToDefaults();
    }
  }

  Future<void> _showLanguageDialog(BuildContext context, SettingsProvider provider) async {
    final languages = [
      {'code': 'en', 'name': 'English'},
      {'code': 'es', 'name': 'Español'},
      {'code': 'fr', 'name': 'Français'},
      {'code': 'de', 'name': 'Deutsch'},
      {'code': 'it', 'name': 'Italiano'},
      {'code': 'pt', 'name': 'Português'},
      {'code': 'ru', 'name': 'Русский'},
      {'code': 'zh', 'name': '中文'},
      {'code': 'ja', 'name': '日本語'},
      {'code': 'ko', 'name': '한국어'},
    ];

    final selectedLanguage = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: languages.length,
            itemBuilder: (context, index) {
              final language = languages[index];
              return ListTile(
                title: Text(language['name']!),
                onTap: () => Navigator.pop(context, language),
              );
            },
          ),
        ),
      ),
    );

    if (selectedLanguage != null && context.mounted) {
      await provider.setLanguage(selectedLanguage['code']);
    }
  }
} 