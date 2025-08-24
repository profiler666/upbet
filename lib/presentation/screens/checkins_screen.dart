import 'package:flutter/material.dart';
import 'package:upbet/core/theme/design_system.dart';

/// Check-ins screen for tracking active challenges
class CheckinsScreen extends StatelessWidget {
  const CheckinsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Check-ins'),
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
            'Check-ins Screen - Coming Soon!',
            style: UpTypography.headline2,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
} 