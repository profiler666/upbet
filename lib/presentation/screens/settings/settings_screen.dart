import 'package:flutter/material.dart';
import '../../../domain/auth/services/auth_service.dart';
import '../../../domain/auth/models/auth_state.dart';
import '../../../domain/user/repositories/user_repository.dart';

class SettingsScreen extends StatelessWidget {
  final AuthService authService;
  final String userId;

  const SettingsScreen({
    super.key,
    required this.authService,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // Account Section
          const ListTile(
            title: Text('Account', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          FutureBuilder<AuthState>(
            future: authService.getAuthState(),
            builder: (context, snapshot) {
              final authState = snapshot.data;
              final isAnonymous = authState?.provider == AuthProvider.anonymous;

              return Column(
                children: [
                  if (isAnonymous) ...[
                    ListTile(
                      leading: const Icon(Icons.person_add),
                      title: const Text('Sign in with Google'),
                      onTap: () async {
                        try {
                          await authService.signInWithGoogle();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Signed in with Google')),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        }
                      },
                    ),
                  ] else ...[
                    ListTile(
                      leading: const Icon(Icons.person),
                      title: const Text('View Profile'),
                      onTap: () {
                        // TODO: Navigate to profile
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.logout),
                      title: const Text('Sign Out'),
                      onTap: () async {
                        try {
                          await authService.signOut();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Signed out')),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ],
              );
            },
          ),
          const Divider(),

          // App Settings Section
          const ListTile(
            title: Text('App Settings', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Notifications'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: Navigate to notifications settings
            },
          ),
          ListTile(
            leading: const Icon(Icons.dark_mode),
            title: const Text('Theme'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: Navigate to theme settings
            },
          ),
          const Divider(),

          // About Section
          const ListTile(
            title: Text('About', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('About BetPot'),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'BetPot',
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2024 BetPot',
                children: const [
                  Text(
                    'BetPot is a social goal-setting app where users create challenges '
                    '("bets") for themselves or others.',
                  ),
                ],
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip),
            title: const Text('Privacy Policy'),
            onTap: () {
              // TODO: Navigate to privacy policy
            },
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: const Text('Terms of Service'),
            onTap: () {
              // TODO: Navigate to terms of service
            },
          ),
        ],
      ),
    );
  }
} 