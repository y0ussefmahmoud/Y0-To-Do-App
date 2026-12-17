// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'task_category.dart';

/// Task lifecycle status filtering options.
enum TaskStatus {
  all,
  pending,
  completed,
  archived,
}

/// Date range filtering options.
enum DateFilter {
  all,
  today,
  thisWeek,
  overdue,
}

/// Extension providing display names for [TaskStatus].
extension TaskStatusExtension on TaskStatus {
  String get displayName {
    switch (this) {
      case TaskStatus.all:
        return 'All';
      case TaskStatus.pending:
        return 'Pending';
      case TaskStatus.completed:
        return 'Completed';
      case TaskStatus.archived:
        return 'Archive';
    }
  }
}

/// Extension providing display names for [DateFilter].
extension DateFilterExtension on DateFilter {
  String get displayName {
    switch (this) {
      case DateFilter.all:
        return 'All';
      case DateFilter.today:
        return 'Today';
      case DateFilter.thisWeek:
        return 'This Week';
      case DateFilter.overdue:
        return 'Overdue';
    }
  }
}

/// Composite filter model supporting multi-criteria task queries.
///
/// Rules:
/// - [status]: Mutually exclusive single selection (pending or completed).
/// - [priorities]: Multi-select set with OR logic.
/// - [categories]: Multi-select set with OR logic.
/// - [dateFilters]: Multi-select set with OR logic.
/// - [tags]: Multi-select set with OR logic.
class TaskFilter {
  final TaskStatus? status;
  final Set<int> priorities;
  final Set<TaskCategory> categories;
  final Set<DateFilter> dateFilters;
  final Set<String> tags;

  const TaskFilter({
    this.status,
    this.priorities = const {},
    this.categories = const {},
    this.dateFilters = const {},
    this.tags = const {},
  });

  /// Toggles a priority filter inclusion.
  TaskFilter togglePriority(int priority) {
    final newPriorities = Set<int>.from(priorities);
    if (newPriorities.contains(priority)) {
      newPriorities.remove(priority);
    } else {
      newPriorities.add(priority);
    }
    return copyWith(priorities: newPriorities);
  }

  /// Toggles a category filter inclusion.
  TaskFilter toggleCategory(TaskCategory category) {
    final newCategories = Set<TaskCategory>.from(categories);
    if (newCategories.contains(category)) {
      newCategories.remove(category);
    } else {
      newCategories.add(category);
    }
    return copyWith(categories: newCategories);
  }

  /// Toggles a date range filter inclusion.
  TaskFilter toggleDateFilter(DateFilter dateFilter) {
    final newDateFilters = Set<DateFilter>.from(dateFilters);
    if (newDateFilters.contains(dateFilter)) {
      newDateFilters.remove(dateFilter);
    } else {
      newDateFilters.add(dateFilter);
    }
    return copyWith(dateFilters: newDateFilters);
  }

  /// Toggles a tag string filter inclusion.
  TaskFilter toggleTag(String tag) {
    final newTags = Set<String>.from(tags);
    if (newTags.contains(tag)) {
      newTags.remove(tag);
    } else {
      newTags.add(tag);
    }
    return copyWith(tags: newTags);
  }

  /// Toggles task status (clicking an active status clears it).
  TaskFilter toggleStatus(TaskStatus newStatus) {
    if (status == newStatus) {
      return copyWith(clearStatus: true);
    }
    return copyWith(status: newStatus);
  }

  /// Creates a copy of this TaskFilter with optional updated criteria.
  TaskFilter copyWith({
    TaskStatus? status,
    Set<int>? priorities,
    Set<TaskCategory>? categories,
    Set<DateFilter>? dateFilters,
    Set<String>? tags,
    bool clearStatus = false,
  }) {
    return TaskFilter(
      status: clearStatus ? null : (status ?? this.status),
      priorities: priorities ?? this.priorities,
      categories: categories ?? this.categories,
      dateFilters: dateFilters ?? this.dateFilters,
      tags: tags ?? this.tags,
    );
  }

  /// Indicates whether any filter criteria are currently applied.
  bool get isActive {
    return status != null ||
        priorities.isNotEmpty ||
        categories.isNotEmpty ||
        dateFilters.isNotEmpty ||
        tags.isNotEmpty;
  }

  /// Total count of active filter predicates.
  int get activeFiltersCount {
    int count = 0;
    if (status != null) count++;
    count += priorities.length;
    count += categories.length;
    count += dateFilters.length;
    count += tags.length;
    return count;
  }

  /// Resets all filter criteria to empty default.
  TaskFilter reset() => const TaskFilter();

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TaskFilter) return false;
    if (other.status != status) return false;
    if (other.priorities.length != priorities.length) return false;
    if (other.categories.length != categories.length) return false;
    if (other.dateFilters.length != dateFilters.length) return false;
    if (other.tags.length != tags.length) return false;
    return other.priorities.containsAll(priorities) &&
        other.categories.containsAll(categories) &&
        other.dateFilters.containsAll(dateFilters) &&
        other.tags.containsAll(tags);
  }

  @override
  int get hashCode {
    return Object.hash(
      status,
      Object.hashAllUnordered(priorities),
      Object.hashAllUnordered(categories),
      Object.hashAllUnordered(dateFilters),
      Object.hashAllUnordered(tags),
    );
  }
}
