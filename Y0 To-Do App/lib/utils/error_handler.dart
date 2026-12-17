// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

/// Centralized error handling and logging system.
/// 
/// Key features:
/// - Timestamped log events with categorized severities (Error, Warning, Info, Debug, Success).
/// - ANSI colored console output for improved debugging clarity.
/// - Uncaught Flutter and platform framework error interception.
/// - Full stack trace capture for critical failures.
class ErrorHandler {
  static bool _isInitialized = false;

  /// Initializes framework-level error handlers.
  /// 
  /// Should be called during early app startup in main().
  static void initialize() {
    if (_isInitialized) return;

    FlutterError.onError = (FlutterErrorDetails details) {
      logError(
        'Flutter Error: ${details.exception}',
        error: details.exception,
        stackTrace: details.stack,
      );
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      logError(
        'Platform Error: ${error.toString()}',
        error: error,
        stackTrace: stack,
      );
      return true;
    };

    _isInitialized = true;
    logInfo('ErrorHandler initialized successfully');
  }

  /// Processes and logs an unexpected [error] with optional [stackTrace] and contextual label.
  static void handleError(Object error, StackTrace? stackTrace, {String? context}) {
    final message = context != null ? '$context: $error' : error.toString();
    logError(message, error: error, stackTrace: stackTrace);
  }

  /// Logs an error-level event.
  static void logError(String message, {Object? error, StackTrace? stackTrace}) {
    _log('ERROR', message, '\x1B[31m', error: error, stackTrace: stackTrace);
  }

  /// Logs a warning-level event.
  static void logWarning(String message, {Object? error}) {
    _log('WARNING', message, '\x1B[33m', error: error);
  }

  /// Logs an informational event.
  static void logInfo(String message) {
    _log('INFO', message, '\x1B[36m');
  }

  /// Logs a debug-level event (debug build only).
  static void logDebug(String message) {
    if (kDebugMode) {
      _log('DEBUG', message, '\x1B[35m');
    }
  }

  /// Logs an operation success confirmation.
  static void logSuccess(String message) {
    _log('SUCCESS', message, '\x1B[32m');
  }

  /// Internal dispatch helper formatting log strings with timestamps and ANSI colors.
  static void _log(
    String level,
    String message,
    String color, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    final timestamp = DateTime.now().toIso8601String();
    final logMessage = '$color[$level] [$timestamp] $message\x1B[0m';

    developer.log(logMessage, name: 'Y0ToDo');

    if (error != null) {
      developer.log('Error details: $error', name: 'Y0ToDo');
    }

    if (stackTrace != null) {
      developer.log('Stack trace:\n$stackTrace', name: 'Y0ToDo');
    }
  }

  /// Indicates whether the error handler is initialized.
  static bool get isInitialized => _isInitialized;
}

/// Custom domain exception for repository data operation failures.
class TaskRepositoryException implements Exception {
  final String message;
  final Exception? cause;

  TaskRepositoryException(this.message, {this.cause});

  @override
  String toString() => 'TaskRepositoryException: $message${cause != null ? ' (Caused by: $cause)' : ''}';
}

/// Exception raised when a task cannot be located by ID.
class TaskNotFoundException implements Exception {
  final String taskId;
  
  TaskNotFoundException(this.taskId);

  @override
  String toString() => 'TaskNotFoundException: Task with ID "$taskId" not found';
}

/// Exception raised when a background or platform service fails initialization.
class ServiceInitializationException implements Exception {
  final String serviceName;
  final String reason;

  ServiceInitializationException(this.serviceName, this.reason);

  @override
  String toString() => 'ServiceInitializationException: Failed to initialize $serviceName - $reason';
}

/// Exception raised during network or remote synchronization failures.
class NetworkException implements Exception {
  final String message;
  final int? statusCode;

  NetworkException(this.message, {this.statusCode});

  @override
  String toString() => 'NetworkException: $message${statusCode != null ? ' (Status: $statusCode)' : ''}';
}

/// Exception raised when a mandatory permission is denied.
class PermissionException implements Exception {
  final String permission;
  final String message;

  PermissionException(this.permission, this.message);

  @override
  String toString() => 'PermissionException: $permission - $message';
}

/// Exception raised when local storage operations fail.
class StorageException implements Exception {
  final String message;
  final String operation;

  StorageException(this.operation, this.message);

  @override
  String toString() => 'StorageException: Failed to $operation - $message';
}

/// Convenient helper for structured operational logging.
class Logger {
  /// Logs an error occurring within a specific named operation.
  static void errorInOperation(String operation, Object error, {StackTrace? stackTrace}) {
    ErrorHandler.logError(
      'Error in $operation',
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Logs success for a specific named operation.
  static void operationSuccess(String operation, {String? details}) {
    final message = details != null ? '$operation completed successfully: $details' : '$operation completed successfully';
    ErrorHandler.logSuccess(message);
  }

  /// Logs failure for a specific named operation.
  static void operationFailed(String operation, String reason, {Object? error}) {
    ErrorHandler.logError(
      '$operation failed: $reason',
      error: error,
    );
  }

  /// Logs initiation of a specific named operation.
  static void operationStarted(String operation, {Map<String, dynamic>? parameters}) {
    final message = parameters != null 
        ? 'Started $operation with parameters: $parameters'
        : 'Started $operation';
    ErrorHandler.logInfo(message);
  }
}
