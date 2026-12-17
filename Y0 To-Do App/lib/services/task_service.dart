// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

/// Task Service - Presentation and Business Logic Coordination.
/// 
/// Encapsulates operations related to tasks, separating presentation widgets
/// from underlying state notifier and repository mechanisms.
/// 
/// Key Responsibilities:
/// - Task CRUD operations with notification management
/// - Task completion toggling
/// - Notification rescheduling based on settings changes
/// - Task lookup and validation
class TaskService {
  final WidgetRef _ref;

  TaskService(this._ref);

  /// Toggles the completion status of a task and manages reminders.
  Future<void> toggleTaskCompletion(String taskId) async {
    await _ref.read(tasksProvider.notifier).toggleDone(taskId);
  }

  /// Updates an existing task and reschedules reminders if applicable.
  Future<void> updateTask(Task task) async {
    await _ref.read(tasksProvider.notifier).update(task);
  }

  /// Adds a new task and schedules notifications if enabled.
  Future<void> addTask(Task task) async {
    await _ref.read(tasksProvider.notifier).add(task);
  }

  /// Deletes a task by [taskId] and cancels reminders.
  Future<void> deleteTask(String taskId) async {
    await _ref.read(tasksProvider.notifier).delete(taskId);
  }

  /// Marks a task as not completed / failed and cancels its reminders.
  Future<void> markTaskNotCompleted(String taskId) async {
    await _ref.read(tasksProvider.notifier).markNotCompleted(taskId);
  }

  /// Restores a failed task back to the active pending list.
  Future<void> restoreTask(String taskId) async {
    await _ref.read(tasksProvider.notifier).restoreTask(taskId);
  }

  /// Reschedules all notifications based on current settings.
  Future<void> rescheduleAllNotifications() async {
    await _ref.read(tasksProvider.notifier).rescheduleAllNotifications();
  }

  /// Returns all currently loaded tasks.
  List<Task> getAllTasks() {
    return _ref.read(tasksProvider);
  }

  /// Finds and returns a task by [taskId], or null if not found.
  Task? getTaskById(String taskId) {
    final tasks = _ref.read(tasksProvider);
    try {
      return tasks.firstWhere((task) => task.id == taskId);
    } catch (e) {
      return null;
    }
  }
}
