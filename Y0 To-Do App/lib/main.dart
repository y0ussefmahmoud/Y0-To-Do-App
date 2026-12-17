// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

// ignore_for_file: unused_local_variable, prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'l10n/app_localizations.dart';
import 'models/task.dart';
import 'models/task_category.dart';
import 'models/search_history.dart';
import 'models/app_settings.dart';
import 'models/sub_task.dart';
import 'models/recurrence_rule.dart';
import 'screens/home/home_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/add_edit_task_screen.dart';
import 'providers/settings_provider.dart';
import 'services/encryption_service.dart';
import 'services/notification_service.dart';
import 'services/app_shortcuts_service.dart';
import 'utils/error_handler.dart';
import 'widgets/error_boundary.dart';
import 'theme/y0_design_system.dart';

/// Global navigator key for top-level navigation throughout the application.
/// Used by MaterialApp, NotificationService, and quick action shortcuts.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

/// Application main entry point.
///
/// Orchestrates the initialization lifecycle:
/// 1. Initializes Flutter framework bindings and locale formatting.
/// 2. Configures centralized error handling.
/// 3. Initializes Hive local database storage engine.
/// 4. Registers all custom Hive TypeAdapters.
/// 5. Resolves AES-256 encryption cipher and opens encrypted boxes with safe fallback.
/// 6. Launches root application wrapped with ProviderScope and ErrorBoundary.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar');

  // Initialize centralized logging and error reporting
  ErrorHandler.initialize();
  ErrorHandler.logInfo('Starting Y0 To-Do App v1.0.16 initialization');

  try {
    // 1. Initialize Hive storage engine
    try {
      ErrorHandler.logInfo('Initializing Hive...');
      await Hive.initFlutter();
      ErrorHandler.logSuccess('Hive initialized');
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'Failed to initialize Hive');
      await Future.delayed(const Duration(milliseconds: 100));
      await Hive.initFlutter();
      ErrorHandler.logSuccess('Alternative Hive initialization successful');
    }
    
    // 2. Register Hive TypeAdapters
    try {
      ErrorHandler.logInfo('Checking TaskCategoryAdapter registration...');
      if (!Hive.isAdapterRegistered(2)) {
        Hive.registerAdapter(TaskCategoryAdapter());
        ErrorHandler.logInfo('TaskCategoryAdapter registered successfully.');
      }

      ErrorHandler.logInfo('Checking TaskAdapter registration...');
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(TaskAdapter());
        ErrorHandler.logInfo('TaskAdapter registered successfully.');
      }

      ErrorHandler.logInfo('Checking SearchHistoryAdapter registration...');
      if (!Hive.isAdapterRegistered(3)) {
        Hive.registerAdapter(SearchHistoryAdapter());
        ErrorHandler.logInfo('SearchHistoryAdapter registered successfully.');
      }

      ErrorHandler.logInfo('Checking AppSettingsAdapter registration...');
      if (!Hive.isAdapterRegistered(4)) {
        Hive.registerAdapter(AppSettingsAdapter());
        ErrorHandler.logInfo('AppSettingsAdapter registered successfully.');
      }

      ErrorHandler.logInfo('Checking RecurrenceRuleAdapter registration...');
      if (!Hive.isAdapterRegistered(5)) {
        Hive.registerAdapter(RecurrenceRuleAdapter());
        ErrorHandler.logInfo('RecurrenceRuleAdapter registered successfully.');
      }

      ErrorHandler.logInfo('Checking RecurrenceFrequencyAdapter registration...');
      if (!Hive.isAdapterRegistered(9)) {
        Hive.registerAdapter(RecurrenceFrequencyAdapter());
        ErrorHandler.logInfo('RecurrenceFrequencyAdapter registered successfully.');
      }

      ErrorHandler.logInfo('Checking SubTaskAdapter registration...');
      if (!Hive.isAdapterRegistered(6)) {
        Hive.registerAdapter(SubTaskAdapter());
        ErrorHandler.logInfo('SubTaskAdapter registered successfully.');
      }

      ErrorHandler.logSuccess('All Hive adapters processed.');
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'Failed to register Hive adapters');
      rethrow;
    }

    // 3. Retrieve AES-256 encryption cipher
    ErrorHandler.logInfo('Retrieving AES-256 cipher from EncryptionService...');
    final cipher = await EncryptionService.getCipher();
    ErrorHandler.logSuccess('AES-256 cipher ready');

    // 4. Open Hive boxes with encryption and safe migration fallback
    Box<Task>? tasksBox;
    Box<SearchHistory>? searchHistoryBox;
    Box<AppSettings>? settingsBox;
    
    // 4a. tasksBox
    try {
      ErrorHandler.logInfo('Opening tasksBox...');
      tasksBox = await _openBoxSafely<Task>('tasksBox', cipher);
      ErrorHandler.logSuccess('tasksBox opened successfully (${tasksBox.length} records)');
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'Failed to open tasksBox');
      rethrow;
    }

    // 4b. searchHistoryBox
    try {
      ErrorHandler.logInfo('Opening searchHistoryBox...');
      searchHistoryBox = await _openBoxSafely<SearchHistory>('searchHistoryBox', cipher);
      ErrorHandler.logSuccess('searchHistoryBox opened successfully');
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'Failed to open searchHistoryBox');
      // Continue without search history — non-critical
    }

    // 4c. settingsBox
    try {
      ErrorHandler.logInfo('Opening settingsBox...');
      settingsBox = await _openBoxSafely<AppSettings>('settingsBox', cipher);

      // Validate settings fields and apply defaults
      if (settingsBox.isNotEmpty) {
        try {
          final oldSettings = settingsBox.getAt(0);
          if (oldSettings != null) {
            final migrated = AppSettings.fromMap(oldSettings.toMap());
            await settingsBox.putAt(0, migrated);
            ErrorHandler.logSuccess('settingsBox validated and up to date');
          }
        } catch (settingsError) {
          ErrorHandler.logWarning('settingsBox read warning: $settingsError');
        }
      }
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'Failed to open settingsBox');
      rethrow;
    }

    // 5. Check pending notification payload navigation
    try {
      final notificationService = NotificationService();
      await notificationService.checkPendingNavigation();
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'Failed to check pending navigation');
    }

    ErrorHandler.logSuccess('App initialization completed successfully');

    runApp(ProviderScope(
      overrides: [
        settingsBoxProvider.overrideWithValue(
          Hive.box<AppSettings>('settingsBox'),
        ),
      ],
      child: AppInitializer(),
    ));
  } catch (e, stackTrace) {
    ErrorHandler.handleError(e, stackTrace, context: 'App initialization');
    
    runApp(
      MaterialApp(
        home: ErrorView(
          error: e,
          stackTrace: stackTrace,
          customMessage:
              'Failed to initialize application: ${e.toString()}. Please restart the application.',
        ),
      ),
    );
  }
}

