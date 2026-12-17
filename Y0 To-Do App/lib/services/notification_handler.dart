// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../screens/add_edit_task_screen.dart';
import '../utils/error_handler.dart';
import 'notification_background_handler.dart';
import 'notification_scheduler.dart';

/// Notification Handler component.
/// 
/// Responsible for handling user interactions with notifications (complete, snooze, navigation).
/// Separates response processing from notification scheduling.
class NotificationHandler {
  /// Reference for accessing Riverpod providers.
  static dynamic ref;

  /// Global key for accessing the root Navigator context.
  static GlobalKey<NavigatorState>? navigatorKey;

  /// Scheduler used to reschedule snoozed reminders and dismiss notifications.
  final NotificationScheduler? _scheduler;

  NotificationHandler([this._scheduler]);

  /// Sets the provider reference.
  void setRef(dynamic providerRef) {
    ref = providerRef;
  }

  /// Sets the global navigator key.
  void setNavigatorKey(GlobalKey<NavigatorState> key) {
    navigatorKey = key;
  }

  /// Handles incoming notification tap and action button responses.
  Future<void> handleNotificationTap(NotificationResponse response) async {
    final String? payload = response.payload;
    if (payload == null) return;

    ErrorHandler.logInfo('Notification tapped: $payload');
    ErrorHandler.logDebug('Action type: ${response.actionId}');

    switch (response.actionId) {
      case NotificationActionIds.complete:
        await handleCompleteAction(payload);
        break;
      case NotificationActionIds.snooze:
        await handleSnoozeAction(payload);
        break;
      case NotificationActionIds.snoozeTomorrow:
        await handleSnoozeTomorrowAction(payload);
        break;
      default:
        // Main notification body tap: navigate to task details screen
        await navigateToTaskDetail(payload);
        break;
    }
  }

  /// Resolves a [Task] by [taskId] from Riverpod state first, then directly
  /// from the (possibly encrypted) Hive box for background execution.
  Future<Task?> _resolveTask(String taskId) async {
    if (ref != null) {
      try {
        final task = ref!.read(tasksProvider)
            .where((t) => t.id == taskId)
            .firstOrNull;
        if (task != null) return task;
      } catch (e) {
        ErrorHandler.handleError(e, null, context: 'NotificationHandler._resolveTask.riverpod');
      }
    }

    try {
      final box = await openTasksBox();
      return box?.get(taskId);
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationHandler._resolveTask.hive');
      return null;
    }
  }

  /// Handles the 'complete' notification action.
  /// 
  /// Supports both foreground and background state changes.
  /// Falls back to direct Hive storage operations when provider context is unavailable.
  Future<void> handleCompleteAction(String taskId) async {
    try {
      if (taskId.isEmpty) {
        ErrorHandler.logWarning('Task ID is empty for completion');
        return;
      }

      // Dismiss the tapped notification immediately so it does not linger.
      await _scheduler?.cancelTaskNotification(taskId);

      // Attempt completion via Riverpod if in foreground
      if (ref != null) {
        try {
          await ref!.read(tasksProvider.notifier).toggleDone(taskId);
          ErrorHandler.logSuccess('Task completed via Riverpod: $taskId');
          return;
        } catch (riverpodError) {
          ErrorHandler.handleError(riverpodError, null, context: 'NotificationHandler.handleCompleteAction.riverpod');
          // Fall back to direct Hive storage update
        }
      }
      
      // Direct Hive access for background execution
      final box = await openTasksBox();
      if (box == null) {
        ErrorHandler.logWarning('Tasks box unavailable for completion: $taskId');
        return;
      }

      final task = box.get(taskId);

      if (task != null) {
        if (task.isDone) {
          ErrorHandler.logInfo('Task already completed: $taskId');
          return;
        }

        final updatedTask = task.copyWith(
          isDone: true,
          completedAt: DateTime.now(),
        );
        await box.put(taskId, updatedTask);
        ErrorHandler.logSuccess('Task completed via Hive: $taskId');
        
        // Refresh Riverpod state if in foreground
        if (ref != null) {
          try {
            await ref!.read(tasksProvider.notifier).refresh();
            ErrorHandler.logSuccess('Providers updated successfully');
          } catch (e) {
            ErrorHandler.handleError(e, null, context: 'NotificationHandler.handleCompleteAction.refresh');
          }
        }
      } else {
        ErrorHandler.logWarning('Task not found: $taskId');
      }
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationHandler.handleCompleteAction');
    }
  }

