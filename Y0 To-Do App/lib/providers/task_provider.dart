// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/task.dart';
import '../models/task_category.dart';
import '../models/task_filter.dart';
import '../models/sub_task.dart';
import '../repositories/task_repository.dart';
import '../providers/settings_provider.dart';
import '../providers/ai_provider.dart';
import '../utils/error_handler.dart';

/// Provider exposing the opened Task Hive Box.
final tasksBoxProvider = Provider<Box<Task>>((ref) {
  final box = Hive.box<Task>('tasksBox');
  return box;
});

/// Provider exposing the TaskRepository backed by tasksBoxProvider.
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final box = ref.watch(tasksBoxProvider);
  return TaskRepository(box);
});

/// StateNotifier managing the master collection of tasks.
///
/// Handles CRUD operations, status toggling, drag-and-drop reordering,
/// and automated recurring occurrence scheduling.
class TasksNotifier extends StateNotifier<List<Task>> {
  /// Initializes the task notifier with all persisted records from the repository.
  TasksNotifier(this._repo, this._ref) : super(_repo.getAll());

  final TaskRepository _repo;
  final Ref _ref;

  /// Refreshes task state from the repository and resets pagination.
  Future<void> refresh() async {
    try {
      state = _repo.getAll();
      resetPagination();
      ErrorHandler.logSuccess('Tasks refreshed successfully');
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'TasksNotifier.refresh');
    }
  }

  /// Adds a new task to storage and updates state.
  ///
  /// Automatically sets sortOrder to place the new task after existing active pending tasks,
  /// preserving chronological oldest-first default ordering.
  Future<void> addTask(Task task) async {
    try {
      final currentTasks = _repo.getAll();
      final activePending = currentTasks.where((t) => !t.isDone && !t.isArchived).toList();
      final nextSortOrder = activePending.isEmpty
          ? 0
          : (activePending.map((t) => t.sortOrder).reduce((a, b) => a > b ? a : b) + 1);
      final taskWithOrder = task.copyWith(
        sortOrder: task.sortOrder > 0 ? task.sortOrder : nextSortOrder,
      );

      await _repo.add(taskWithOrder);
      state = [...state, taskWithOrder];
      
      // Schedule reminder notification if due date is present
      if (task.dueDate != null) {
        final settings = _ref.read(settingsProvider);
        if (settings.notificationsEnabled) {
          final notificationService = _ref.read(notificationServiceProvider);
          await notificationService.scheduleTaskNotification(
            taskWithOrder,
            settings.notificationMinutesBefore,
          );
          
          if (settings.exactTimeNotificationsEnabled) {
            await notificationService.scheduleExactTimeNotification(taskWithOrder);
          }
        }
      }
      
      await refresh();
      ErrorHandler.logSuccess('Task added successfully: ${task.title}');
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'TasksNotifier.add');
      try {
        await refresh();
      } catch (refreshError) {
        ErrorHandler.handleError(refreshError, stackTrace, context: 'TasksNotifier.add.refresh');
      }
    }
  }

  /// Alias for addTask for backward compatibility.
  Future<void> add(Task task) => addTask(task);

  /// Updates an existing task and reschedules reminder notifications.
  Future<void> update(Task task) async {
    try {
      final notificationService = _ref.read(notificationServiceProvider);
      await notificationService.cancelTaskNotification(task.id);
      
      await _repo.update(task);
      
      final settings = _ref.read(settingsProvider);
      if (settings.notificationsEnabled && !task.isDone && task.dueDate != null) {
        await notificationService.scheduleTaskNotification(task, settings.notificationMinutesBefore);
        
        if (settings.exactTimeNotificationsEnabled) {
          await notificationService.scheduleExactTimeNotification(task);
        }
      }
      
      await refresh();
      ErrorHandler.logSuccess('Task updated successfully: ${task.title}');
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'TasksNotifier.update');
      try {
        await refresh();
      } catch (refreshError) {
        ErrorHandler.handleError(refreshError, null, context: 'TasksNotifier.update.refresh');
      }
    }
  }

  /// Deletes a task by [id] and cancels pending notifications.
  Future<void> delete(String id) async {
    try {
      final notificationService = _ref.read(notificationServiceProvider);
      await notificationService.cancelTaskNotification(id);
      
      await _repo.delete(id);
      await refresh();
      ErrorHandler.logSuccess('Task deleted successfully: $id');
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'TasksNotifier.delete');
      try {
        await refresh();
      } catch (refreshError) {
        ErrorHandler.handleError(refreshError, null, context: 'TasksNotifier.delete.refresh');
      }
    }
  }

  /// Toggles completion status for task [id].
  ///
  /// Cancels or reschedules notifications accordingly and spawns the next occurrence
  /// if the task has an active recurrence rule.
  Future<void> toggleDone(String id) async {
    try {
      final tasks = _repo.getAll();
      final task = tasks.firstWhere((t) => t.id == id);
      
      final notificationService = _ref.read(notificationServiceProvider);
      
      final wasDone = task.isDone;
      if (wasDone) {
        final settings = _ref.read(settingsProvider);
        if (settings.notificationsEnabled && task.dueDate != null) {
          await notificationService.scheduleTaskNotification(task, settings.notificationMinutesBefore);
          
          if (settings.exactTimeNotificationsEnabled) {
            await notificationService.scheduleExactTimeNotification(task);
          }
        }
      } else {
        await notificationService.cancelTaskNotification(id);
      }
      
      await _repo.toggleDone(id);

      // Automated recurring occurrence generation upon completion
      if (!wasDone && task.isRecurring && task.dueDate != null) {
        final nextDueDate = task.recurrenceRule!.calculateNextDueDate(task.dueDate!);
        if (nextDueDate != null) {
          final freshSubtasks = task.subtasks.map((s) => s.copyWith(isDone: false)).toList();
          final nextOccurrence = Task(
            id: const Uuid().v4(),
            title: task.title,
            note: task.note,
            dueDate: nextDueDate,
            priority: task.priority,
            category: task.category,
            recurrenceRule: task.recurrenceRule,
            subtasks: freshSubtasks,
            tags: List<String>.from(task.tags),
            isDone: false,
          );
          await addTask(nextOccurrence);
          ErrorHandler.logSuccess('Next recurring task spawned for date: $nextDueDate');
        }
      }
      
      await refresh();
      ErrorHandler.logSuccess('Task status toggled successfully: $id');
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'TasksNotifier.toggleDone');
      try {
        await refresh();
      } catch (refreshError) {
        ErrorHandler.handleError(refreshError, null, context: 'TasksNotifier.toggleDone.refresh');
      }
    }
  }

  /// Marks a task as not completed / failed.
  ///
  /// The task keeps [Task.isDone] false and stores the failure timestamp in
  /// [Task.completedAt], which makes it [Task.isFailed] and [Task.isArchived].
  /// Pending notifications for the task are cancelled.
  Future<void> markNotCompleted(String id) async {
    try {
      final notificationService = _ref.read(notificationServiceProvider);
      await notificationService.cancelTaskNotification(id);

      await _repo.markAsFailed(id);
      await refresh();
      ErrorHandler.logSuccess('Task marked as not completed: $id');
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'TasksNotifier.markNotCompleted');
      try {
        await refresh();
      } catch (refreshError) {
        ErrorHandler.handleError(refreshError, null, context: 'TasksNotifier.markNotCompleted.refresh');
      }
    }
  }

  /// Restores a failed task back to the active pending list.
  Future<void> restoreTask(String id) async {
    try {
      await _repo.restoreToPending(id);
      final task = _repo.getAll().firstWhere((t) => t.id == id);
      final settings = _ref.read(settingsProvider);
      if (settings.notificationsEnabled && task.dueDate != null) {
        final notificationService = _ref.read(notificationServiceProvider);
        await notificationService.scheduleTaskNotification(task, settings.notificationMinutesBefore);

        if (settings.exactTimeNotificationsEnabled) {
          await notificationService.scheduleExactTimeNotification(task);
        }
      }

      await refresh();
      ErrorHandler.logSuccess('Task restored to pending: $id');
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'TasksNotifier.restoreTask');
      try {
        await refresh();
      } catch (refreshError) {
        ErrorHandler.handleError(refreshError, null, context: 'TasksNotifier.restoreTask.refresh');
      }
    }
  }

  /// Toggles checklist completion status for a subtask within a parent task.
  Future<void> toggleSubTask(String taskId, String subTaskId) async {
    try {
      final task = state.firstWhere((t) => t.id == taskId);
      final updatedSubtasks = task.subtasks.map((s) {
        if (s.id == subTaskId) {
          return s.copyWith(isDone: !s.isDone);
        }
        return s;
      }).toList();

      final updatedTask = task.copyWith(subtasks: updatedSubtasks);
      await update(updatedTask);
      ErrorHandler.logSuccess('SubTask $subTaskId toggled in task $taskId');
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'TasksNotifier.toggleSubTask');
    }
  }

  /// Appends a new checklist subtask to a parent task.
  Future<void> addSubTask(String taskId, String title) async {
    try {
      final trimmed = title.trim();
      if (trimmed.isEmpty) return;

      final task = state.firstWhere((t) => t.id == taskId);
      final newSubTask = SubTask(
        id: const Uuid().v4(),
        title: trimmed,
        isDone: false,
      );

      final updatedTask = task.copyWith(
        subtasks: [...task.subtasks, newSubTask],
      );
      await update(updatedTask);
      ErrorHandler.logSuccess('SubTask added to task $taskId: $trimmed');
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'TasksNotifier.addSubTask');
    }
  }

  /// Deletes a subtask item from a parent task.
  Future<void> deleteSubTask(String taskId, String subTaskId) async {
    try {
      final task = state.firstWhere((t) => t.id == taskId);
      final updatedSubtasks = task.subtasks.where((s) => s.id != subTaskId).toList();
      final updatedTask = task.copyWith(subtasks: updatedSubtasks);
      await update(updatedTask);
      ErrorHandler.logSuccess('SubTask $subTaskId deleted from task $taskId');
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'TasksNotifier.deleteSubTask');
    }
  }

  /// Reorders tasks via manual drag-and-drop gesture.
  ///
  /// Reassigns sortOrder sequentially to active pending tasks, updates UI optimistically,
  /// and persists changes to Hive.
  Future<void> reorderTasks(int oldIndex, int newIndex) async {
    try {
      final activePending = state
          .where((t) => !t.isDone && !t.isArchived)
          .toList()
        ..sort((a, b) {
          final orderCmp = a.sortOrder.compareTo(b.sortOrder);
          if (orderCmp != 0) return orderCmp;
          return a.id.compareTo(b.id);
        });

      if (oldIndex < 0 ||
          newIndex < 0 ||
          oldIndex >= activePending.length ||
          newIndex > activePending.length) {
        return;
      }

      final adjustedNewIndex = newIndex > oldIndex ? newIndex - 1 : newIndex;
      final reordered = List<Task>.from(activePending);
      final moved = reordered.removeAt(oldIndex);
      reordered.insert(adjustedNewIndex, moved);

      final updatedPending = <Task>[];
      for (int i = 0; i < reordered.length; i++) {
        updatedPending.add(reordered[i].copyWith(sortOrder: i));
      }

      final others = state.where((t) => t.isDone || t.isArchived).toList();
      state = [...updatedPending, ...others];

      for (final task in updatedPending) {
        await _repo.update(task);
      }

      ErrorHandler.logSuccess('Tasks reordered successfully');
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'TasksNotifier.reorderTasks');
      await refresh();
    }
  }

  /// Evaluates tasks matching composite [filter] criteria.
  List<Task> getFilteredTasks(TaskFilter filter) {
    List<Task> tasks = _repo.getAll();

    if (filter.status != null) {
      switch (filter.status!) {
        case TaskStatus.pending:
          tasks = tasks.where((task) => !task.isDone && !task.isArchived).toList();
          break;
        case TaskStatus.completed:
          tasks = tasks.where((task) => task.isDone).toList();
          break;
        case TaskStatus.archived:
          tasks = tasks.where((task) => task.isArchived).toList();
          break;
        case TaskStatus.all:
          break;
      }
    }

    if (filter.priorities.isNotEmpty) {
      tasks = tasks.where((task) => filter.priorities.contains(task.priority)).toList();
    }

    if (filter.categories.isNotEmpty) {
      tasks = tasks.where((task) => filter.categories.contains(task.safeCategory)).toList();
    }

    if (filter.dateFilters.isNotEmpty) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final weekStart = today.subtract(Duration(days: today.weekday - 1));
      final weekEnd = weekStart.add(const Duration(days: 6));

      tasks = tasks.where((task) {
        for (final dateFilter in filter.dateFilters) {
          switch (dateFilter) {
            case DateFilter.today:
              if (task.dueDate != null) {
                final taskDate = DateTime(task.dueDate!.year, task.dueDate!.month, task.dueDate!.day);
                if (taskDate.isAtSameMomentAs(today)) return true;
              }
              break;
            case DateFilter.thisWeek:
              if (task.dueDate != null) {
                final taskDate = DateTime(task.dueDate!.year, task.dueDate!.month, task.dueDate!.day);
                if (!taskDate.isBefore(weekStart) && !taskDate.isAfter(weekEnd)) return true;
              }
              break;
            case DateFilter.overdue:
              if (task.dueDate != null) {
                final taskDate = DateTime(task.dueDate!.year, task.dueDate!.month, task.dueDate!.day);
                if (taskDate.isBefore(today) && !task.isDone) return true;
              }
              break;
            case DateFilter.all:
              return true;
          }
        }
        return false;
      }).toList();
    }

    final hasTodayOrWeekFilter = filter.dateFilters.contains(DateFilter.today) ||
        filter.dateFilters.contains(DateFilter.thisWeek);

    if (filter.tags.isNotEmpty) {
      tasks = tasks.where((task) {
        return task.tags.any((tag) => filter.tags.contains(tag));
      }).toList();
    }

    tasks.sort((a, b) {
      if (hasTodayOrWeekFilter) {
        if (a.dueDate != null && b.dueDate != null) {
          final dateA = DateTime(a.dueDate!.year, a.dueDate!.month, a.dueDate!.day);
          final dateB = DateTime(b.dueDate!.year, b.dueDate!.month, b.dueDate!.day);
          final dateCmp = dateA.compareTo(dateB);
          if (dateCmp != 0) return dateCmp;

          if (a.hasTime && b.hasTime) {
            final timeCmp = a.dueDate!.compareTo(b.dueDate!);
            if (timeCmp != 0) return timeCmp;
          } else if (a.hasTime && !b.hasTime) {
            return -1;
          } else if (!a.hasTime && b.hasTime) {
            return 1;
          }
        }
      }

      final orderCmp = a.sortOrder.compareTo(b.sortOrder);
      if (orderCmp != 0) return orderCmp;
      return b.priority.compareTo(a.priority);
    });

    return tasks;
  }

  /// Cancels all active reminders and reschedules notifications for incomplete tasks with due dates.
  Future<void> rescheduleAllNotifications() async {
    final notificationService = _ref.read(notificationServiceProvider);
    final settings = _ref.read(settingsProvider);
    
    if (!settings.notificationsEnabled) {
      return;
    }
    
    try {
      await notificationService.cancelAllNotifications();
      
      final allTasks = _repo.getAll();
      final incompleteTasks = allTasks.where((task) => !task.isDone);
      
      for (final task in incompleteTasks) {
        if (task.dueDate != null) {
          await notificationService.scheduleTaskNotification(
            task,
            settings.notificationMinutesBefore,
          );
          
          if (settings.exactTimeNotificationsEnabled) {
            await notificationService.scheduleExactTimeNotification(task);
          }
        }
      }
      
      debugPrint('All notifications successfully rescheduled');
    } catch (e) {
      debugPrint('Error rescheduling notifications: $e');
    }
  }

  /// Increments pagination page index.
  Future<void> loadNextPage() async {
    final currentPage = _ref.read(currentPageProvider);
    final hasMore = _ref.read(hasMorePagesProvider);
    
    if (!hasMore) return;
    
    _ref.read(isLoadingProvider.notifier).state = true;
    await Future.delayed(const Duration(milliseconds: 300));
    _ref.read(currentPageProvider.notifier).state = currentPage + 1;
    _ref.read(isLoadingProvider.notifier).state = false;
  }

  /// Resets pagination back to the initial page.
  void resetPagination() {
    _ref.read(currentPageProvider.notifier).state = 1;
    _ref.read(isLoadingProvider.notifier).state = false;
  }
}

