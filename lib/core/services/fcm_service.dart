import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
import '../storage/secure_storage.dart';
import '../utils/error_handling.dart';
import '../../domain/user/repositories/user_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Service for handling Firebase Cloud Messaging (FCM)
/// This is a minimal implementation that can be expanded incrementally
class FCMService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final SecureStorage _storage = SecureStorage();
  final UserRepository? _userRepository;
  
  FCMService({UserRepository? userRepository}) : _userRepository = userRepository;
  
  /// Initialize FCM service
  /// This is a minimal setup that doesn't interfere with existing notifications
  Future<void> initialize() async {
    try {
      print('🔔 [FCMService] Initializing FCM service...');
      
      // Request permission (Android only for now)
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      
      print('🔔 [FCMService] Permission status: ${settings.authorizationStatus}');
      
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        // Get FCM token
        String? token = await _messaging.getToken();
        if (token != null) {
          print('🔔 [FCMService] FCM token obtained: ${token.substring(0, 20)}...');
          await _saveFCMToken(token);
        } else {
          print('🔔 [FCMService] No FCM token available');
        }
        
        // Listen for token refresh
        _messaging.onTokenRefresh.listen((newToken) {
          print('🔔 [FCMService] FCM token refreshed');
          _saveFCMToken(newToken);
        });
        
        print('🔔 [FCMService] FCM service initialized successfully');
      } else {
        print('🔔 [FCMService] FCM permission denied');
      }
    } catch (e) {
      print('❌ [FCMService] Error initializing FCM: $e');
      // Don't throw - FCM is not critical for app functionality
    }
  }
  
  /// Save FCM token to secure storage
  Future<void> _saveFCMToken(String token) async {
    try {
      await _storage.setValue('fcm_token', token);
      print('🔔 [FCMService] FCM token saved to secure storage');
      
      // Also save to user profile if repository is available
      if (_userRepository != null) {
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser != null) {
          await _userRepository!.updateFCMToken(currentUser.uid, token);
          print('🔔 [FCMService] FCM token saved to user profile');
        }
      }
    } catch (e) {
      print('❌ [FCMService] Error saving FCM token: $e');
    }
  }
  
  /// Get the current FCM token
  Future<String?> getFCMToken() async {
    try {
      return await _storage.getValue('fcm_token');
    } catch (e) {
      print('❌ [FCMService] Error reading FCM token: $e');
      return null;
    }
  }
  
  /// Check if FCM is available and authorized
  Future<bool> isAvailable() async {
    try {
      final token = await getFCMToken();
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
} 