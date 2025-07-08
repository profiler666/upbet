import 'package:flutter/material.dart';
import 'presentation/screens/dev/ui_kit_screen.dart';
import 'presentation/app/app_theme.dart';

void main() {
  runApp(const UIKitPreviewApp());
}

class UIKitPreviewApp extends StatelessWidget {
  const UIKitPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BetPot UI Kit Preview',
      theme: AppTheme.theme,
      home: const UiKitScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
} 