/// Master tasks StateNotifierProvider.
final tasksProvider = StateNotifierProvider<TasksNotifier, List<Task>>((ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return TasksNotifier(repo, ref);
});

/// Provider resolving active, non-archived pending tasks (!isDone && !isArchived).
///
/// Sorted primarily by sortOrder ascending (chronological oldest-first default).
/// Sub-sorted by scheduled time and priority, falling back to task ID for absolute UI stability.
final activePendingTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(tasksProvider);
  return tasks
      .where((t) => !t.isDone && !t.isArchived)
      .toList()
    ..sort((a, b) {
      final orderCmp = a.sortOrder.compareTo(b.sortOrder);
      if (orderCmp != 0) return orderCmp;

      if (a.dueDate != null && b.dueDate != null) {
        final sameDay = a.dueDate!.year == b.dueDate!.year &&
            a.dueDate!.month == b.dueDate!.month &&
            a.dueDate!.day == b.dueDate!.day;
        if (sameDay) {
          if (a.hasTime && b.hasTime) {
            final timeCmp = a.dueDate!.compareTo(b.dueDate!);
            if (timeCmp != 0) return timeCmp;
          } else if (a.hasTime && !b.hasTime) {
            return -1;
          } else if (!a.hasTime && b.hasTime) {
            return 1;
          }
        }
      }

      final priorityCmp = b.priority.compareTo(a.priority);
      if (priorityCmp != 0) return priorityCmp;

      return a.id.compareTo(b.id);
    });
});

