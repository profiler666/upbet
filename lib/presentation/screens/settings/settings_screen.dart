import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/auth/services/auth_service.dart';
import '../../../domain/auth/models/auth_state.dart';
import '../../../core/utils/firebase_cleanup.dart';
import '../../../core/utils/test_user_switcher.dart';
import '../../../domain/notification/providers/notification_provider.dart';
import '../../../core/services/local_notification_service.dart';
import '../../app/app_router.dart';
import 'package:flutter/foundation.dart';
import 'package:betpot/presentation/screens/dev/ui_kit_screen.dart';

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
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Settings'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: ListView(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
            left: 16,
            right: 16,
            bottom: 16,
          ),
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
                    // View Profile option - available for all users
                    ListTile(
                      leading: const Icon(Icons.person),
                      title: const Text('View Profile'),
                      onTap: () {
                        context.goToUserProfile();
                      },
                    ),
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

            // Development Section (only show in debug mode)
            if (const bool.fromEnvironment('dart.vm.product') == false) ...[
              const ListTile(
                title: Text('Development', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
              ),
              // Test User Switcher
              _buildTestUserSwitcher(context),
              // UI Kit ListTile
              ListTile(
                leading: const Icon(Icons.palette),
                title: const Text('UI Kit (Pokémon Go Style)'),
                subtitle: const Text('Reference for all UI components'),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const UiKitScreen()),
                  );
                },
              ),
              // Cleanup option
              ListTile(
                leading: const Icon(Icons.delete_sweep, color: Colors.orange),
                title: const Text('Clean Up Test Data'),
                subtitle: const Text('Delete bets, rewards, friendships, check-ins'),
                onTap: () => _showCleanupDialog(context),
              ),
              // Test notification option
              ListTile(
                leading: const Icon(Icons.notifications_active, color: Colors.orange),
                title: const Text('Test Local Notification'),
                subtitle: const Text('Show a test notification'),
                onTap: () async {
                  try {
                    await LocalNotificationService().showTestNotification();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Test notification sent!')),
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
              const Divider(),
            ],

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
      ),
    );
  }

  Widget _buildTestUserSwitcher(BuildContext context) {
    return FutureBuilder<TestUserSwitcher>(
      future: TestUserSwitcher.create(),
      builder: (context, switcherSnapshot) {
        if (!switcherSnapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        
        final switcher = switcherSnapshot.data!;
        
        return FutureBuilder<TestUser?>(
          future: switcher.getCurrentTestUser(),
          builder: (context, snapshot) {
            final currentTestUser = snapshot.data;

            return Column(
              children: [
                // Current test user status
                if (currentTestUser != null)
                  ListTile(
                    leading: const Icon(Icons.person, color: Colors.green),
                    title: Text('Current: ${currentTestUser.displayName}'),
                    subtitle: const Text('Test user active'),
                    trailing: TextButton(
                      onPressed: () => _switchToAnonymous(context),
                      child: const Text('Switch to Anonymous'),
                    ),
                  ),
                
                // Test user options
                ...TestUserSwitcher.availableTestUsers.map((testUser) {
                  final isCurrent = currentTestUser?.username == testUser.username;
                  return ListTile(
                    leading: Icon(
                      isCurrent ? Icons.check_circle : Icons.person_outline,
                      color: isCurrent ? Colors.green : Colors.grey,
                    ),
                    title: Text(testUser.displayName),
                    subtitle: Text('@${testUser.username}'),
                    trailing: isCurrent 
                        ? const Text('Active', style: TextStyle(color: Colors.green))
                        : TextButton(
                            onPressed: () => _switchToTestUser(context, testUser),
                            child: const Text('Switch'),
                          ),
                  );
                }),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _switchToTestUser(BuildContext context, TestUser testUser) async {
    try {
      final switcher = await TestUserSwitcher.create();
      await switcher.switchToTestUser(testUser);
      
      // Get the new user ID and update the notification provider
      final authState = await authService.getAuthState();
      if (authState.isAuthenticated && authState.firebaseUser != null) {
        final newUserId = authState.firebaseUser!.uid;
        if (context.mounted) {
          final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
          await notificationProvider.updateUserId(newUserId);
        }
      }
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Switched to ${testUser.displayName}'),
            backgroundColor: Colors.green,
          ),
        );
        // Close settings and refresh
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error switching user: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _switchToAnonymous(BuildContext context) async {
    try {
      final switcher = await TestUserSwitcher.create();
      await switcher.switchToAnonymous();
      
      // Get the new user ID and update the notification provider
      final authState = await authService.getAuthState();
      if (authState.isAuthenticated && authState.firebaseUser != null) {
        final newUserId = authState.firebaseUser!.uid;
        if (context.mounted) {
          final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
          await notificationProvider.updateUserId(newUserId);
        }
      }
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Switched to anonymous user'),
            backgroundColor: Colors.green,
          ),
        );
        // Close settings and refresh
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error switching to anonymous: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showCleanupDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clean Up Test Data'),
        content: const Text('This will delete all test data from Firebase including:\n\n'
            '• All bets\n'
            '• All rewards\n'
            '• All friendships\n'
            '• All check-ins\n\n'
            'User accounts will be preserved.\n'
            'This action cannot be undone!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _performCleanup(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete Data'),
          ),
        ],
      ),
    );
  }

  Future<void> _performCleanup(BuildContext context) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Cleaning up test data...'),
            ],
          ),
        ),
      );

      // Perform cleanup
      final cleanup = FirebaseCleanup();
      await cleanup.cleanupAllTestData();

      // Close loading dialog
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Test data cleaned up successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      // Close loading dialog
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      // Show error message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error cleaning up data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildDeveloperSection(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: Text('Developer', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        ListTile(
          leading: const Icon(Icons.palette),
          title: const Text('UI Kit (Pokémon Go Style)'),
          subtitle: const Text('Reference for all UI components'),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const UiKitScreen()),
            );
          },
        ),
        // ... other developer entries ...
      ],
    );
  }
} 