// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/task.dart';
import 'notification_scheduler.dart';
import 'notification_handler.dart';
import 'notification_initializer.dart';
import 'notification_background_handler.dart';

/// Local Notification Service facade.
/// 
/// Coordinates notification initialization, scheduling, and event handling
/// across dedicated modules:
/// - [NotificationInitializer]: Handles platform permissions and plugin setup.
/// - [NotificationScheduler]: Manages task notification scheduling and cancellations.
/// - [NotificationHandler]: Dispatches user tap events and notification actions.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  
  factory NotificationService() => _instance;
  
  NotificationService._internal() {
    _initializeComponents();
  }

  /// The underlying local notifications plugin instance.
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  
  /// Notification setup coordinator.
  late final NotificationInitializer _initializer;
  
  /// Notification scheduler coordinator.
  late final NotificationScheduler _scheduler;
  
  /// Notification interaction handler.
  late final NotificationHandler _handler;

  /// Initializes internal modular sub-components.
  void _initializeComponents() {
    _initializer = NotificationInitializer(
      _plugin,
      onNotificationTap: onNotificationTapped,
      onBackgroundNotificationResponse: notificationBackgroundHandler,
    );
    _scheduler = NotificationScheduler(_plugin);
    _handler = NotificationHandler(_scheduler);
  }

  /// Initializes the local notification service.
  /// 
  /// Returns `true` if initialization succeeded, otherwise `false`.
  Future<bool> initialize() async {
    final success = await _initializer.initialize();
    if (success) {
      _scheduler.initialize();
    }
    
    return success;
  }

  /// Schedules a reminder notification for the specified [task].
  /// 
  /// [notificationMinutesBefore] specifies the lead time before the due date.
  Future<void> scheduleTaskNotification(Task task, int notificationMinutesBefore) async {
    await _scheduler.scheduleTaskNotification(task, notificationMinutesBefore);
  }

  /// Schedules an exact-time notification for the specified [task].
  Future<void> scheduleExactTimeNotification(Task task) async {
    await _scheduler.scheduleExactTimeNotification(task);
  }

  /// Cancels any scheduled notification associated with [taskId].
  Future<void> cancelTaskNotification(String taskId) async {
    await _scheduler.cancelTaskNotification(taskId);
  }

  /// Cancels all pending notifications across the app.
  Future<void> cancelAllNotifications() async {
    await _scheduler.cancelAllNotifications();
  }

  /// Displays an immediate notification.
  Future<void> showInstantNotification(String title, String body) async {
    await _scheduler.showInstantNotification(title, body);
  }

  /// Retrieves a list of all currently pending notifications.
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _scheduler.getPendingNotifications();
  }

  /// Snoozes all reminders for [task] by [delay].
  Future<void> snoozeNotification(Task task, Duration delay) async {
    await _scheduler.snoozeNotification(task, delay);
  }

  /// Snoozes all reminders for [task] until 9:00 AM tomorrow.
  Future<void> snoozeTomorrowNotification(Task task) async {
    await _scheduler.snoozeTomorrowNotification(task);
  }

  /// Registers the root Navigator key for UI routing upon notification tap.
  void setNavigatorKey(GlobalKey<NavigatorState> key) {
    _handler.setNavigatorKey(key);
  }

  /// Registers a provider reference for executing state changes from notifications.
  void setRef(dynamic providerRef) {
    _handler.setRef(providerRef);
  }

  /// Checks for any pending navigation triggered by an initial notification launch.
  Future<void> checkPendingNavigation() async {
    await _handler.checkPendingNavigation();
  }

  /// Dispatches notification tap responses to the handler.
  void onNotificationTapped(NotificationResponse response) {
    _handler.handleNotificationTap(response);
  }
}