  /// Handles the 15-minute snooze notification action.
  Future<void> handleSnoozeAction(String taskId) async {
    try {
      if (taskId.isEmpty) {
        ErrorHandler.logWarning('Task ID is empty for snooze');
        return;
      }

      final task = await _resolveTask(taskId);
      if (task == null) {
        ErrorHandler.logWarning('Task not found for snooze: $taskId');
        return;
      }

      if (_scheduler == null) {
        ErrorHandler.logWarning('No scheduler available for snooze: $taskId');
        return;
      }

      await _scheduler.snoozeNotification(task, const Duration(minutes: 15));
      ErrorHandler.logInfo('Task snoozed: $taskId');
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationHandler.handleSnoozeAction');
    }
  }

  /// Handles the next-morning snooze notification action.
  Future<void> handleSnoozeTomorrowAction(String taskId) async {
    try {
      if (taskId.isEmpty) {
        ErrorHandler.logWarning('Task ID is empty for snooze tomorrow');
        return;
      }

      final task = await _resolveTask(taskId);
      if (task == null) {
        ErrorHandler.logWarning('Task not found for snooze tomorrow: $taskId');
        return;
      }

      if (_scheduler == null) {
        ErrorHandler.logWarning('No scheduler available for snooze tomorrow: $taskId');
        return;
      }

      await _scheduler.snoozeTomorrowNotification(task);
      ErrorHandler.logInfo('Task snoozed until tomorrow: $taskId');
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationHandler.handleSnoozeTomorrowAction');
    }
  }

  /// Navigates to the task details or edit screen for the specified [taskId].
  Future<void> navigateToTaskDetail(String taskId) async {
    try {
      if (taskId.isEmpty) {
        ErrorHandler.logWarning('Task ID is empty for navigation');
        return;
      }
      
      // Check for available foreground context
      if (navigatorKey?.currentContext != null) {
        final context = navigatorKey!.currentContext!;
        final task = await _resolveTask(taskId);

        if (task != null) {
          if (context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddEditTaskScreen(task: task),
              ),
            );
            ErrorHandler.logSuccess('Navigated to task detail: $taskId');
            return;
          }
        } else {
          ErrorHandler.logWarning('Task not found: $taskId');
        }
      } else {
        ErrorHandler.logInfo('No context available, app might be in background');
      }
      
      // Store pending navigation in SharedPreferences for delayed opening
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('pending_task_navigation', taskId);
      ErrorHandler.logSuccess('Task ID saved for navigation on app open: $taskId');
      
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationHandler.navigateToTaskDetail');
      
      // Persist navigation attempt as fallback
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('pending_task_navigation', taskId);
        ErrorHandler.logSuccess('Task ID saved as fallback: $taskId');
      } catch (prefsError) {
        ErrorHandler.handleError(prefsError, null, context: 'NotificationHandler.navigateToTaskDetail.fallback');
      }
    }
  }

  /// Verifies and executes pending navigations initiated via notification taps.
  /// 
  /// Typically invoked during application initialization.
  Future<void> checkPendingNavigation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final pendingTaskId = prefs.getString('pending_task_navigation');
      
      if (pendingTaskId != null && pendingTaskId.isNotEmpty) {
        ErrorHandler.logInfo('Found pending navigation for task: $pendingTaskId');
        
        // Remove pending key immediately to avoid duplicate invocations
        await prefs.remove('pending_task_navigation');
        
        // Allow brief initialization pause
        await Future.delayed(const Duration(milliseconds: 500));
        
        if (navigatorKey?.currentContext != null) {
          final context = navigatorKey!.currentContext!;
          
          final box = await openTasksBox();
          final task = box?.get(pendingTaskId);
          
          if (task != null) {
            if (context.mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddEditTaskScreen(task: task),
                ),
              );
              ErrorHandler.logSuccess('Navigated to pending task: $pendingTaskId');
            } else {
              ErrorHandler.logWarning('Context no longer valid, resaving task ID');
              await prefs.setString('pending_task_navigation', pendingTaskId);
            }
          } else {
            ErrorHandler.logWarning('Pending task not found: $pendingTaskId');
          }
        } else {
          ErrorHandler.logWarning('NavigatorKey or context not available, resaving task ID');
          await prefs.setString('pending_task_navigation', pendingTaskId);
        }
      }
    } catch (e) {
      ErrorHandler.handleError(e, null, context: 'NotificationHandler.checkPendingNavigation');
    }
  }
}
