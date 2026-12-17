// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../l10n/l10n_extension.dart';
import '../../../theme/y0_design_system.dart';
import '../../../widgets/neo_morphic_card.dart';
import '../../../models/task.dart';
import '../../../providers/task_provider.dart';
import '../../../services/task_service.dart';
import '../../add_edit_task_screen.dart';

/// Interactive task list item card widget.
/// 
/// Renders:
/// - Priority-tinted completion checkbox.
/// - Task title with strike-through styling on completion.
/// - Contextual badges (exact time, recurrence, subtask progress ratio, tags).
/// - Linear progress indicator for completed subtasks.
/// - Inline actions (edit, delete) and priority status dot.
class TaskCardWidget extends ConsumerWidget {
  final String taskId;

  const TaskCardWidget({
    super.key,
    required this.taskId,
  });

  Color _getPriorityColor(int priority) {
    switch (priority) {
      case 2:
        return Y0DesignSystem.priorityHigh;
      case 1:
        return Y0DesignSystem.priorityMedium;
      case 0:
      default:
        return Y0DesignSystem.priorityLow;
    }
  }

  String _getPriorityText(BuildContext context, int priority) {
    switch (priority) {
      case 2:
        return context.l10n.priorityHigh;
      case 1:
        return context.l10n.priorityMedium;
      case 0:
      default:
        return context.l10n.priorityLow;
    }
  }

  void _toggleTaskCompletion(BuildContext context, WidgetRef ref, Task task) {
    final taskService = TaskService(ref);
    taskService.toggleTaskCompletion(task.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(!task.isDone ? context.l10n.taskDoneSnackBar : context.l10n.taskUndoneSnackBar),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _editTask(BuildContext context, WidgetRef ref, Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditTaskScreen(task: task),
      ),
    ).then((result) {
      if (result != null && result is Task) {
        final taskService = TaskService(ref);
        taskService.updateTask(result);
      }
    });
  }

  void _markNotCompleted(BuildContext context, WidgetRef ref, Task task) {
    final taskService = TaskService(ref);
    taskService.markTaskNotCompleted(task.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.taskNotCompletedSnackBar),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _restoreTask(BuildContext context, WidgetRef ref, Task task) {
    final taskService = TaskService(ref);
    taskService.restoreTask(task.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.taskRestoredSnackBar),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _deleteTask(BuildContext context, WidgetRef ref, Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.taskDeleteConfirmTitle),
        content: Text(context.l10n.taskDeleteConfirmMessage(task.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final taskService = TaskService(ref);
              await taskService.deleteTask(task.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.l10n.taskDeletedSnackBar)),
                );
              }
            },
            child: Text(context.l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final task = ref.watch(tasksProvider.select((list) {
      for (final t in list) {
        if (t.id == taskId) return t;
      }
      return null;
    }));

    if (task == null) {
      return const SizedBox.shrink();
    }

    return NeoMorphicCard(
      padding: const EdgeInsets.symmetric(
        horizontal: Y0DesignSystem.spacing3,
        vertical: Y0DesignSystem.spacing2,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 5,
            child: Row(
              children: [
                // Circular completion checkbox
                GestureDetector(
                  onTap: () => _toggleTaskCompletion(context, ref, task),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _getPriorityColor(task.priority),
                        width: 2,
                      ),
                    ),
                    child: task.isDone
                        ? Icon(
                            Icons.check,
                            color: _getPriorityColor(task.priority),
                            size: 16,
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: Y0DesignSystem.spacing2),
                // Title, badges, and progress bar
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration: (task.isDone || task.isFailed) ? TextDecoration.lineThrough : null,
                          color: (task.isDone || task.isFailed)
                              ? context.colorScheme.onSurface.withValues(alpha: 0.45)
                              : context.colorScheme.onSurface,
                        ),
                      ),
                      // Badges: failed status, recurring, subtasks, exact time, tags
                      if (task.isFailed || task.isRecurring || task.subtasks.isNotEmpty || task.hasTime || task.tags.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (task.isFailed)
                              _BadgeChip(
                                label: context.l10n.notCompleted,
                                icon: Icons.cancel_outlined,
                                color: Colors.red.shade400,
                              ),
                            if (task.hasTime)
                              _BadgeChip(
                                label: DateFormat.jm(Localizations.localeOf(context).languageCode).format(task.dueDate!),
                                icon: Icons.access_time_filled_rounded,
                                color: Colors.blue.shade600,
                              ),
                            if (task.isRecurring)
                              _BadgeChip(
                                label: context.l10n.recurringBadge,
                                icon: Icons.repeat_rounded,
                                color: Colors.purple.shade400,
                              ),
                            if (task.subtasks.isNotEmpty)
                              _BadgeChip(
                                label: context.l10n.subtasksProgress(
                                    task.completedSubtasksCount,
                                    task.subtasks.length),
                                icon: Icons.checklist_rounded,
                                color: task.subtasksProgress == 1.0
                                    ? Colors.green.shade600
                                    : context.colorScheme.primary,
                              ),
                            ...task.tags.map((tag) => _BadgeChip(
                                  label: '#$tag',
                                  icon: Icons.tag,
                                  color: Colors.teal.shade600,
                                )),
                          ],
                        ),
                      ],
                      // Subtasks progress bar
                      if (task.subtasks.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: task.subtasksProgress,
                            minHeight: 3,
                            backgroundColor: Colors.grey.withValues(alpha: 0.2),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              task.subtasksProgress == 1.0
                                  ? Colors.green
                                  : context.colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Priority dot and task action buttons
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Tooltip(
                message: _getPriorityText(context, task.priority),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _getPriorityColor(task.priority),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.edit, size: 16),
                      onPressed: () => _editTask(context, ref, task),
                      color: context.colorScheme.primary,
                    ),
                  ),
                  if (task.isFailed)
                    SizedBox(
                      width: 32,
                      height: 32,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.undo, size: 16),
                        tooltip: context.l10n.restoreTaskTooltip,
                        onPressed: () => _restoreTask(context, ref, task),
                        color: Colors.orange.shade700,
                      ),
                    )
                  else if (!task.isDone)
                    SizedBox(
                      width: 32,
                      height: 32,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.cancel_outlined, size: 16),
                        tooltip: context.l10n.markNotCompletedTooltip,
                        onPressed: () => _markNotCompleted(context, ref, task),
                        color: context.colorScheme.error.withValues(alpha: 0.7),
                      ),
                    ),
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.delete_outline, size: 16),
                      onPressed: () => _deleteTask(context, ref, task),
                      color: context.colorScheme.error,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Compact pill chip showing task metadata (subtasks, tags, schedule).
class _BadgeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _BadgeChip({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
