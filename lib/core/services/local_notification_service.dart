import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../utils/error_handling.dart';

/// Service for handling local notifications
/// This is a minimal implementation that can be expanded incrementally
class LocalNotificationService {
  static final LocalNotificationService _instance = LocalNotificationService._internal();
  factory LocalNotificationService() => _instance;
  LocalNotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  /// Initialize the notification service
  /// This is a minimal setup that doesn't interfere with existing notifications
  Future<void> initialize() async {
    try {
      print('🔔 [LocalNotificationService] Initializing local notification service...');
      
      // Initialize timezone data
      tz.initializeTimeZones();

      // Android settings
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      
      // iOS settings
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      // Initialize settings
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      // Initialize the plugin
      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Create notification channels for Android
      await _createNotificationChannels();

      print('🔔 [LocalNotificationService] Local notification service initialized successfully');
    } catch (e) {
      print('❌ [LocalNotificationService] Error initializing: $e');
    }
  }

  /// Create notification channels for Android
  Future<void> _createNotificationChannels() async {
    try {
      // General notifications channel
      const generalChannel = AndroidNotificationChannel(
        'betpot_general',
        'BetPot General',
        description: 'General notifications from BetPot',
        importance: Importance.high,
      );

      // Reminder notifications channel
      const reminderChannel = AndroidNotificationChannel(
        'betpot_reminders',
        'BetPot Reminders',
        description: 'Check-in reminders and bet notifications',
        importance: Importance.high,
      );

      await _notifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(generalChannel);

      await _notifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(reminderChannel);

      print('🔔 [LocalNotificationService] Notification channels created');
    } catch (e) {
      print('❌ [LocalNotificationService] Error creating channels: $e');
    }
  }

  /// Schedule a check-in reminder notification
  Future<void> scheduleCheckInReminder({
    required String betId,
    required String challengeText,
    required DateTime reminderTime,
  }) async {
    try {
      final id = _generateNotificationId(betId, 'check_in_reminder');
      
      await _notifications.zonedSchedule(
        id,
        'Check-in Reminder',
        'Your bet "$challengeText" is due in 1 hour!',
        tz.TZDateTime.from(reminderTime, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'betpot_reminders',
            'BetPot Reminders',
            channelDescription: 'Check-in reminders and bet notifications',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'check_in_reminder:$betId',
      );

      print('🔔 [LocalNotificationService] Check-in reminder scheduled for bet $betId at $reminderTime');
    } catch (e) {
      print('❌ [LocalNotificationService] Error scheduling check-in reminder: $e');
    }
  }

  /// Cancel a specific notification
  Future<void> cancelNotification(int id) async {
    try {
      await _notifications.cancel(id);
      print('🔔 [LocalNotificationService] Cancelled notification $id');
    } catch (e) {
      print('❌ [LocalNotificationService] Error cancelling notification: $e');
    }
  }

  /// Cancel all notifications for a specific bet
  Future<void> cancelBetNotifications(String betId) async {
    try {
      // Cancel check-in reminder
      final checkInId = _generateNotificationId(betId, 'check_in_reminder');
      await _notifications.cancel(checkInId);
      
      print('🔔 [LocalNotificationService] Cancelled all notifications for bet $betId');
    } catch (e) {
      print('❌ [LocalNotificationService] Error cancelling bet notifications: $e');
    }
  }

  /// Show an immediate notification (for testing)
  Future<void> showTestNotification() async {
    try {
      await _notifications.show(
        999999, // Use a high ID for test notifications
        'Test Notification',
        'This is a test notification from BetPot',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'betpot_general',
            'BetPot General',
            channelDescription: 'General notifications from BetPot',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
      
      print('🔔 [LocalNotificationService] Test notification shown');
    } catch (e) {
      print('❌ [LocalNotificationService] Error showing test notification: $e');
    }
  }

  /// Handle notification taps
  void _onNotificationTapped(NotificationResponse response) {
    try {
      print('🔔 [LocalNotificationService] Notification tapped: ${response.payload}');
      
      // Parse the payload to determine what action to take
      if (response.payload != null) {
        final parts = response.payload!.split(':');
        if (parts.length == 2) {
          final type = parts[0];
          final data = parts[1];
          
          switch (type) {
            case 'check_in_reminder':
              // TODO: Navigate to bet details screen
              print('🔔 [LocalNotificationService] Should navigate to bet: $data');
              break;
            default:
              print('🔔 [LocalNotificationService] Unknown notification type: $type');
          }
        }
      }
    } catch (e) {
      print('❌ [LocalNotificationService] Error handling notification tap: $e');
    }
  }

  /// Generate a unique notification ID based on bet ID and type
  int _generateNotificationId(String betId, String type) {
    // Create a hash of betId + type to ensure uniqueness
    final hash = betId.hashCode + type.hashCode;
    return hash.abs(); // Ensure positive ID
  }
} 