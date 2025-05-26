import 'package:flutter/material.dart';

/// Constants related to bet categories and their display properties
class BetCategory {
  final String name;
  final IconData icon;
  final String description;

  const BetCategory({
    required this.name,
    required this.icon,
    required this.description,
  });

  static const List<BetCategory> all = [
    BetCategory(
      name: 'Wellness',
      icon: Icons.spa,
      description: 'Health, mindfulness, and self-care goals',
    ),
    BetCategory(
      name: 'Productivity',
      icon: Icons.work,
      description: 'Work, study, and efficiency goals',
    ),
    BetCategory(
      name: 'Learning',
      icon: Icons.school,
      description: 'Education and skill development goals',
    ),
    BetCategory(
      name: 'Fitness',
      icon: Icons.fitness_center,
      description: 'Exercise and physical activity goals',
    ),
    BetCategory(
      name: 'Other',
      icon: Icons.more_horiz,
      description: 'Other personal goals',
    ),
  ];
}

/// Constants related to bet frequency options
class BetFrequency {
  final String name;
  final String description;
  final Duration interval;

  const BetFrequency({
    required this.name,
    required this.description,
    required this.interval,
  });

  static const List<BetFrequency> all = [
    BetFrequency(
      name: 'Every Minute',
      description: 'Check in every minute (for testing)',
      interval: Duration(minutes: 1),
    ),
    BetFrequency(
      name: 'Daily',
      description: 'Check in every day',
      interval: Duration(days: 1),
    ),
    BetFrequency(
      name: 'Weekly',
      description: 'Check in once per week',
      interval: Duration(days: 7),
    ),
    BetFrequency(
      name: 'Monthly',
      description: 'Check in once per month',
      interval: Duration(days: 30),
    ),
  ];
}

/// Constants related to reward pot configuration
class RewardPotConstants {
  /// Minimum monetary contribution amount
  static const double minMonetaryContribution = 0.25;
  
  /// Maximum monetary contribution amount
  static const double maxMonetaryContribution = 100.0;
  
  /// Minimum number of contributions required in a pot
  static const int minContributions = 1;
  
  /// Default duration for a new bet (28 days)
  static const Duration defaultBetDuration = Duration(days: 28);
  
  /// Maximum duration for a bet (365 days)
  static const Duration maxBetDuration = Duration(days: 365);
  
  /// Minimum duration for a bet (1 day)
  static const Duration minBetDuration = Duration(days: 1);
}

/// Preset non-monetary rewards that can be selected
class PresetReward {
  final String name;
  final String category;
  final IconData icon;

  const PresetReward({
    required this.name,
    required this.category,
    required this.icon,
  });

  static const List<PresetReward> all = [
    PresetReward(
      name: 'Coffee',
      category: 'Food & Drink',
      icon: Icons.coffee,
    ),
    PresetReward(
      name: 'Movie Night',
      category: 'Entertainment',
      icon: Icons.movie,
    ),
    PresetReward(
      name: 'Dinner',
      category: 'Food & Drink',
      icon: Icons.restaurant,
    ),
    PresetReward(
      name: 'Game Night',
      category: 'Entertainment',
      icon: Icons.sports_esports,
    ),
    PresetReward(
      name: 'Shopping Spree',
      category: 'Shopping',
      icon: Icons.shopping_bag,
    ),
    PresetReward(
      name: 'Spa Day',
      category: 'Wellness',
      icon: Icons.spa,
    ),
  ];
} 