/// Opens a Hive box safely with AES-256 encryption and non-destructive migration.
///
/// Execution order:
/// 1. Check if the box is already open in memory.
/// 2. Attempt opening the box using the AES-256 cipher.
/// 3. If encrypted open fails (legacy plain data), read records into an in-memory backup.
/// 4. Delete old disk files only after verifying in-memory copy, then write to encrypted box.
/// 5. If writing fails, restore safely into an unencrypted box to ensure zero data loss.
Future<Box<T>> _openBoxSafely<T>(
    String boxName, HiveAesCipher cipher) async {
  // Return early if the box is already open
  if (Hive.isBoxOpen(boxName)) {
    return Hive.box<T>(boxName);
  }

  // Attempt 1: Open existing encrypted box
  try {
    return await Hive.openBox<T>(boxName, encryptionCipher: cipher);
  } catch (encryptedError) {
    ErrorHandler.logWarning(
        '$boxName: Encrypted open failed ($encryptedError). Attempting unencrypted read/migration...');
  }

  // Close any dangling open instances
  try {
    if (Hive.isBoxOpen(boxName)) {
      await Hive.box(boxName).close();
    }
  } catch (_) {}

  // Attempt 2: Read unencrypted legacy records into memory
  Map<dynamic, dynamic>? inMemoryBackup;
  try {
    final legacyBox = await Hive.openBox<T>(boxName);
    inMemoryBackup = Map<dynamic, dynamic>.from(legacyBox.toMap());
    await legacyBox.close();
    ErrorHandler.logInfo(
        '$boxName: Successfully read ${inMemoryBackup.length} legacy records into memory.');
  } catch (legacyError) {
    ErrorHandler.logWarning(
        '$boxName: Unencrypted open also failed ($legacyError).');
  }

  // Attempt 3: Migrate in-memory records to new encrypted storage
  if (inMemoryBackup != null) {
    try {
      await Hive.deleteBoxFromDisk(boxName);
      final newEncryptedBox = await Hive.openBox<T>(
        boxName,
        encryptionCipher: cipher,
      );
      if (inMemoryBackup.isNotEmpty) {
        await newEncryptedBox.putAll(Map<dynamic, T>.from(inMemoryBackup));
        await newEncryptedBox.flush();
      }
      ErrorHandler.logSuccess(
          '$boxName: Successfully migrated ${inMemoryBackup.length} records to AES-256 encrypted storage.');
      return newEncryptedBox;
    } catch (migrationError) {
      ErrorHandler.logWarning(
          '$boxName: Encrypted write failed ($migrationError). Restoring unencrypted backup...');
      try {
        final fallbackBox = await Hive.openBox<T>(boxName);
        if (inMemoryBackup.isNotEmpty) {
          await fallbackBox.putAll(Map<dynamic, T>.from(inMemoryBackup));
          await fallbackBox.flush();
        }
        return fallbackBox;
      } catch (_) {}
    }
  }

  // Attempt 4: Fallback to plain box or retry encrypted
  try {
    return await Hive.openBox<T>(boxName);
  } catch (_) {
    return await Hive.openBox<T>(boxName, encryptionCipher: cipher);
  }
}

