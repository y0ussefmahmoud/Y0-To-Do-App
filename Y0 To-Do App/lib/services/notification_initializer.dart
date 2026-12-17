// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import '../utils/error_handler.dart';

/// Notification Initializer component.
/// 
/// Manages system permission requests, timezone setup, and Android/iOS
/// platform channel registrations for local notifications.
class NotificationInitializer {
  /// The underlying local notifications plugin instance.
  final FlutterLocalNotificationsPlugin _plugin;

  /// Tracks initialization status.
  bool _isInitialized = false;

  /// Notification tap callback handler.
  final Function(NotificationResponse)? onNotificationTap;

  /// Background isolate callback for notification action buttons.
  final void Function(NotificationResponse)? onBackgroundNotificationResponse;

  NotificationInitializer(
    this._plugin, {
    this.onNotificationTap,
    this.onBackgroundNotificationResponse,
  });

  /// Initializes notification services, permissions, and platform-specific channels.
  /// 
  /// Returns `true` if initialization succeeded, otherwise `false`.
  Future<bool> initialize() async {
    if (_isInitialized) {
      return true;
    }

    ErrorHandler.logInfo('Starting notification service initialization...');

    try {
      // Request runtime notification permissions
      ErrorHandler.logInfo('Requesting notification permissions...');
      final notificationPermission = await Permission.notification.request();
      if (notificationPermission.isDenied) {
        ErrorHandler.logWarning('Notification permission denied - notifications will not work');
        return false;
      } else if (notificationPermission.isPermanentlyDenied) {
        ErrorHandler.logWarning('Notification permission permanently denied - go to settings to enable');
        return false;
      } else if (notificationPermission.isGranted) {
        ErrorHandler.logSuccess('Notification permission granted successfully');
      }

      // Initialize timezone database
      ErrorHandler.logInfo('Initializing timezone...');
      try {
        tz.initializeTimeZones();
        ErrorHandler.logSuccess('Timezone initialized successfully');
      } catch (e) {
        ErrorHandler.handleError(e, null, context: 'NotificationInitializer.timezone');
        return false;
      }

      // Configure Android platform settings
      ErrorHandler.logInfo('Initializing Android settings...');
      AndroidInitializationSettings? androidInitializationSettings;
      try {
        androidInitializationSettings = const AndroidInitializationSettings(
          '@mipmap/ic_launcher',
        );
        ErrorHandler.logSuccess('Android settings configured successfully');
      } catch (e) {
        ErrorHandler.handleError(e, null, context: 'NotificationInitializer.androidSettings');
        return false;
      }

      // Configure iOS platform settings
      ErrorHandler.logInfo('Initializing iOS settings...');
      DarwinInitializationSettings? darwinInitializationSettings;
      try {
        darwinInitializationSettings = const DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );
        ErrorHandler.logSuccess('iOS settings configured successfully');
      } catch (e) {
        ErrorHandler.handleError(e, null, context: 'NotificationInitializer.iosSettings');
      }

      // Combine platform initialization settings
      ErrorHandler.logInfo('Applying initialization settings...');
      final initializationSettings = InitializationSettings(
        android: androidInitializationSettings,
        iOS: darwinInitializationSettings,
      );

      // Initialize Flutter Local Notifications plugin
      ErrorHandler.logInfo('Initializing Flutter Local Notifications Plugin...');
      await _plugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: onNotificationTap ?? (response) {
          ErrorHandler.logInfo('Notification received: ${response.payload}');
        },
        onDidReceiveBackgroundNotificationResponse: onBackgroundNotificationResponse,
      );
      ErrorHandler.logSuccess('Plugin initialized successfully');

      // Create standard task notification channel for Android
      await _createNotificationChannel();
      
      // Create exact-time task notification channel for Android
      await _createExactNotificationChannel();

      _isInitialized = true;
      ErrorHandler.logSuccess('Notification service initialized completely');
      
      return true;
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationInitializer.initialize');
      return false;
    }
  }

  /// Creates the primary Android notification channel.
  Future<void> _createNotificationChannel() async {
    try {
      const androidChannel = AndroidNotificationChannel(
        'tasks_channel',
        'إشعارات المهام',
        description: 'إشعارات للمهام القريبة من موعدها',
        importance: Importance.high,
        enableVibration: true,
        playSound: true,
      );

      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(androidChannel);
      ErrorHandler.logSuccess('Regular notification channel created successfully');
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationInitializer._createNotificationChannel');
    }
  }

  /// Creates the high-priority exact-time Android notification channel.
  Future<void> _createExactNotificationChannel() async {
    try {
      const exactChannel = AndroidNotificationChannel(
        'exact_tasks_channel',
        'إشعارات المهام الدقيقة',
        description: 'إشعارات تظهر في الوقت المحدد تماماً للمهام',
        importance: Importance.max,
        enableVibration: true,
        playSound: true,
      );

      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(exactChannel);
      ErrorHandler.logSuccess('Exact notification channel created successfully');
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationInitializer._createExactNotificationChannel');
    }
  }

  /// Indicates whether notification initialization has completed successfully.
  bool get isInitialized => _isInitialized;
}
