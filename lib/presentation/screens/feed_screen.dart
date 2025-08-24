import 'package:flutter/material.dart';
import 'package:upbet/core/theme/design_system.dart';

/// Feed screen for browsing public challenges
class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upbet Feed'),
        backgroundColor: UpColors.primary,
        foregroundColor: UpColors.onPrimary,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [UpColors.primary, UpColors.primaryLight],
          ),
        ),
        child: const Center(
          child: Text(
            'Feed Screen - Coming Soon!',
            style: UpTypography.headline2,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
} 