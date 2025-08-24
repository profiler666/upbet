import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:upbet/core/theme/design_system.dart';
import 'package:upbet/core/di/providers.dart';
import 'package:upbet/core/strings.dart';
import 'package:upbet/core/storage/local_storage.dart';
import 'package:upbet/presentation/app.dart';
import 'package:upbet/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize local storage
  await LocalStorage.init();
  
  runApp(const UpbetApp());
}

class UpbetApp extends StatelessWidget {
  const UpbetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: AppProviders.providers,
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: UpbetTheme.lightTheme,
        home: const App(),
      ),
    );
  }
}