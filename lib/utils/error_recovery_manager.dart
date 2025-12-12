import 'package:flutter/foundation.dart';
import 'package:custom_ware_clothes/utils/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Comprehensive error recovery and logging manager for OAuth callback processing
/// and authentication-related errors
class ErrorRecoveryManager {
  /// Handles JavaScript errors that occur during OAuth callback processing
  static void handleJavaScriptError(dynamic error, {String? context}) {
    final errorContext = AuthErrorContext(
      operation: 'javascript_error',
      error: error,
      context: {
        'context': context ?? 'unknown',
        'error_type': error.runtimeType.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      },
      timestamp: DateTime.now(),
      isRecoverable: _isRecoverableJavaScriptError(error),
    );

    logAuthenticationError('JavaScript Error', errorContext);

    // In debug mode, provide more detailed error information
    if (kDebugMode) {
      AppLogger.debug('JavaScript Error Details: ${error.toString()}');
      AppLogger.debug('Stack trace available: ${error is Error}');
    }
  }

  /// Logs authentication errors with comprehensive context information
  static void logAuthenticationError(
    String operation,
    dynamic error, {
    Map<String, dynamic>? additionalContext,
  }) {
    final errorContext =
        error is AuthErrorContext
            ? error
            : AuthErrorContext(
              operation: operation,
              error: error,
              context: additionalContext ?? {},
              timestamp: DateTime.now(),
              isRecoverable: isRecoverableError(error),
            );

    // Log critical authentication errors even in production
    final isCritical = _isCriticalAuthError(errorContext);

    final logMessage = _formatErrorMessage(errorContext);

    if (isCritical) {
      AppLogger.e(logMessage, criticalError: true);
    } else {
      AppLogger.e(logMessage);
    }

    // In debug mode, log additional context
    if (kDebugMode) {
      AppLogger.debug('Error Context: ${errorContext.context}');
      AppLogger.debug('Recoverable: ${errorContext.isRecoverable}');
    }
  }

  /// Determines the appropriate recovery route based on the error type
  static String getRecoveryRoute(dynamic error) {
    if (error is AuthErrorContext) {
      // For authentication errors, determine recovery based on operation
      switch (error.operation) {
        case 'oauth_callback':
        case 'oauth_processing':
          return '/'; // Return to landing page for OAuth errors
        case 'password_reset':
          return '/reset-password'; // Stay on reset page for reset errors
        case 'javascript_error':
          return '/'; // Return to landing page for JS errors
        default:
          return '/'; // Default to landing page
      }
    }

    // For other error types, default to landing page
    return '/';
  }

  /// Determines if an error is recoverable
  static bool isRecoverableError(dynamic error) {
    if (error is AuthErrorContext) {
      return error.isRecoverable;
    }

    // Check for specific error types
    if (error is AuthException) {
      // For graceful degradation, most auth errors should be considered recoverable
      // The system should attempt to handle them gracefully rather than crash
      return true;
    }

    if (error is FormatException) {
      return true; // URL parsing errors are usually recoverable
    }

    // Default to recoverable for unknown errors - graceful degradation principle
    return true;
  }

  /// Classifies errors into different categories for appropriate handling
  static ErrorClassification classifyError(dynamic error) {
    if (error is AuthException) {
      return _classifyAuthException(error);
    }

    if (error is FormatException) {
      return ErrorClassification.urlParsing;
    }

    if (error.toString().toLowerCase().contains('javascript')) {
      return ErrorClassification.javascript;
    }

    if (error.toString().toLowerCase().contains('network')) {
      return ErrorClassification.network;
    }

    return ErrorClassification.unknown;
  }

  /// Provides recovery strategies based on error classification
  static RecoveryStrategy getRecoveryStrategy(
    ErrorClassification classification,
  ) {
    switch (classification) {
      case ErrorClassification.authentication:
        return RecoveryStrategy.redirectToAuth;
      case ErrorClassification.network:
        return RecoveryStrategy.retry;
      case ErrorClassification.urlParsing:
        return RecoveryStrategy.defaultRoute;
      case ErrorClassification.javascript:
        return RecoveryStrategy.gracefulDegradation;
      case ErrorClassification.unknown:
        return RecoveryStrategy.defaultRoute;
    }
  }