/// Provider resolving archived tasks (completed or overdue past 30 days).
final archivedTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(tasksProvider);
  final archived = tasks.where((t) => t.isArchived).toList();
  archived.sort((a, b) {
    if (a.isDone && !b.isDone) return -1;
    if (!a.isDone && b.isDone) return 1;
    if (a.dueDate != null && b.dueDate != null) {
      return b.dueDate!.compareTo(a.dueDate!);
    }
    return 0;
  });
  return archived;
});

/// Provider storing the active task query filter criteria.
final taskFilterProvider = StateProvider<TaskFilter>((ref) {
  return const TaskFilter();
});

/// Provider resolving tasks matching the active filter, or falling back to activePendingTasksProvider.
final filteredTasksProvider = Provider<List<Task>>((ref) {
  final filter = ref.watch(taskFilterProvider);
  
  if (!filter.isActive) {
    return ref.watch(activePendingTasksProvider);
  }
  
  final tasksNotifier = ref.read(tasksProvider.notifier);
  return tasksNotifier.getFilteredTasks(filter);
});

/// Current page index for task list pagination.
final currentPageProvider = StateProvider<int>((ref) {
  return 1;
});

/// Items per page count for pagination (default: 20).
final itemsPerPageProvider = StateProvider<int>((ref) {
  return 20;
});

