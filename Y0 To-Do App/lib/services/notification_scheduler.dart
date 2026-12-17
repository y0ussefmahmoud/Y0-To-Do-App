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

/// Notification action identifiers shared by the scheduler, handler,
/// and the background notification entrypoint.
abstract final class NotificationActionIds {
  /// Marks the task as completed.
  static const String complete = 'complete';

  /// Snoozes the reminder by 15 minutes.
  static const String snooze = 'snooze';

  /// Snoozes the reminder until 9:00 AM the next day.
  static const String snoozeTomorrow = 'snooze_tomorrow';
}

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

  /// Notification ID for the standard reminder scheduled before the due date.
  static int reminderNotificationId(String taskId) => taskId.hashCode & 0x7FFFFFFF;

  /// Notification ID for the exact-time reminder fired at the due date.
  static int exactNotificationId(String taskId) => (taskId.hashCode + 2000) & 0x7FFFFFFF;

  /// Notification ID for the 15-minute snoozed reminder.
  static int snoozeNotificationId(String taskId) => (taskId.hashCode + 1000) & 0x7FFFFFFF;

  /// Notification ID for the next-morning snoozed reminder.
  static int snoozeTomorrowNotificationId(String taskId) => (taskId.hashCode + 1500) & 0x7FFFFFFF;

  /// All notification IDs associated with [taskId] (scheduled and snoozed variants).
  static List<int> allNotificationIds(String taskId) => [
        reminderNotificationId(taskId),
        exactNotificationId(taskId),
        snoozeNotificationId(taskId),
        snoozeTomorrowNotificationId(taskId),
      ];

  /// Builds the shared notification details including the action buttons.
  NotificationDetails _buildTaskNotificationDetails({
    required String channelId,
    required String channelName,
    required String channelDescription,
    required Importance importance,
    required Priority priority,
    required String categoryIdentifier,
  }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: importance,
        priority: priority,
        enableVibration: true,
        playSound: true,
        icon: null,
        actions: const [
          AndroidNotificationAction(
            NotificationActionIds.complete,
            'إكمال',
            titleColor: Color(0xFF06D6A0),
          ),
          AndroidNotificationAction(
            NotificationActionIds.snooze,
            'تأجيل (15 د)',
            titleColor: Color(0xFF6366F1),
          ),
          AndroidNotificationAction(
            NotificationActionIds.snoozeTomorrow,
            'صباح الغد',
            titleColor: Color(0xFFFF9800),
          ),
        ],
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        categoryIdentifier: categoryIdentifier,
      ),
    );
  }

  /// Cancels every pending and shown notification associated with [taskId].
  Future<void> _cancelAllTaskNotifications(String taskId) async {
    for (final id in allNotificationIds(taskId)) {
      await _plugin.cancel(id);
    }
  }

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
        reminderNotificationId(task.id),
        'تذكير بمهمة',
        task.title,
        tz.TZDateTime.from(notificationTime, tz.local),
        _buildTaskNotificationDetails(
          channelId: 'tasks_channel',
          channelName: 'إشعارات المهام',
          channelDescription: 'إشعارات للمهام القريبة من موعدها',
          importance: Importance.high,
          priority: Priority.high,
          categoryIdentifier: 'tasks_category',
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
        exactNotificationId(task.id),
        'مهمة مستحقة الآن',
        task.title,
        tz.TZDateTime.from(notificationTime, tz.local),
        _buildTaskNotificationDetails(
          channelId: 'exact_tasks_channel',
          channelName: 'إشعارات المهام الدقيقة',
          channelDescription: 'إشعارات تظهر في الوقت المحدد تماماً للمهام',
          importance: Importance.max,
          priority: Priority.max,
          categoryIdentifier: 'exact_tasks_category',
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
      await _cancelAllTaskNotifications(taskId);
      ErrorHandler.logSuccess('All notifications cancelled for task: $taskId');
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

  /// Snoozes all reminders for [task] by [delay].
  ///
  /// Cancels every existing notification for the task (including the one that
  /// was tapped) and schedules a single snoozed reminder that retains the
  /// Complete / Snooze / Tomorrow action buttons.
  Future<void> snoozeNotification(Task task, Duration delay) async {
    if (!_isInitialized) return;

    try {
      await _cancelAllTaskNotifications(task.id);

      final snoozeTime = DateTime.now().add(delay);

      await _plugin.zonedSchedule(
        snoozeNotificationId(task.id),
        'تذكير مؤجل',
        task.title,
        tz.TZDateTime.from(snoozeTime, tz.local),
        _buildTaskNotificationDetails(
          channelId: 'tasks_channel',
          channelName: 'إشعارات المهام',
          channelDescription: 'إشعارات للمهام القريبة من موعدها',
          importance: Importance.high,
          priority: Priority.high,
          categoryIdentifier: 'tasks_category',
        ),
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: task.id,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );

      ErrorHandler.logSuccess('Notification snoozed for task: ${task.id}');
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationScheduler.snoozeNotification');
    }
  }

  /// Snoozes all reminders for [task] until 9:00 AM tomorrow.
  ///
  /// Cancels every existing notification for the task and schedules a single
  /// snoozed reminder that retains the action buttons.
  Future<void> snoozeTomorrowNotification(Task task) async {
    if (!_isInitialized) return;

    try {
      await _cancelAllTaskNotifications(task.id);

      final now = DateTime.now();
      final tomorrowNineAm = DateTime(now.year, now.month, now.day + 1, 9, 0);

      await _plugin.zonedSchedule(
        snoozeTomorrowNotificationId(task.id),
        'تذكير مؤجل للغد',
        task.title,
        tz.TZDateTime.from(tomorrowNineAm, tz.local),
        _buildTaskNotificationDetails(
          channelId: 'tasks_channel',
          channelName: 'إشعارات المهام',
          channelDescription: 'إشعارات للمهام القريبة من موعدها',
          importance: Importance.high,
          priority: Priority.high,
          categoryIdentifier: 'tasks_category',
        ),
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: task.id,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );

      ErrorHandler.logSuccess('Notification snoozed until tomorrow 9AM for task: ${task.id}');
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
