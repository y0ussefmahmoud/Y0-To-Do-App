// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:hive/hive.dart';
import '../models/task.dart';
import '../models/app_settings.dart';
import '../models/search_history.dart';
import '../utils/error_handler.dart';

/// Backup Service - Data Backup and Restore.
/// 
/// Handles exporting and importing application data
/// for backup and restore functionality.
/// 
/// Key Features:
/// - Export all Hive boxes to JSON format
/// - Import data from JSON backup files
/// - Share backup files via system share sheet
/// - Automatic data validation before restore
/// - Version compatibility checking
/// 
/// Example Usage:
/// ```dart
/// final backupService = BackupService();
/// await backupService.exportBackup();
/// await backupService.importBackup(jsonString);
/// ```
class BackupService {
  static final BackupService _instance = BackupService._internal();
  
  factory BackupService() => _instance;
  
  BackupService._internal();

  /// Exports all application data to a JSON formatted string.
  /// 
  /// Serializes tasks, user settings, and search history.
  /// Throws [BackupException] if the export fails.
  Future<String> exportBackup() async {
    try {
      final backupData = <String, dynamic>{
        'version': '1.0.16',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {
          'tasks': await _exportTasks(),
          'settings': await _exportSettings(),
          'searchHistory': await _exportSearchHistory(),
        },
      };

      final jsonString = jsonEncode(backupData);
      ErrorHandler.logInfo('Backup exported successfully');
      
      return jsonString;
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'Backup export');
      throw BackupException('Failed to export backup: $e');
    }
  }

  /// Exports backup to disk and invokes platform share sheet.
  /// 
  /// Throws [BackupException] if write or share fails.
  Future<void> exportAndShareBackup() async {
    try {
      final jsonString = await exportBackup();
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/y0_todo_backup_${DateTime.now().millisecondsSinceEpoch}.json');
      await file.writeAsString(jsonString);
      
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'Y0 To-Do App Backup',
        text: 'Backup created on ${DateTime.now().toString()}',
      );
      
      ErrorHandler.logInfo('Backup shared successfully');
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'Backup share');
      throw BackupException('Failed to share backup: $e');
    }
  }

  /// Imports data from a JSON backup string into local Hive storage.
  /// 
  /// Validates format structure and returns total item count restored.
  /// Throws [BackupException] upon invalid schema or parsing failure.
  Future<int> importBackup(String jsonString) async {
    try {
      final backupData = jsonDecode(jsonString) as Map<String, dynamic>;
      
      if (!_validateBackup(backupData)) {
        throw BackupException('Invalid backup format');
      }

      final data = backupData['data'] as Map<String, dynamic>;
      int importCount = 0;

      if (data.containsKey('tasks')) {
        await _importTasks(data['tasks'] as List);
        importCount += (data['tasks'] as List).length;
      }

      if (data.containsKey('settings')) {
        await _importSettings(data['settings'] as Map<String, dynamic>);
        importCount += 1;
      }

      if (data.containsKey('searchHistory')) {
        await _importSearchHistory(data['searchHistory'] as List);
        importCount += (data['searchHistory'] as List).length;
      }

      ErrorHandler.logInfo('Backup imported successfully: $importCount items');
      
      return importCount;
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace, context: 'Backup import');
      throw BackupException('Failed to import backup: $e');
    }
  }

  Future<List<Map<String, dynamic>>> _exportTasks() async {
    final tasksBox = await Hive.openBox<Task>('tasksBox');
    final tasks = tasksBox.values.toList();
    return tasks.map((task) => task.toJson()).toList();
  }

  Future<Map<String, dynamic>> _exportSettings() async {
    final settingsBox = await Hive.openBox<AppSettings>('settingsBox');
    final settings = settingsBox.isNotEmpty ? settingsBox.getAt(0) : null;
    return settings?.toMap() ?? {};
  }

  Future<List<Map<String, dynamic>>> _exportSearchHistory() async {
    final searchHistoryBox = await Hive.openBox<SearchHistory>('searchHistoryBox');
    final history = searchHistoryBox.values.toList();
    return history.map((item) => item.toJson()).toList();
  }

  Future<void> _importTasks(List<dynamic> tasksData) async {
    final tasksBox = await Hive.openBox<Task>('tasksBox');
    await tasksBox.clear();
    
    for (final taskData in tasksData) {
      final taskMap = taskData as Map<String, dynamic>;
      final task = Task.fromJson(taskMap);
      await tasksBox.put(task.id, task);
    }
  }

  Future<void> _importSettings(Map<String, dynamic> settingsData) async {
    final settingsBox = await Hive.openBox<AppSettings>('settingsBox');
    final settings = AppSettings.fromMap(settingsData);
    if (settingsBox.isEmpty) {
      await settingsBox.add(settings);
    } else {
      await settingsBox.putAt(0, settings);
    }
  }

  Future<void> _importSearchHistory(List<dynamic> historyData) async {
    final searchHistoryBox = await Hive.openBox<SearchHistory>('searchHistoryBox');
    await searchHistoryBox.clear();
    
    for (final itemData in historyData) {
      final itemMap = itemData as Map<String, dynamic>;
      final historyItem = SearchHistory.fromJson(itemMap);
      await searchHistoryBox.add(historyItem);
    }
  }

  bool _validateBackup(Map<String, dynamic> backupData) {
    if (!backupData.containsKey('version')) return false;
    if (!backupData.containsKey('data')) return false;
    if (!backupData.containsKey('timestamp')) return false;
    
    final data = backupData['data'] as Map<String, dynamic>;
    if (!data.containsKey('tasks')) return false;
    if (!data.containsKey('settings')) return false;
    
    return true;
  }

  /// Inspects backup metadata without performing data restoration.
  Map<String, dynamic> getBackupInfo(String jsonString) {
    try {
      final backupData = jsonDecode(jsonString) as Map<String, dynamic>;
      final data = backupData['data'] as Map<String, dynamic>;
      
      return {
        'version': backupData['version'],
        'timestamp': backupData['timestamp'],
        'tasksCount': (data['tasks'] as List).length,
        'hasSettings': data['settings'] != null,
        'searchHistoryCount': (data['searchHistory'] as List?)?.length ?? 0,
      };
    } catch (e) {
      throw BackupException('Failed to read backup info: $e');
    }
  }
}

/// Custom exception thrown during backup export or import operations.
class BackupException implements Exception {
  final String message;
  
  BackupException(this.message);
  
  @override
  String toString() => 'BackupException: $message';
}