/// Provider delivering paginated slice of filtered tasks for high-performance rendering.
final paginatedTasksProvider = Provider<List<Task>>((ref) {
  final filteredTasks = ref.watch(filteredTasksProvider);
  final currentPage = ref.watch(currentPageProvider);
  final itemsPerPage = ref.watch(itemsPerPageProvider);
  
  final startIndex = (currentPage - 1) * itemsPerPage;
  final endIndex = (startIndex + itemsPerPage).clamp(0, filteredTasks.length);
  
  if (startIndex >= filteredTasks.length) {
    return [];
  }
  
  return filteredTasks.sublist(startIndex, endIndex);
});

/// Provider indicating whether additional pagination pages exist.
final hasMorePagesProvider = Provider<bool>((ref) {
  final filteredTasks = ref.watch(filteredTasksProvider);
  final currentPage = ref.watch(currentPageProvider);
  final itemsPerPage = ref.watch(itemsPerPageProvider);
  
  final totalItems = filteredTasks.length;
  final totalPages = (totalItems / itemsPerPage).ceil();
  
  return currentPage < totalPages;
});

/// Provider indicating active page loading state.
final isLoadingProvider = StateProvider<bool>((ref) {
  return false;
});

/// Aggregated numeric metrics and counts across task collections.
class TaskCounts {
  final int completed;
  final int pending;
  final int archived;
  final int archivedOlderThanMonth;
  final int activePending;
  final int today;
  final int todayTotal;
  final int todayCompleted;
  final int todayPending;
  final double todayProgress;
  final int todayProgressPercent;
  final int thisWeek;
  final int overdue;
  final int priorityHigh;
  final int priorityMedium;
  final int priorityLow;
  final Map<TaskCategory, int> categoryCounts;

