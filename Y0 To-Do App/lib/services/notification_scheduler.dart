// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/task.dart';
import '../utils/error_handler.dart';

/// Notification Scheduler component.
/// 
/// Responsible for scheduling, rescheduling, and cancelling local task notifications.
/// Separates scheduling mechanics from user action routing.
class NotificationScheduler {
  /// The underlying local notifications plugin instance.
  final FlutterLocalNotificationsPlugin _plugin;

  /// Tracks whether the scheduler has been initialized.
  bool _isInitialized = false;

  NotificationScheduler(this._plugin);

  /// Initializes the scheduler.
  void initialize() {
    _isInitialized = true;
    ErrorHandler.logInfo('NotificationScheduler initialized');
  }

  /// Schedules a reminder notification for [task] based on [notificationMinutesBefore].
  Future<void> scheduleTaskNotification(Task task, int notificationMinutesBefore) async {
    if (!_isInitialized) {
      ErrorHandler.logWarning('NotificationScheduler not initialized');
      return;
    }

    if (task.dueDate == null || task.isDone) {
      ErrorHandler.logInfo('Task has no due date or is completed: ${task.title}');
      return;
    }

    try {
      final notificationTime = task.dueDate!.subtract(Duration(minutes: notificationMinutesBefore));

      ErrorHandler.logInfo('Scheduling notification for task: ${task.title}');
      ErrorHandler.logDebug('Notification time: $notificationTime');
      ErrorHandler.logDebug('Task time: ${task.dueDate}');
      ErrorHandler.logDebug('Minutes before: $notificationMinutesBefore');

      if (notificationTime.isBefore(DateTime.now())) {
        ErrorHandler.logWarning('Notification time is in the past, skipping');
        return;
      }

      await _plugin.zonedSchedule(
        (task.id.hashCode & 0x7FFFFFFF),
        'تذكير بمهمة',
        task.title,
        tz.TZDateTime.from(notificationTime, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'tasks_channel',
            'إشعارات المهام',
            channelDescription: 'إشعارات للمهام القريبة من موعدها',
            importance: Importance.high,
            priority: Priority.high,
            enableVibration: true,
            playSound: true,
            icon: null,
            actions: [
              AndroidNotificationAction(
                'complete',
                'إكمال',
                titleColor: Color(0xFF06D6A0),
              ),
              AndroidNotificationAction(
                'snooze',
                'تأجيل (15 د)',
                titleColor: Color(0xFF6366F1),
              ),
              AndroidNotificationAction(
                'snooze_tomorrow',
                'صباح الغد',
                titleColor: Color(0xFFFF9800),
              ),
            ],
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            categoryIdentifier: 'tasks_category',
          ),
        ),
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: task.id,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );

      ErrorHandler.logSuccess('Notification scheduled for task: ${task.title}');
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationScheduler.scheduleTaskNotification');
    }
  }

  /// Schedules an exact-time notification for [task] at its due date.
  Future<void> scheduleExactTimeNotification(Task task) async {
    if (!_isInitialized) {
      ErrorHandler.logWarning('NotificationScheduler not initialized');
      return;
    }

    if (task.dueDate == null || task.isDone) {
      ErrorHandler.logInfo('Task has no due date or is completed: ${task.title}');
      return;
    }

    try {
      final notificationTime = task.dueDate!;

      ErrorHandler.logInfo('Scheduling exact time notification for task: ${task.title}');
      ErrorHandler.logDebug('Exact notification time: $notificationTime');

      if (notificationTime.isBefore(DateTime.now())) {
        ErrorHandler.logWarning('Task time is in the past, skipping');
        return;
      }

      await _plugin.zonedSchedule(
        ((task.id.hashCode + 2000) & 0x7FFFFFFF),
        'مهمة مستحقة الآن',
        task.title,
        tz.TZDateTime.from(notificationTime, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'exact_tasks_channel',
            'إشعارات المهام الدقيقة',
            channelDescription: 'إشعارات تظهر في الوقت المحدد تماماً للمهام',
            importance: Importance.max,
            priority: Priority.max,
            enableVibration: true,
            playSound: true,
            icon: null,
            actions: [
              AndroidNotificationAction(
                'complete',
                'إكمال',
                titleColor: Color(0xFF06D6A0),
              ),
              AndroidNotificationAction(
                'snooze',
                'تأجيل (15 د)',
                titleColor: Color(0xFF6366F1),
              ),
              AndroidNotificationAction(
                'snooze_tomorrow',
                'صباح الغد',
                titleColor: Color(0xFFFF9800),
              ),
            ],
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            categoryIdentifier: 'exact_tasks_category',
          ),
        ),
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: task.id,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );

      ErrorHandler.logSuccess('Exact time notification scheduled for task: ${task.title}');
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationScheduler.scheduleExactTimeNotification');
    }
  }

  /// Cancels any scheduled notification associated with [taskId].
  Future<void> cancelTaskNotification(String taskId) async {
    if (!_isInitialized) return;

    try {
      await _plugin.cancel(taskId.hashCode & 0x7FFFFFFF);
      await _plugin.cancel((taskId.hashCode + 2000) & 0x7FFFFFFF);
      ErrorHandler.logSuccess('Notification cancelled for task: $taskId');
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationScheduler.cancelTaskNotification');
    }
  }

  /// Cancels all pending notifications across the app.
  Future<void> cancelAllNotifications() async {
    if (!_isInitialized) return;

    try {
      await _plugin.cancelAll();
      ErrorHandler.logSuccess('All notifications cancelled');
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationScheduler.cancelAllNotifications');
    }
  }

  /// Dispatches an immediate system notification.
  Future<void> showInstantNotification(String title, String body) async {
    if (!_isInitialized) {
      ErrorHandler.logWarning('NotificationScheduler not initialized');
      return;
    }

    try {
      final notificationId = DateTime.now().millisecondsSinceEpoch.remainder(100000);
      
      await _plugin.show(
        notificationId,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'tasks_channel',
            'إشعارات المهام',
            channelDescription: 'إشعارات للمهام القريبة من موعدها',
            importance: Importance.high,
            priority: Priority.high,
            enableVibration: true,
            playSound: true,
            icon: null,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );

      ErrorHandler.logSuccess('Instant notification sent: $title');
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationScheduler.showInstantNotification');
    }
  }

  /// Snoozes a task reminder notification by 15 minutes.
  Future<void> snoozeNotification(String taskId) async {
    if (!_isInitialized) return;

    try {
      final snoozeTime = DateTime.now().add(const Duration(minutes: 15));
      
      await _plugin.zonedSchedule(
        ((taskId.hashCode + 1000) & 0x7FFFFFFF),
        'تذكير مؤجل',
        'تم تأجيل هذا الإشعار لـ 15 دقيقة',
        tz.TZDateTime.from(snoozeTime, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'tasks_channel',
            'إشعارات المهام',
            channelDescription: 'إشعارات للمهام القريبة من موعدها',
            importance: Importance.high,
            priority: Priority.high,
            enableVibration: true,
            playSound: true,
            icon: null,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: taskId,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );

      ErrorHandler.logSuccess('Notification snoozed for task: $taskId');
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationScheduler.snoozeNotification');
    }
  }

  /// Snoozes a task reminder notification until 9:00 AM tomorrow.
  Future<void> snoozeTomorrowNotification(String taskId) async {
    if (!_isInitialized) return;

    try {
      final now = DateTime.now();
      final tomorrowNineAm = DateTime(now.year, now.month, now.day + 1, 9, 0);

      await _plugin.zonedSchedule(
        ((taskId.hashCode + 1500) & 0x7FFFFFFF),
        'تذكير مؤجل للغد',
        'تم تأجيل هذا الإشعار إلى صباح الغد (9:00 ص)',
        tz.TZDateTime.from(tomorrowNineAm, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'tasks_channel',
            'إشعارات المهام',
            channelDescription: 'إشعارات للمهام القريبة من موعدها',
            importance: Importance.high,
            priority: Priority.high,
            enableVibration: true,
            playSound: true,
            icon: null,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: taskId,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );

      ErrorHandler.logSuccess('Notification snoozed until tomorrow 9AM for task: $taskId');
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationScheduler.snoozeTomorrowNotification');
    }
  }

  /// Retrieves a list of all pending notification requests.
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (!_isInitialized) return [];

    try {
      return await _plugin.pendingNotificationRequests();
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationScheduler.getPendingNotifications');
      return [];
    }
  }
}
