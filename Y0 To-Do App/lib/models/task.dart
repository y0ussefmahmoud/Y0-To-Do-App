// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:hive/hive.dart';
import 'task_category.dart';
import 'recurrence_rule.dart';
import 'sub_task.dart';

part 'task.g.dart';

/// Sentinel class used to differentiate between an omitted argument and an explicit null in copyWith.
class _Unset {
  const _Unset();
}

const _unset = _Unset();

/// Core Task model entity.
///
/// Encapsulates all data and behaviors of an individual task item.
/// Stored locally in encrypted Hive box storage.
@HiveType(typeId: 1)
class Task {
  /// Unique identifier (UUID v4).
  @HiveField(0)
  final String id;

  /// Required task title description.
  @HiveField(1)
  String title;

  /// Optional extended notes or details.
  @HiveField(2)
  String? note;

  /// Optional scheduled due date and time.
  @HiveField(3)
  DateTime? dueDate;

  /// Task priority level (0: Low, 1: Medium, 2: High).
  @HiveField(4)
  int priority;

  /// Completion status flag (true if completed, false if pending).
  @HiveField(5)
  bool isDone;

  /// Associated task category.
  @HiveField(6)
  TaskCategory? category;

  /// Sequential sorting index for drag-and-drop manual ordering and chronological view.
  @HiveField(7)
  int sortOrder;

  /// Optional recurring schedule rule configuration.
  @HiveField(8)
  RecurrenceRule? recurrenceRule;

  /// Checklist of sub-tasks associated with this task.
  @HiveField(9)
  List<SubTask> subtasks;

  /// Custom tag strings for dynamic grouping and filtering.
  @HiveField(10)
  List<String> tags;

  /// Timestamp indicating when the task was marked as completed.
  @HiveField(13)
  DateTime? completedAt;

  Task({
    required this.id,
    required this.title,
    this.note,
    this.dueDate,
    this.priority = 0,
    this.isDone = false,
    this.category = TaskCategory.general,
    this.sortOrder = 0,
    this.recurrenceRule,
    this.subtasks = const [],
    this.tags = const [],
    this.completedAt,
  });

  /// Safe category accessor with fallback to default general category.
  TaskCategory get safeCategory => category ?? TaskCategory.general;

  /// Indicates whether this task has a recurrence rule attached.
  bool get isRecurring => recurrenceRule != null;

  /// Count of completed subtasks.
  int get completedSubtasksCount => subtasks.where((s) => s.isDone).length;

  /// Subtask completion progress ratio from 0.0 to 1.0.
  double get subtasksProgress =>
      subtasks.isEmpty ? 0.0 : completedSubtasksCount / subtasks.length;

  /// Indicates whether the due date has a specific time (hour or minute) set.
  bool get hasTime {
    if (dueDate == null) return false;
    return dueDate!.hour != 0 || dueDate!.minute != 0;
  }

  /// Indicates whether the task was explicitly marked as "not completed" (failed).
  ///
  /// Represented by a non-null [completedAt] timestamp while [isDone] remains
  /// false. This reuses the existing Hive field 13, so no schema change is
  /// required and legacy records remain fully compatible.
  bool get isFailed => !isDone && completedAt != null;

  /// Determines if the task meets archive criteria:
  /// 1. Task is completed (isDone == true).
  /// 2. Task was marked as not completed / failed (isFailed == true).
  /// 3. Or task is overdue by more than 30 days past its due date.
  bool get isArchived {
    if (isDone || isFailed) return true;
    if (dueDate != null) {
      return DateTime.now().difference(dueDate!).inDays > 30;
    }
    return false;
  }

  /// Creates a copy of this Task with optional updated fields.
  Task copyWith({
    String? id,
    String? title,
    Object? note = _unset,
    Object? dueDate = _unset,
    int? priority,
    bool? isDone,
    TaskCategory? category,
    int? sortOrder,
    Object? recurrenceRule = _unset,
    List<SubTask>? subtasks,
    List<String>? tags,
    Object? completedAt = _unset,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note is _Unset ? this.note : note as String?,
      dueDate: dueDate is _Unset ? this.dueDate : dueDate as DateTime?,
      priority: priority ?? this.priority,
      isDone: isDone ?? this.isDone,
      category: category ?? this.category,
      sortOrder: sortOrder ?? this.sortOrder,
      recurrenceRule: recurrenceRule is _Unset
          ? this.recurrenceRule
          : recurrenceRule as RecurrenceRule?,
      subtasks: subtasks ?? this.subtasks,
      tags: tags ?? this.tags,
      completedAt: completedAt is _Unset ? this.completedAt : completedAt as DateTime?,
    );
  }

  /// Serializes this Task into a JSON map for backups and exports.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'note': note,
      'dueDate': dueDate?.toIso8601String(),
      'priority': priority,
      'isDone': isDone,
      'category': category?.name,
      'sortOrder': sortOrder,
      'recurrenceRule': recurrenceRule?.toJson(),
      'subtasks': subtasks.map((s) => s.toJson()).toList(),
      'tags': tags,
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  /// Deserializes a Task from a JSON map during data restore.
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      note: json['note'] as String?,
      dueDate: json['dueDate'] != null 
          ? DateTime.parse(json['dueDate'] as String)
          : null,
      priority: json['priority'] as int? ?? 0,
      isDone: json['isDone'] as bool? ?? false,
      category: json['category'] != null
          ? TaskCategory.values.firstWhere(
              (e) => e.name == json['category'] as String,
              orElse: () => TaskCategory.general,
            )
          : TaskCategory.general,
      sortOrder: json['sortOrder'] as int? ?? 0,
      recurrenceRule: json['recurrenceRule'] != null
          ? RecurrenceRule.fromJson(json['recurrenceRule'] as Map<String, dynamic>)
          : null,
      subtasks: (json['subtasks'] as List<dynamic>?)
              ?.map((e) => SubTask.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }
}
