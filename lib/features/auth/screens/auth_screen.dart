import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:provider/provider.dart';
import 'package:betpot/features/auth/providers/auth_provider.dart' as auth;
import '../widgets/auth_provider_buttons.dart';
import '../widgets/profile_editor.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isSigningIn = false;

  @override
  void initState() {
    super.initState();
    // Sign in anonymously when screen is first shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (firebase_auth.FirebaseAuth.instance.currentUser == null) {
        _signInAnonymously();
      }
    });
  }

  Future<void> _signInAnonymously() async {
    setState(() => _isSigningIn = true);
    try {
      await context.read<auth.AuthProvider>().signInAnonymously();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to sign in: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSigningIn = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = firebase_auth.FirebaseAuth.instance.currentUser;
    
    if (user == null) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Welcome to BetPot',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                SizedBox(height: 32.h),
                if (_isSigningIn)
                  const CircularProgressIndicator()
                else
                  Column(
                    children: [
                      const AuthProviderButtons(),
                      SizedBox(height: 16.h),
                      Text(
                        'You can continue as a guest or sign in with Google to sync your data across devices',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      );
    }

    // User is signed in, show profile editor
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<auth.AuthProvider>().signOut();
              if (mounted) {
                await _signInAnonymously(); // Sign in anonymously after logout
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ProfileEditor(),
            ],
          ),
        ),
      ),
    );
  }
} 