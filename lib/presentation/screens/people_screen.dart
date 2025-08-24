import 'package:flutter/material.dart';
import 'package:upbet/core/theme/design_system.dart';

/// People screen for social features and following users
class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('People'),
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
            'People Screen - Coming Soon!',
            style: UpTypography.headline2,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
} 