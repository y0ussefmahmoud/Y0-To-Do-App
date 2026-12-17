// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:hive_test/hive_test.dart';
import 'package:y0_todo_app/models/task.dart';
import 'package:y0_todo_app/models/task_category.dart';
import 'package:y0_todo_app/models/recurrence_rule.dart';
import 'package:y0_todo_app/models/sub_task.dart';
import 'package:y0_todo_app/repositories/task_repository.dart';
import 'package:y0_todo_app/utils/error_handler.dart';
import 'package:y0_todo_app/services/notification_handler.dart';
import 'package:y0_todo_app/services/notification_scheduler.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

void main() {
  group('Task failed (not completed) state', () {
    test('isFailed is true only when not done and completedAt is set', () {
      final pending = Task(id: '1', title: 'Pending');
      expect(pending.isFailed, isFalse);
      expect(pending.isArchived, isFalse);

      final failed = Task(
        id: '2',
        title: 'Failed',
        isDone: false,
        completedAt: DateTime(2026, 12, 17),
      );
      expect(failed.isFailed, isTrue);
      expect(failed.isArchived, isTrue);

      final done = Task(
        id: '3',
        title: 'Done',
        isDone: true,
        completedAt: DateTime(2026, 12, 17),
      );
      expect(done.isFailed, isFalse);
      expect(done.isArchived, isTrue);
    });

    test('failed state survives JSON round-trip for backups', () {
      final failed = Task(
        id: '4',
        title: 'Failed JSON',
        isDone: false,
        completedAt: DateTime(2026, 12, 17, 10, 30),
      );

      final restored = Task.fromJson(failed.toJson());
      expect(restored.isDone, isFalse);
      expect(restored.completedAt, isNotNull);
      expect(restored.isFailed, isTrue);
      expect(restored.isArchived, isTrue);
    });
  });

  group('TaskRepository markAsFailed / restoreToPending', () {
    late Box<Task> box;
    late TaskRepository repository;

    setUp(() async {
      await setUpTestHive();
      if (!Hive.isAdapterRegistered(2)) {
        Hive.registerAdapter(TaskCategoryAdapter());
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(TaskAdapter());
      }
      if (!Hive.isAdapterRegistered(5)) {
        Hive.registerAdapter(RecurrenceRuleAdapter());
      }
      if (!Hive.isAdapterRegistered(6)) {
        Hive.registerAdapter(SubTaskAdapter());
      }
      if (!Hive.isAdapterRegistered(9)) {
        Hive.registerAdapter(RecurrenceFrequencyAdapter());
      }
      box = await Hive.openBox<Task>('tasksBoxTest');
      repository = TaskRepository(box);
    });

    tearDown(() async {
      await tearDownTestHive();
    });

    test('markAsFailed stores failure timestamp without changing Hive schema', () async {
      await repository.add(Task(id: 'f1', title: 'Will fail'));

      await repository.markAsFailed('f1');

      final task = repository.getAll().first;
      expect(task.isDone, isFalse);
      expect(task.completedAt, isNotNull);
      expect(task.isFailed, isTrue);
      expect(task.isArchived, isTrue);
    });

    test('restoreToPending clears failure state back to active pending', () async {
      await repository.add(Task(id: 'f2', title: 'Restore me'));
      await repository.markAsFailed('f2');

      await repository.restoreToPending('f2');

      final task = repository.getAll().first;
      expect(task.isDone, isFalse);
      expect(task.completedAt, isNull);
      expect(task.isFailed, isFalse);
      expect(task.isArchived, isFalse);
    });

    test('completing a failed task clears the failed state', () async {
      await repository.add(Task(id: 'f3', title: 'Fail then complete'));
      await repository.markAsFailed('f3');

      await repository.toggleDone('f3');

      final task = repository.getAll().first;
      expect(task.isDone, isTrue);
      expect(task.isFailed, isFalse);
    });

    test('markAsFailed throws when task not found', () async {
      expect(() => repository.markAsFailed('missing'),
          throwsA(isA<TaskNotFoundException>()));
    });
  });

  group('NotificationScheduler identifiers', () {
    test('allNotificationIds covers every scheduled and snoozed variant', () {
      const taskId = 'task-abc';
      final ids = NotificationScheduler.allNotificationIds(taskId);

      expect(ids, hasLength(4));
      expect(ids.toSet(), hasLength(4));
      expect(ids, contains(NotificationScheduler.reminderNotificationId(taskId)));
      expect(ids, contains(NotificationScheduler.exactNotificationId(taskId)));
      expect(ids, contains(NotificationScheduler.snoozeNotificationId(taskId)));
      expect(ids,
          contains(NotificationScheduler.snoozeTomorrowNotificationId(taskId)));
    });
  });

  group('NotificationHandler action dispatch', () {
    late Box<Task> box;

    setUp(() async {
      NotificationHandler.ref = null;
      await setUpTestHive();
      if (!Hive.isAdapterRegistered(2)) {
        Hive.registerAdapter(TaskCategoryAdapter());
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(TaskAdapter());
      }
      if (!Hive.isAdapterRegistered(5)) {
        Hive.registerAdapter(RecurrenceRuleAdapter());
      }
      if (!Hive.isAdapterRegistered(6)) {
        Hive.registerAdapter(SubTaskAdapter());
      }
      if (!Hive.isAdapterRegistered(9)) {
        Hive.registerAdapter(RecurrenceFrequencyAdapter());
      }
      box = await Hive.openBox<Task>('tasksBox');
      await box.put('n1', Task(id: 'n1', title: 'Notify task'));
    });

    tearDown(() async {
      await tearDownTestHive();
    });

    test('complete action marks task done with completedAt timestamp', () async {
      final handler = NotificationHandler();

      await handler.handleNotificationTap(const NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotificationAction,
        actionId: NotificationActionIds.complete,
        payload: 'n1',
      ));

      final task = box.get('n1');
      expect(task, isNotNull);
      expect(task!.isDone, isTrue);
      expect(task.completedAt, isNotNull);
    });

    test('complete action on missing task does not throw', () async {
      final handler = NotificationHandler();

      await handler.handleNotificationTap(const NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotificationAction,
        actionId: NotificationActionIds.complete,
        payload: 'does-not-exist',
      ));
    });

    test('snooze action resolves the task without throwing', () async {
      final handler = NotificationHandler();

      await handler.handleNotificationTap(const NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotificationAction,
        actionId: NotificationActionIds.snooze,
        payload: 'n1',
      ));

      // Task must remain pending; snoving only reschedules the reminder.
      expect(box.get('n1')!.isDone, isFalse);
    });

    test('snooze tomorrow action resolves the task without throwing', () async {
      final handler = NotificationHandler();

      await handler.handleNotificationTap(const NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotificationAction,
        actionId: NotificationActionIds.snoozeTomorrow,
        payload: 'n1',
      ));

      expect(box.get('n1')!.isDone, isFalse);
    });
  });
}