/// Root application widget.
///
/// Sets up:
/// - MaterialApp theme configuration (Light, Dark, System default).
/// - Dynamic localization delegates and supported locales.
/// - Named routes and navigation keys.
class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: 'Y0 To-Do',
      debugShowCheckedModeBanner: false,
      theme: Y0DesignSystem.lightTheme,
      darkTheme: Y0DesignSystem.darkTheme,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const HomeScreenNeoMorphic(),
      routes: {
        '/statistics': (context) => const StatisticsScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => const HomeScreenNeoMorphic(),
        );
      },
    );
  }
}

/// State initialization wrapper widget.
///
/// Ensures Riverpod providers, NotificationService, and AppShortcutsService
/// are fully bound to the widget tree before rendering the primary interface.
class AppInitializer extends ConsumerStatefulWidget {
  const AppInitializer({super.key});

  @override
  ConsumerState<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends ConsumerState<AppInitializer> {
  bool _notificationInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_notificationInitialized) {
      _initializeNotificationService();
    }
  }

  Future<void> _initializeNotificationService() async {
    try {
      final notificationService = NotificationService();
      notificationService.setNavigatorKey(appNavigatorKey);
      notificationService.setRef(ref);
      
      final notificationInitialized = await notificationService.initialize()
          .timeout(const Duration(seconds: 5), onTimeout: () {
            ErrorHandler.logWarning('Notification initialization timed out - continuing without notifications');
            return false;
          });
      
      if (notificationInitialized) {
        ErrorHandler.logSuccess('Notification service initialized successfully');
      } else {
        ErrorHandler.logWarning('Notification service failed to initialize - app will continue without notifications');
      }

      try {
        AppShortcutsService().initialize(handler: (shortcutType) {
          if (shortcutType == 'action_add_task') {
            appNavigatorKey.currentState?.push(
              MaterialPageRoute(builder: (_) => const AddEditTaskScreen()),
            );
          } else if (shortcutType == 'action_stats') {
            appNavigatorKey.currentState?.pushNamed('/statistics');
          } else if (shortcutType == 'action_voice') {
            // Return to a fresh home screen, then open the voice sheet.
            appNavigatorKey.currentState?.pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const HomeScreenNeoMorphic()),
              (route) => false,
            );
            AppShortcutsService().requestVoiceInput();
          }
        });
      } catch (shortcutError) {
        ErrorHandler.logWarning('AppShortcuts initialization warning: $shortcutError');
      }
      
      setState(() {
        _notificationInitialized = true;
      });
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'Notification service initialization in AppInitializer failed');
      setState(() {
        _notificationInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_notificationInitialized) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Initializing application...'),
              ],
            ),
          ),
        ),
      );
    }

    return const ErrorBoundary(
      child: MyApp(),
    );
  }
}