  /// Executes the appropriate recovery strategy
  static Future<void> executeRecoveryStrategy(
    RecoveryStrategy strategy, {
    Map<String, dynamic>? context,
  }) async {
    switch (strategy) {
      case RecoveryStrategy.retry:
        AppLogger.d('Executing retry recovery strategy');
        // Implementation would depend on the specific operation being retried
        break;
      case RecoveryStrategy.redirectToAuth:
        AppLogger.d('Executing redirect to auth recovery strategy');
        // Implementation would trigger navigation to auth page
        break;
      case RecoveryStrategy.defaultRoute:
        AppLogger.d('Executing default route recovery strategy');
        // Implementation would trigger navigation to landing page
        break;
      case RecoveryStrategy.gracefulDegradation:
        AppLogger.d('Executing graceful degradation recovery strategy');
        // Implementation would disable problematic features and continue
        break;
    }
  }

  // Private helper methods

  static bool _isRecoverableJavaScriptError(dynamic error) {
    final errorString = error.toString().toLowerCase();

    // Non-recoverable JavaScript errors
    final nonRecoverablePatterns = [
      'out of memory',
      'stack overflow',
      'maximum call stack',
    ];

    return !nonRecoverablePatterns.any(
      (pattern) => errorString.contains(pattern),
    );
  }

  static bool _isCriticalAuthError(AuthErrorContext errorContext) {
    // Critical errors that should be logged even in production
    final criticalOperations = [
      'oauth_callback',
      'authentication_state_change',
      'user_session_creation',
    ];

    return criticalOperations.contains(errorContext.operation) ||
        !errorContext.isRecoverable;
  }

  static String _formatErrorMessage(AuthErrorContext errorContext) {
    final buffer = StringBuffer();
    buffer.write('[${errorContext.operation.toUpperCase()}] ');
    buffer.write('${errorContext.error}');

    if (errorContext.context.isNotEmpty) {
      buffer.write(' | Context: ${errorContext.context}');
    }

    return buffer.toString();
  }

  static ErrorClassification _classifyAuthException(AuthException exception) {
    final message = exception.message.toLowerCase();

    if (message.contains('network') || message.contains('timeout')) {
      return ErrorClassification.network;
    }

    return ErrorClassification.authentication;
  }
}

/// Data class representing authentication error context
class AuthErrorContext {
  final String operation;
  final dynamic error;
  final Map<String, dynamic> context;
  final DateTime timestamp;
  final bool isRecoverable;

  const AuthErrorContext({
    required this.operation,
    required this.error,
    required this.context,
    required this.timestamp,
    required this.isRecoverable,
  });

  @override
  String toString() {
    return 'AuthErrorContext(operation: $operation, error: $error, context: $context, timestamp: $timestamp, isRecoverable: $isRecoverable)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is AuthErrorContext &&
        other.operation == operation &&
        other.error == error &&
        _mapEquals(other.context, context) &&
        other.timestamp == timestamp &&
        other.isRecoverable == isRecoverable;
  }

  @override
  int get hashCode {
    return Object.hash(
      operation,
      error,
      Object.hashAll(context.entries.map((e) => Object.hash(e.key, e.value))),
      timestamp,
      isRecoverable,
    );
  }

  /// Helper method to compare maps
  bool _mapEquals(Map<String, dynamic> a, Map<String, dynamic> b) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (a[key] != b[key]) return false;
    }
    return true;
  }
}

/// Enum representing different error classifications
enum ErrorClassification {
  authentication,
  network,
  urlParsing,
  javascript,
  unknown,
}

/// Enum representing different recovery strategies
enum RecoveryStrategy {
  retry,
  redirectToAuth,
  defaultRoute,
  gracefulDegradation,
}
