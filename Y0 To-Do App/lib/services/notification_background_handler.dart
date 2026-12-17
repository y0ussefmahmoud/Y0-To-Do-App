// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest.dart' as tz_data;

import '../models/task.dart';
import '../models/task_category.dart';
import '../models/recurrence_rule.dart';
import '../models/sub_task.dart';
import '../utils/error_handler.dart';
import 'encryption_service.dart';
import 'notification_scheduler.dart';

/// Name of the encrypted Hive box that stores tasks.
const String kTasksBoxName = 'tasksBox';

/// Registers every Hive adapter required to deserialize a [Task].
///
/// Safe to call multiple times; already-registered adapters are skipped.
void registerTaskHiveAdapters() {
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(TaskAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(TaskCategoryAdapter());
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
}

/// Opens the tasks box, preferring the AES-256 encrypted open and falling
/// back to a plain open for legacy unencrypted data.
///
/// Returns `null` when the box cannot be opened in the current isolate.
Future<Box<Task>?> openTasksBox() async {
  try {
    // Required when invoked from the background notification isolate where
    // Hive has not been initialized yet. Harmless when already initialized.
    try {
      await Hive.initFlutter();
    } catch (_) {}

    if (Hive.isBoxOpen(kTasksBoxName)) {
      return Hive.box<Task>(kTasksBoxName);
    }

    HiveAesCipher? cipher;
    try {
      cipher = await EncryptionService.getCipher();
    } catch (e) {
      ErrorHandler.logWarning('openTasksBox: cipher unavailable ($e), trying plain open');
    }

    if (cipher != null) {
      try {
        return await Hive.openBox<Task>(kTasksBoxName, encryptionCipher: cipher);
      } catch (e) {
        ErrorHandler.logWarning('openTasksBox: encrypted open failed ($e), trying plain open');
      }
    }

    return await Hive.openBox<Task>(kTasksBoxName);
  } catch (e) {
    ErrorHandler.handleError(e, null, context: 'openTasksBox');
    return null;
  }
}

/// Background isolate entrypoint for notification action buttons.
///
/// Invoked by flutter_local_notifications when the app is terminated or in the
/// background and the user taps Complete, Snooze (15m), or Tomorrow Morning.
/// Executes storage changes directly against Hive because Riverpod providers
/// are unavailable in this isolate. Must be a top-level function annotated
/// with `@pragma('vm:entry-point')`.
@pragma('vm:entry-point')
Future<void> notificationBackgroundHandler(NotificationResponse response) async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    tz_data.initializeTimeZones();

    registerTaskHiveAdapters();
    final box = await openTasksBox();
    if (box == null) {
      ErrorHandler.logWarning('Background notification handler: tasks box unavailable');
      return;
    }

    final plugin = FlutterLocalNotificationsPlugin();
    try {
      await plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
    } catch (_) {
      // Initialization is best-effort; scheduling calls still work on Android.
    }
    final scheduler = NotificationScheduler(plugin)..initialize();

    final taskId = response.payload;
    if (taskId == null || taskId.isEmpty) return;

    final task = box.get(taskId);

    switch (response.actionId) {
      case NotificationActionIds.complete:
        if (task != null && !task.isDone) {
          await box.put(
            taskId,
            task.copyWith(isDone: true, completedAt: DateTime.now()),
          );
          ErrorHandler.logSuccess('Background: task completed: $taskId');
        }
        await scheduler.cancelTaskNotification(taskId);
        break;
      case NotificationActionIds.snooze:
        if (task != null) {
          await scheduler.snoozeNotification(task, const Duration(minutes: 15));
        }
        break;
      case NotificationActionIds.snoozeTomorrow:
        if (task != null) {
          await scheduler.snoozeTomorrowNotification(task);
        }
        break;
      default:
        // Body taps cannot navigate from a background isolate; the main
        // isolate handles navigation when the app is running.
        break;
    }
  } catch (e) {
    ErrorHandler.handleError(e, null, context: 'notificationBackgroundHandler');
  }
}
