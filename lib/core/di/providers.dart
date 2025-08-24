import 'package:provider/provider.dart';
import 'package:upbet/presentation/providers/auth_provider.dart';

/// Centralized dependency injection providers for the Upbet app
class AppProviders {
  static List<ChangeNotifierProvider> get providers => [
    ChangeNotifierProvider<AuthProvider>(
      create: (_) => AuthProvider(),
    ),
  ];
} 