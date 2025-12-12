import 'package:flutter/foundation.dart';

/// Log levels for categorizing log messages
enum LogLevel { debug, info, warning, error, critical }

/// Log categories for organizing log messages
enum LogCategory { payment, retry, database, network, ui, auth, general }

/// Structured log entry containing all contextual information
class LogEntry {
  final DateTime timestamp;
  final LogLevel level;
  final LogCategory category;
  final String message;
  final String? component;
  final String? operation;
  final String? transactionId;
  final Map<String, dynamic>? context;
  final String? stackTrace;

  LogEntry({
    required this.timestamp,
    required this.level,
    required this.category,
    required this.message,
    this.component,
    this.operation,
    this.transactionId,
    this.context,
    this.stackTrace,
  });

  /// Convert log entry to structured JSON format
  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'level': level.name,
      'category': category.name,
      'message': message,
      if (component != null) 'component': component,
      if (operation != null) 'operation': operation,
      if (transactionId != null) 'transactionId': transactionId,
      if (context != null) 'context': context,
      if (stackTrace != null) 'stackTrace': stackTrace,
    };
  }

  /// Format log entry for console output
  String toConsoleString() {
    final buffer = StringBuffer();
    buffer.write('[${timestamp.toIso8601String()}] ');
    buffer.write('[${level.name.toUpperCase()}] ');
    buffer.write('[${category.name.toUpperCase()}] ');

    if (component != null) {
      buffer.write('[$component] ');
    }

    if (operation != null) {
      buffer.write('[$operation] ');
    }

    if (transactionId != null) {
      buffer.write('[TX:$transactionId] ');
    }

    buffer.write(message);

    if (context != null && context!.isNotEmpty) {
      buffer.write(' | Context: $context');
    }

    if (stackTrace != null) {
      buffer.write('\nStack Trace: $stackTrace');
    }

    return buffer.toString();
  }
}

/// Comprehensive logger utility class with structured logging and contextual information
class AppLogger {
  /// Whether debug logging is enabled
  /// Set to false for production branch to disable debug/info logs
  static const bool loggingEnabled = true;

  /// Minimum log level to output (can be configured per environment)
  static LogLevel minLogLevel = kDebugMode ? LogLevel.debug : LogLevel.warning;

  /// In-memory log storage for monitoring and debugging
  static final List<LogEntry> _logHistory = [];
  static const int _maxLogHistorySize = 1000;

  /// Log a debug message
  static void d(
    String message, {
    LogCategory category = LogCategory.general,
    String? component,
    String? operation,
    String? transactionId,
    Map<String, dynamic>? context,
  }) {
    _log(
      LogLevel.debug,
      category,
      message,
      component: component,
      operation: operation,
      transactionId: transactionId,
      context: context,
    );
  }

  /// Log an info message
  static void i(
    String message, {
    LogCategory category = LogCategory.general,
    String? component,
    String? operation,
    String? transactionId,
    Map<String, dynamic>? context,
  }) {
    _log(
      LogLevel.info,
      category,
      message,
      component: component,
      operation: operation,
      transactionId: transactionId,
      context: context,
    );
  }

  /// Log a warning message
  static void w(
    String message, {
    LogCategory category = LogCategory.general,
    String? component,
    String? operation,
    String? transactionId,
    Map<String, dynamic>? context,
  }) {
    _log(
      LogLevel.warning,
      category,
      message,
      component: component,
      operation: operation,
      transactionId: transactionId,
      context: context,
    );
  }

  /// Log an error message
  static void e(
    String message, {
    LogCategory category = LogCategory.general,
    String? component,
    String? operation,
    String? transactionId,
    Map<String, dynamic>? context,
    String? stackTrace,
    bool criticalError = false,
  }) {
    _log(
      criticalError ? LogLevel.critical : LogLevel.error,
      category,
      message,
      component: component,
      operation: operation,
      transactionId: transactionId,
      context: context,
      stackTrace: stackTrace,
    );
  }

  /// Log a critical error message (always logged regardless of settings)
  static void critical(
    String message, {
    LogCategory category = LogCategory.general,
    String? component,
    String? operation,
    String? transactionId,
    Map<String, dynamic>? context,
    String? stackTrace,
  }) {
    _log(
      LogLevel.critical,
      category,
      message,
      component: component,
      operation: operation,
      transactionId: transactionId,
      context: context,
      stackTrace: stackTrace,
    );
  }

  /// Payment-specific logging methods for better categorization

