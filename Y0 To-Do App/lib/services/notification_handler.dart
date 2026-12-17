// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../screens/add_edit_task_screen.dart';
import '../utils/error_handler.dart';

/// Notification Handler component.
/// 
/// Responsible for handling user interactions with notifications (complete, snooze, navigation).
/// Separates response processing from notification scheduling.
class NotificationHandler {
  /// Reference for accessing Riverpod providers.
  static dynamic ref;

  /// Global key for accessing the root Navigator context.
  static GlobalKey<NavigatorState>? navigatorKey;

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
      case 'complete':
        await handleCompleteAction(payload);
        break;
      case 'snooze':
        await handleSnoozeAction(payload);
        break;
      case 'snooze_tomorrow':
        await handleSnoozeTomorrowAction(payload);
        break;
      default:
        // Main notification body tap: navigate to task details screen
        await navigateToTaskDetail(payload);
        break;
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
      if (!Hive.isBoxOpen('tasksBox')) {
        ErrorHandler.logInfo('Tasks box not open, attempting to open...');
        await Hive.openBox<Task>('tasksBox');
      }
      
      final box = Hive.box<Task>('tasksBox');
      final task = box.get(taskId);
      
      if (task != null) {
        if (task.isDone) {
          ErrorHandler.logInfo('Task already completed: $taskId');
          return;
        }
        
        final updatedTask = task.copyWith(isDone: true);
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
        Task? task;
        
        // Search task within Riverpod provider state
        if (ref != null) {
          try {
            final tasks = ref!.read(tasksProvider);
            task = tasks.where((t) => t.id == taskId).firstOrNull;
          } catch (e) {
            ErrorHandler.handleError(e, null, context: 'NotificationHandler.navigateToTaskDetail.riverpod');
          }
        }
        
        // Fall back to direct Hive lookup if not resolved in state
        if (task == null) {
          try {
            if (!Hive.isBoxOpen('tasksBox')) {
              await Hive.openBox<Task>('tasksBox');
            }
            final box = Hive.box<Task>('tasksBox');
            task = box.get(taskId);
          } catch (e) {
            ErrorHandler.handleError(e, null, context: 'NotificationHandler.navigateToTaskDetail.hive');
          }
        }
        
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
          
          if (!Hive.isBoxOpen('tasksBox')) {
            ErrorHandler.logInfo('Tasks box not open, attempting to open...');
            await Hive.openBox<Task>('tasksBox');
          }
          
          final box = Hive.box<Task>('tasksBox');
          final task = box.get(pendingTaskId);
          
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