  const TaskCounts({
    required this.completed,
    required this.pending,
    required this.archived,
    required this.archivedOlderThanMonth,
    required this.activePending,
    required this.today,
    required this.todayTotal,
    required this.todayCompleted,
    required this.todayPending,
    required this.todayProgress,
    required this.todayProgressPercent,
    required this.thisWeek,
    required this.overdue,
    required this.priorityHigh,
    required this.priorityMedium,
    required this.priorityLow,
    required this.categoryCounts,
  });
}

/// Memoized provider computing real-time task statistics.
final taskCountsProvider = Provider<TaskCounts>((ref) {
  final tasks = ref.watch(tasksProvider);
  
  int completed = 0;
  int pending = 0;
  int archived = 0;
  int archivedOlderThanMonth = 0;
  int activePending = 0;
  int today = 0;
  int todayTotal = 0;
  int todayCompleted = 0;
  int todayPending = 0;
  int thisWeek = 0;
  int overdue = 0;
  int priorityHigh = 0;
  int priorityMedium = 0;
  int priorityLow = 0;
  final categoryCounts = <TaskCategory, int>{};
  
  for (final c in TaskCategory.values) {
    categoryCounts[c] = 0;
  }
  
  final now = DateTime.now();
  final todayDate = DateTime(now.year, now.month, now.day);
  final weekStart = todayDate.subtract(Duration(days: todayDate.weekday - 1));
  final weekEnd = weekStart.add(const Duration(days: 6));
  
  for (final task in tasks) {
    if (task.isDone) {
      completed++;
      archived++;
    } else {
      if (task.isArchived) {
        archived++;
        archivedOlderThanMonth++;
      } else {
        pending++;
        activePending++;
      }
    }

    if (task.dueDate != null) {
      final taskDate = DateTime(task.dueDate!.year, task.dueDate!.month, task.dueDate!.day);
      if (taskDate.isAtSameMomentAs(todayDate)) {
        todayTotal++;
        if (task.isDone) {
          todayCompleted++;
        } else if (!task.isArchived) {
          todayPending++;
        }
      }
    }
    
    if (task.dueDate != null && !task.isArchived) {
      final taskDate = DateTime(task.dueDate!.year, task.dueDate!.month, task.dueDate!.day);
      if (taskDate.isAtSameMomentAs(todayDate)) {
        today++;
      }
      if (!taskDate.isBefore(weekStart) && !taskDate.isAfter(weekEnd)) {
        thisWeek++;
      }
      if (taskDate.isBefore(todayDate) && !task.isDone) {
        overdue++;
      }
    }
    
    switch (task.priority) {
      case 2:
        priorityHigh++;
        break;
      case 1:
        priorityMedium++;
        break;
      case 0:
      default:
        priorityLow++;
        break;
    }
    
    final cat = task.safeCategory;
    categoryCounts[cat] = (categoryCounts[cat] ?? 0) + 1;
  }

  final todayProgress = todayTotal > 0 ? todayCompleted / todayTotal : 0.0;
  final todayProgressPercent = (todayProgress * 100).round();
  
  return TaskCounts(
    completed: completed,
    pending: pending,
    archived: archived,
    archivedOlderThanMonth: archivedOlderThanMonth,
    activePending: activePending,
    today: today,
    todayTotal: todayTotal,
    todayCompleted: todayCompleted,
    todayPending: todayPending,
    todayProgress: todayProgress,
    todayProgressPercent: todayProgressPercent,
    thisWeek: thisWeek,
    overdue: overdue,
    priorityHigh: priorityHigh,
    priorityMedium: priorityMedium,
    priorityLow: priorityLow,
    categoryCounts: categoryCounts,
  );
});

/// Provider extracting all distinct sorted tag strings used across all tasks.
final allTagsProvider = Provider<List<String>>((ref) {
  final tasks = ref.watch(tasksProvider);
  final tagSet = <String>{};
  for (final task in tasks) {
    tagSet.addAll(task.tags);
  }
  final sorted = tagSet.toList()..sort();
  return sorted;
});
