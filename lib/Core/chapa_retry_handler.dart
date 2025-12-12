import 'dart:math';
import 'dart:developer' as developer;
import 'chapa_error_handler.dart';

/// Configuration for retry behavior
class RetryConfig {
  final int maxAttempts;
  final Duration initialDelay;
  final double backoffMultiplier;
  final Duration maxDelay;
  final List<int> retryableStatusCodes;

  const RetryConfig({
    this.maxAttempts = 3,
    this.initialDelay = const Duration(seconds: 1),
    this.backoffMultiplier = 2.0,
    this.maxDelay = const Duration(seconds: 30),
    this.retryableStatusCodes = const [408, 429, 500, 502, 503, 504],
  });
}

/// Result of a retry operation
class RetryResult<T> {
  final T? result;
  final ChapaError? error;
  final int attemptCount;
  final bool isSuccess;

  RetryResult.success(this.result, this.attemptCount)
    : error = null,
      isSuccess = true;

  RetryResult.failure(this.error, this.attemptCount)
    : result = null,
      isSuccess = false;
}

/// Enhanced retry handler with exponential backoff for Chapa operations
class ChapaRetryHandler {
  static const String _loggerName = 'ChapaRetryHandler';

  /// Execute an operation with retry logic and exponential backoff
  static Future<RetryResult<T>> executeWithRetry<T>(
    Future<T> Function() operation,
    RetryConfig config, {
    String? operationName,
    bool Function(dynamic error)? shouldRetry,
  }) async {
    int attemptCount = 0;
    Duration currentDelay = config.initialDelay;
    ChapaError? lastError;

    while (attemptCount < config.maxAttempts) {
      attemptCount++;

      try {
        developer.log(
          'Attempting ${operationName ?? 'operation'} (attempt $attemptCount/${config.maxAttempts})',
          name: _loggerName,
          level: 800,
        );

        final result = await operation();

        developer.log(
          '${operationName ?? 'Operation'} succeeded on attempt $attemptCount',
          name: _loggerName,
          level: 800,
        );

        return RetryResult.success(result, attemptCount);
      } catch (error) {
        developer.log(
          'Attempt $attemptCount failed: $error',
          name: _loggerName,
          level: 900,
        );

        // Categorize the error
        final chapaError = _categorizeError(error);
        lastError = chapaError;

        // Log the error
        ChapaErrorHandler.logError(chapaError);

        // Check if we should retry this error
        final shouldRetryError =
            shouldRetry?.call(error) ?? _shouldRetryError(chapaError);

        if (!shouldRetryError || attemptCount >= config.maxAttempts) {
          developer.log(
            '${operationName ?? 'Operation'} failed permanently after $attemptCount attempts',
            name: _loggerName,
            level: 1000,
          );
          break;
        }

        // Wait before retrying (except on the last attempt)
        if (attemptCount < config.maxAttempts) {
          developer.log(
            'Waiting ${currentDelay.inMilliseconds}ms before retry attempt ${attemptCount + 1}',
            name: _loggerName,
            level: 800,
          );

          await Future.delayed(currentDelay);

          // Calculate next delay with exponential backoff and jitter
          currentDelay = _calculateNextDelay(currentDelay, config);
        }
      }
    }

    return RetryResult.failure(lastError!, attemptCount);
  }

  /// Determine if an error should trigger a retry
  static bool _shouldRetryError(ChapaError error) {
    switch (error.category) {
      case ChapaErrorCategory.network:
        // Always retry network errors
        return true;
      case ChapaErrorCategory.api:
        // Retry certain API errors based on status code
        final statusCode = error.context?['statusCode'] as int?;
        if (statusCode != null) {
          const retryableStatusCodes = [408, 429, 500, 502, 503, 504];
          return retryableStatusCodes.contains(statusCode);
        }
        return false;
      case ChapaErrorCategory.configuration:
      case ChapaErrorCategory.validation:
      case ChapaErrorCategory.businessLogic:
        // Don't retry these types of errors
        return false;
    }
  }

  /// Calculate the next delay with exponential backoff and jitter
  static Duration _calculateNextDelay(
    Duration currentDelay,
    RetryConfig config,
  ) {
    // Apply exponential backoff
    final nextDelay = Duration(
      milliseconds:
          (currentDelay.inMilliseconds * config.backoffMultiplier).round(),
    );

    // Cap at maximum delay
    final cappedDelay =
        nextDelay > config.maxDelay ? config.maxDelay : nextDelay;

    // Add jitter to prevent thundering herd problem
    final jitterMs = Random().nextInt(cappedDelay.inMilliseconds ~/ 4);

    return Duration(milliseconds: cappedDelay.inMilliseconds + jitterMs);
  }

  /// Categorize different types of errors for retry decisions
  static ChapaError _categorizeError(dynamic error) {
    if (error is ChapaError) {
      return error;
    }

    // Handle different types of exceptions
    final errorString = error.toString().toLowerCase();

    if (errorString.contains('timeout') ||
        errorString.contains('timeoutexception')) {
      return ChapaErrorHandler.handleNetworkError(error);
    } else if (errorString.contains('socketexception') ||
        errorString.contains('connection')) {
      return ChapaErrorHandler.handleNetworkError(error);
    } else if (errorString.contains('handshakeexception') ||
        errorString.contains('certificate')) {
      return ChapaErrorHandler.handleNetworkError(error);
    } else if (errorString.contains('formatexception') ||
        errorString.contains('json')) {
      return ChapaError(
        category: ChapaErrorCategory.api,
        severity: ErrorSeverity.error,
        message: 'Invalid response format from payment service',
        technicalDetails: error.toString(),
        userFriendlyMessage:
            'Received invalid response from payment service. Please try again.',
        context: {'originalError': error.toString()},
      );
    } else {
      // Generic error handling
      return ChapaError(
        category: ChapaErrorCategory.api,
        severity: ErrorSeverity.error,
        message: 'Unexpected error during payment processing',
        technicalDetails: error.toString(),
        userFriendlyMessage: 'An unexpected error occurred. Please try again.',
        context: {'originalError': error.toString()},
      );
    }
  }

  /// Create retry configuration for payment initialization
  static RetryConfig get paymentInitializationConfig => const RetryConfig(
    maxAttempts: 3,
    initialDelay: Duration(seconds: 1),
    backoffMultiplier: 2.0,
    maxDelay: Duration(seconds: 10),
    retryableStatusCodes: [408, 429, 500, 502, 503, 504],
  );

  /// Create retry configuration for payment verification
  static RetryConfig get paymentVerificationConfig => const RetryConfig(
    maxAttempts: 5,
    initialDelay: Duration(seconds: 2),
    backoffMultiplier: 1.5,
    maxDelay: Duration(seconds: 30),
    retryableStatusCodes: [408, 429, 500, 502, 503, 504],
  );

  /// Create retry configuration for critical operations
  static RetryConfig get criticalOperationConfig => const RetryConfig(
    maxAttempts: 5,
    initialDelay: Duration(milliseconds: 500),
    backoffMultiplier: 2.0,
    maxDelay: Duration(seconds: 60),
    retryableStatusCodes: [408, 429, 500, 502, 503, 504],
  );
}