  /// Log payment verification start
  static void paymentVerificationStart(
    String transactionId, {
    String? paymentMethod,
    String? orderId,
    int? attemptNumber,
  }) {
    i(
      'Payment verification started',
      category: LogCategory.payment,
      component: 'PaymentVerificationService',
      operation: 'verify_payment',
      transactionId: transactionId,
      context: {
        if (paymentMethod != null) 'paymentMethod': paymentMethod,
        if (orderId != null) 'orderId': orderId,
        if (attemptNumber != null) 'attemptNumber': attemptNumber,
      },
    );
  }

  /// Log payment verification success
  static void paymentVerificationSuccess(
    String transactionId, {
    String? paymentId,
    String? orderId,
    double? amount,
    int? attemptNumber,
  }) {
    i(
      'Payment verification successful',
      category: LogCategory.payment,
      component: 'PaymentVerificationService',
      operation: 'verify_payment',
      transactionId: transactionId,
      context: {
        if (paymentId != null) 'paymentId': paymentId,
        if (orderId != null) 'orderId': orderId,
        if (amount != null) 'amount': amount,
        if (attemptNumber != null) 'attemptNumber': attemptNumber,
      },
    );
  }

  /// Log payment verification failure
  static void paymentVerificationFailure(
    String transactionId, {
    String? errorMessage,
    String? orderId,
    int? attemptNumber,
    String? stackTrace,
  }) {
    e(
      'Payment verification failed: ${errorMessage ?? 'Unknown error'}',
      category: LogCategory.payment,
      component: 'PaymentVerificationService',
      operation: 'verify_payment',
      transactionId: transactionId,
      context: {
        if (orderId != null) 'orderId': orderId,
        if (attemptNumber != null) 'attemptNumber': attemptNumber,
      },
      stackTrace: stackTrace,
    );
  }

  /// Log payment persistence start
  static void paymentPersistenceStart(
    String transactionId, {
    String? orderId,
    double? amount,
  }) {
    i(
      'Payment persistence started',
      category: LogCategory.payment,
      component: 'PaymentVerificationService',
      operation: 'persist_payment',
      transactionId: transactionId,
      context: {
        if (orderId != null) 'orderId': orderId,
        if (amount != null) 'amount': amount,
      },
    );
  }

  /// Log payment persistence success
  static void paymentPersistenceSuccess(
    String transactionId, {
    String? paymentId,
    String? orderId,
  }) {
    i(
      'Payment persistence successful',
      category: LogCategory.payment,
      component: 'PaymentVerificationService',
      operation: 'persist_payment',
      transactionId: transactionId,
      context: {
        if (paymentId != null) 'paymentId': paymentId,
        if (orderId != null) 'orderId': orderId,
      },
    );
  }

  /// Log payment persistence failure
  static void paymentPersistenceFailure(
    String transactionId, {
    String? errorMessage,
    String? orderId,
    String? stackTrace,
  }) {
    e(
      'Payment persistence failed: ${errorMessage ?? 'Unknown error'}',
      category: LogCategory.payment,
      component: 'PaymentVerificationService',
      operation: 'persist_payment',
      transactionId: transactionId,
      context: {if (orderId != null) 'orderId': orderId},
      stackTrace: stackTrace,
      criticalError: true,
    );
  }

  /// Log duplicate payment detection
  static void duplicatePaymentDetected(
    String transactionId, {
    String? existingPaymentId,
    String? orderId,
  }) {
    w(
      'Duplicate payment detected',
      category: LogCategory.payment,
      component: 'PaymentVerificationService',
      operation: 'duplicate_check',
      transactionId: transactionId,
      context: {
        if (existingPaymentId != null) 'existingPaymentId': existingPaymentId,
        if (orderId != null) 'orderId': orderId,
      },
    );
  }

  /// Retry-specific logging methods

  /// Log retry operation start
  static void retryOperationStart(
    String operationType, {
    String? transactionId,
    int? attemptNumber,
    int? maxAttempts,
  }) {
    i(
      'Retry operation started: $operationType',
      category: LogCategory.retry,
      component: 'RetryQueueService',
      operation: 'retry_operation',
      transactionId: transactionId,
      context: {
        'operationType': operationType,
        if (attemptNumber != null) 'attemptNumber': attemptNumber,
        if (maxAttempts != null) 'maxAttempts': maxAttempts,
      },
    );
  }

