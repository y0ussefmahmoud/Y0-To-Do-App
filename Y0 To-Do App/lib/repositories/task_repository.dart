// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:hive/hive.dart';

import '../models/task.dart';
import '../utils/error_handler.dart';

/// Task Repository implementation.
///
/// Encapsulates local Hive database CRUD operations for Task entities,
/// adhering to the Repository pattern to decouple storage mechanics from UI.
class TaskRepository {
  /// Creates a TaskRepository instance backed by a Hive Box.
  TaskRepository(this._box);

  /// Underlying Hive Box storing Task records.
  final Box<Task> _box;

  /// Retrieves all tasks currently persisted in the box.
  ///
  /// Throws [StorageException] if reading fails.
  List<Task> getAll() {
    try {
      return _box.values.toList();
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'TaskRepository.getAll');
      throw StorageException('getAll', 'Failed to read tasks from storage: $e');
    }
  }

  /// Persists a new [task] into storage using task.id as key.
  ///
  /// Throws [TaskRepositoryException] if validation fails.
  /// Throws [StorageException] if database write fails.
  Future<void> add(Task task) async {
    try {
      if (task.id.isEmpty) {
        throw TaskRepositoryException('Task ID cannot be empty');
      }
      
      if (task.title.isEmpty) {
        throw TaskRepositoryException('Task title cannot be empty');
      }
      
      await _box.put(task.id, task);
      ErrorHandler.logSuccess('Task added to storage: ${task.title}');
    } catch (e, stackTrace) {
      if (e is TaskRepositoryException) {
        ErrorHandler.handleError(e, stackTrace, context: 'TaskRepository.add.validation');
        rethrow;
      }
      
      ErrorHandler.handleError(e, stackTrace, context: 'TaskRepository.add');
      throw StorageException('add', 'Failed to add task to storage: $e');
    }
  }

  /// Updates an existing [task] in storage matching task.id.
  ///
  /// Throws [TaskNotFoundException] if the task does not exist.
  /// Throws [StorageException] if write operation fails.
  Future<void> update(Task task) async {
    try {
      if (task.id.isEmpty) {
        throw TaskRepositoryException('Task ID cannot be empty');
      }
      
      if (task.title.isEmpty) {
        throw TaskRepositoryException('Task title cannot be empty');
      }
      
      final existingTask = _box.get(task.id);
      if (existingTask == null) {
        throw TaskNotFoundException(task.id);
      }
      
      await _box.put(task.id, task);
      ErrorHandler.logSuccess('Task updated in storage: ${task.title}');
    } catch (e, stackTrace) {
      if (e is TaskRepositoryException || e is TaskNotFoundException) {
        ErrorHandler.handleError(e, stackTrace, context: 'TaskRepository.update.validation');
        rethrow;
      }
      
      ErrorHandler.handleError(e, stackTrace, context: 'TaskRepository.update');
      throw StorageException('update', 'Failed to update task in storage: $e');
    }
  }

  /// Deletes a task from storage matching [id].
  ///
  /// Throws [TaskNotFoundException] if task does not exist.
  /// Throws [StorageException] if deletion fails.
  Future<void> delete(String id) async {
    try {
      if (id.isEmpty) {
        throw TaskRepositoryException('Task ID cannot be empty');
      }
      
      final existingTask = _box.get(id);
      if (existingTask == null) {
        throw TaskNotFoundException(id);
      }
      
      await _box.delete(id);
      ErrorHandler.logSuccess('Task deleted from storage: $id');
    } catch (e, stackTrace) {
      if (e is TaskRepositoryException || e is TaskNotFoundException) {
        ErrorHandler.handleError(e, stackTrace, context: 'TaskRepository.delete.validation');
        rethrow;
      }
      
      ErrorHandler.handleError(e, stackTrace, context: 'TaskRepository.delete');
      throw StorageException('delete', 'Failed to delete task from storage: $e');
    }
  }

  /// Toggles the completion status (isDone) for a task matching [id].
  ///
  /// Sets completedAt timestamp when marked done, or clears it when undone.
  Future<void> toggleDone(String id) async {
    try {
      if (id.isEmpty) {
        throw TaskRepositoryException('Task ID cannot be empty');
      }
      
      final task = _box.get(id);
      if (task == null) {
        throw TaskNotFoundException(id);
      }
      
      final newIsDone = !task.isDone;
      await _box.put(
        id,
        task.copyWith(
          isDone: newIsDone,
          completedAt: newIsDone ? DateTime.now() : null,
        ),
      );
      ErrorHandler.logSuccess('Task status toggled in storage: $id');
    } catch (e, stackTrace) {
      if (e is TaskRepositoryException || e is TaskNotFoundException) {
        ErrorHandler.handleError(e, stackTrace, context: 'TaskRepository.toggleDone.validation');
        rethrow;
      }
      
      ErrorHandler.handleError(e, stackTrace, context: 'TaskRepository.toggleDone');
      throw StorageException('toggleDone', 'Failed to toggle task status in storage: $e');
    }
  }

  /// Marks a task as not completed / failed.
  ///
  /// Persists the failure timestamp in the existing [Task.completedAt] field
  /// (Hive field 13) while keeping [Task.isDone] false, so no schema change
  /// is required. The task becomes [Task.isFailed] and [Task.isArchived].
  ///
  /// Throws [TaskRepositoryException] if validation fails.
  /// Throws [TaskNotFoundException] if the task does not exist.
  /// Throws [StorageException] if database write fails.
  Future<void> markAsFailed(String id) async {
    try {
      if (id.isEmpty) {
        throw TaskRepositoryException('Task ID cannot be empty');
      }

      final task = _box.get(id);
      if (task == null) {
        throw TaskNotFoundException(id);
      }

      await _box.put(
        id,
        task.copyWith(
          isDone: false,
          completedAt: DateTime.now(),
        ),
      );
      ErrorHandler.logSuccess('Task marked as not completed in storage: $id');
    } catch (e, stackTrace) {
      if (e is TaskRepositoryException || e is TaskNotFoundException) {
        ErrorHandler.handleError(e, stackTrace, context: 'TaskRepository.markAsFailed.validation');
        rethrow;
      }

      ErrorHandler.handleError(e, stackTrace, context: 'TaskRepository.markAsFailed');
      throw StorageException('markAsFailed', 'Failed to mark task as not completed in storage: $e');
    }
  }

  /// Restores a failed task back to the active pending state.
  ///
  /// Clears [Task.isDone] and [Task.completedAt] so the task is no longer
  /// failed or archived. No Hive schema change is involved.
  ///
  /// Throws [TaskRepositoryException] if validation fails.
  /// Throws [TaskNotFoundException] if the task does not exist.
  /// Throws [StorageException] if database write fails.
  Future<void> restoreToPending(String id) async {
    try {
      if (id.isEmpty) {
        throw TaskRepositoryException('Task ID cannot be empty');
      }

      final task = _box.get(id);
      if (task == null) {
        throw TaskNotFoundException(id);
      }

      await _box.put(
        id,
        task.copyWith(
          isDone: false,
          completedAt: null,
        ),
      );
      ErrorHandler.logSuccess('Task restored to pending in storage: $id');
    } catch (e, stackTrace) {
      if (e is TaskRepositoryException || e is TaskNotFoundException) {
        ErrorHandler.handleError(e, stackTrace, context: 'TaskRepository.restoreToPending.validation');
        rethrow;
      }

      ErrorHandler.handleError(e, stackTrace, context: 'TaskRepository.restoreToPending');
      throw StorageException('restoreToPending', 'Failed to restore task to pending in storage: $e');
    }
  }
}
