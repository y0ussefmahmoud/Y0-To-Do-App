// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../utils/error_handler.dart';

/// Error boundary widget capturing unhandled rendering and child exceptions.
/// 
/// Intercepts component errors and renders a fallback UI rather than
/// crashing the entire application tree.
class ErrorBoundary extends StatefulWidget {
  /// Protected child widget.
  final Widget child;
  
  /// Custom fallback view builder callback.
  final Widget Function(Object error, StackTrace? stackTrace)? errorBuilder;
  
  /// Notification callback executed on error.
  final void Function(Object error, StackTrace? stackTrace)? onError;

  const ErrorBoundary({
    super.key,
    required this.child,
    this.errorBuilder,
    this.onError,
  });

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  Object? _error;
  StackTrace? _stackTrace;

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      if (widget.errorBuilder != null) {
        return widget.errorBuilder!(_error!, _stackTrace);
      }
      return ErrorView(
        error: _error!,
        stackTrace: _stackTrace,
        onRetry: _retry,
      );
    }

    return widget.child;
  }

  /// Resets error state to attempt reloading the child tree.
  void _retry() {
    setState(() {
      _error = null;
      _stackTrace = null;
    });
  }
}

/// Convenience wrapper configuring [ErrorBoundary] with centralized error logging.
class AppErrorWidget extends StatelessWidget {
  final Widget child;
  final Widget Function(Object error, StackTrace? stackTrace)? errorBuilder;
  final void Function(Object error, StackTrace? stackTrace)? onError;

  const AppErrorWidget({
    super.key,
    required this.child,
    this.errorBuilder,
    this.onError,
  });

  @override
  Widget build(BuildContext context) {
    return ErrorBoundary(
      errorBuilder: errorBuilder,
      onError: (err, stack) {
        ErrorHandler.handleError(err, stack, context: 'AppErrorWidget');
        onError?.call(err, stack);
      },
      child: child,
    );
  }

  /// Factory builder for AppErrorWidget.
  static Widget builder({
    required Widget child,
    Widget Function(Object error, StackTrace? stackTrace)? errorBuilder,
    void Function(Object error, StackTrace? stackTrace)? onError,
  }) {
    return ErrorBoundary(
      errorBuilder: errorBuilder,
      onError: onError,
      child: child,
    );
  }
}

/// User-facing fallback error presentation screen.
class ErrorView extends StatelessWidget {
  final Object error;
  final StackTrace? stackTrace;
  final VoidCallback? onRetry;
  final VoidCallback? onReport;
  final String? customMessage;

  const ErrorView({
    super.key,
    required this.error,
    this.stackTrace,
    this.onRetry,
    this.onReport,
    this.customMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(60),
                ),
                child: Icon(
                  Icons.error_outline,
                  size: 60,
                  color: Colors.red[400],
                ),
              ),
              
              const SizedBox(height: 32),
              
              Text(
                'Something went wrong',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 16),
              
              Text(
                customMessage ?? 'An unexpected error occurred. You can retry or report this issue.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              
              if (error.toString().isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red[200]!),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Error Details:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red[700],
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _getSimplifiedErrorMessage(error),
                        style: TextStyle(
                          color: Colors.red[600],
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 32),
              
              if (onRetry != null) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF667EEA),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              
              if (kDebugMode) ...[
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _showErrorDetails(context),
                    icon: const Icon(Icons.bug_report),
                    label: const Text('View Stack Details'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              
              if (onReport != null) ...[
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: onReport,
                    icon: const Icon(Icons.report_problem),
                    label: const Text('Report Issue'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Simplifies error messages for end-user readability.
  String _getSimplifiedErrorMessage(Object error) {
    final errorString = error.toString();
    
    if (errorString.contains('Hive') || errorString.contains('hive')) {
      return 'Local database error. You may need to clear local data or restart.';
    } else if (errorString.contains('Adapter') || errorString.contains('adapter')) {
      return 'Component initialization error. Please restart the application.';
    } else if (errorString.contains('Notification') || errorString.contains('notification')) {
      return 'Notification service error. Continuing with notifications disabled.';
    } else if (errorString.contains('Permission') || errorString.contains('permission')) {
      return 'Permission error. Please verify application permissions in device settings.';
    } else if (errorString.contains('Storage') || errorString.contains('storage')) {
      return 'Storage error. Please check available disk space.';
    } else if (errorString.contains('Network') || errorString.contains('network')) {
      return 'Internet connection error.';
    } else if (errorString.contains('Initialization') || errorString.contains('initialization')) {
      return 'App setup failed. Please restart the application.';
    } else {
      return errorString.length > 100 
          ? '${errorString.substring(0, 100)}...'
          : errorString;
    }
  }

  void _showErrorDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Exception:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SelectableText(
                error.toString(),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 16),
              if (stackTrace != null) ...[
                const Text(
                  'Stack Trace:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SelectableText(
                  stackTrace.toString(),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

/// Lightweight error boundary for small inline components.
class SimpleErrorBoundary extends StatelessWidget {
  final Widget child;
  final Widget Function(Object error)? errorBuilder;

  const SimpleErrorBoundary({
    super.key,
    required this.child,
    this.errorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return ErrorBoundary(
      errorBuilder: (error, stackTrace) {
        if (errorBuilder != null) {
          return errorBuilder!(error);
        }
        
        return Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.red[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.red[200]!),
          ),
          child: Row(
            children: [
              Icon(Icons.error, color: Colors.red[400], size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Error: ${error.toString()}',
                  style: TextStyle(
                    color: Colors.red[700],
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: child,
    );
  }
}

/// Mixin providing standard error handling lifecycle to State classes.
mixin ErrorBoundaryMixin<T extends StatefulWidget> on State<T> {
  Object? _lastError;
  StackTrace? _lastStackTrace;

  bool get hasError => _lastError != null;

  Object? get lastError => _lastError;

  void clearError() {
    setState(() {
      _lastError = null;
      _lastStackTrace = null;
    });
  }

  Widget buildErrorView() {
    return ErrorView(
      error: _lastError!,
      stackTrace: _lastStackTrace,
      onRetry: clearError,
    );
  }
}