  /// Log retry operation success
  static void retryOperationSuccess(
    String operationType, {
    String? transactionId,
    int? attemptNumber,
  }) {
    i(
      'Retry operation successful: $operationType',
      category: LogCategory.retry,
      component: 'RetryQueueService',
      operation: 'retry_operation',
      transactionId: transactionId,
      context: {
        'operationType': operationType,
        if (attemptNumber != null) 'attemptNumber': attemptNumber,
      },
    );
  }

  /// Log retry operation failure
  static void retryOperationFailure(
    String operationType, {
    String? transactionId,
    int? attemptNumber,
    int? maxAttempts,
    String? errorMessage,
    bool? willRetry,
  }) {
    final level = (willRetry == false) ? LogLevel.error : LogLevel.warning;
    _log(
      level,
      LogCategory.retry,
      'Retry operation failed: $operationType - ${errorMessage ?? 'Unknown error'}',
      component: 'RetryQueueService',
      operation: 'retry_operation',
      transactionId: transactionId,
      context: {
        'operationType': operationType,
        if (attemptNumber != null) 'attemptNumber': attemptNumber,
        if (maxAttempts != null) 'maxAttempts': maxAttempts,
        if (willRetry != null) 'willRetry': willRetry,
      },
    );
  }

  /// Log retry queue entry
  static void retryQueueEntry(
    String operationType, {
    String? queueId,
    String? transactionId,
    String? errorMessage,
  }) {
    i(
      'Operation queued for retry: $operationType',
      category: LogCategory.retry,
      component: 'RetryQueueService',
      operation: 'queue_entry',
      transactionId: transactionId,
      context: {
        'operationType': operationType,
        if (queueId != null) 'queueId': queueId,
        if (errorMessage != null) 'errorMessage': errorMessage,
      },
    );
  }

  /// Get log history for monitoring
  static List<LogEntry> getLogHistory({
    LogLevel? minLevel,
    LogCategory? category,
    String? component,
    int? limit,
  }) {
    var filtered =
        _logHistory.where((entry) {
          if (minLevel != null && entry.level.index < minLevel.index)
            return false;
          if (category != null && entry.category != category) return false;
          if (component != null && entry.component != component) return false;
          return true;
        }).toList();

    if (limit != null && filtered.length > limit) {
      filtered = filtered.sublist(filtered.length - limit);
    }

    return filtered;
  }

  /// Clear log history
  static void clearLogHistory() {
    _logHistory.clear();
  }

  /// Get log statistics
  static Map<String, int> getLogStatistics() {
    final stats = <String, int>{};

    for (final level in LogLevel.values) {
      stats['${level.name}_count'] =
          _logHistory.where((e) => e.level == level).length;
    }

    for (final category in LogCategory.values) {
      stats['${category.name}_count'] =
          _logHistory.where((e) => e.category == category).length;
    }

    stats['total_count'] = _logHistory.length;

    return stats;
  }

  /// Internal logging method
  static void _log(
    LogLevel level,
    LogCategory category,
    String message, {
    String? component,
    String? operation,
    String? transactionId,
    Map<String, dynamic>? context,
    String? stackTrace,
  }) {
    // Check if we should log based on level
    if (!_shouldLog(level)) return;

    final entry = LogEntry(
      timestamp: DateTime.now(),
      level: level,
      category: category,
      message: message,
      component: component,
      operation: operation,
      transactionId: transactionId,
      context: context,
      stackTrace: stackTrace,
    );

    // Add to history
    _logHistory.add(entry);

    // Maintain history size limit
    if (_logHistory.length > _maxLogHistorySize) {
      _logHistory.removeAt(0);
    }

    // Output to console
    _outputToConsole(entry);
  }

  /// Check if we should log based on level and settings
  static bool _shouldLog(LogLevel level) {
    // Critical logs are always logged
    if (level == LogLevel.critical) return true;

    // Check minimum level
    if (level.index < minLogLevel.index) return false;

    // Check if logging is enabled for non-critical logs
    if (!loggingEnabled && level != LogLevel.critical) return false;

    return true;
  }

  /// Output log entry to console
  static void _outputToConsole(LogEntry entry) {
    final output = entry.toConsoleString();

    if (kDebugMode) {
      debugPrint(output);
    } else {
      // In release mode, only output critical errors
      if (entry.level == LogLevel.critical) {
        print(output);
      }
    }
  }

  /// Legacy methods for backward compatibility

  /// Print a debug message (legacy method)
  @Deprecated('Use AppLogger.d() with proper categorization instead')
  static void debug(String message) {
    d(message);
  }
}
