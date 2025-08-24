import 'package:flutter/material.dart';
import 'package:upbet/core/theme/design_system.dart';

/// Scores screen for viewing completed challenges
class ScoresScreen extends StatelessWidget {
  const ScoresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scores'),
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
            'Scores Screen - Coming Soon!',
            style: UpTypography.headline2,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
} 