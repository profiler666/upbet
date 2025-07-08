import 'package:flutter/material.dart';
import 'package:betpot/domain/bet/models/bet.dart';
import 'package:betpot/presentation/app/app_theme.dart';

class CategoryColorUtil {
  static Color getPrimary(BetCategory category) {
    final categoryName = category.name;
    return BetPotDesignSystem.categoryColors[categoryName] ?? Colors.grey;
  }
  
  static Color getLight(BetCategory category) {
    final categoryName = category.name;
    return BetPotDesignSystem.categoryLightColors[categoryName] ?? Colors.grey.shade200;
  }
} 