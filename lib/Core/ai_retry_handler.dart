import 'dart:async';
import 'dart:math';
import '../utils/logger.dart';
import 'ai_error_handler.dart';

/// Handles retry logic for AI service operations
class AIRetryHandler {
  static const int defaultMaxRetries = 3;
  static const Duration defaultBaseDelay = Duration(seconds: 1);
  static const Duration defaultMaxDelay = Duration(seconds: 30);

  /// Execute an operation with retry logic
  static Future<T> executeWithRetry<T>({
    required Future<T> Function() operation,
    required String serviceName,
    required String operationName,
    int maxRetries = defaultMaxRetries,
    Duration baseDelay = defaultBaseDelay,
    Duration maxDelay = defaultMaxDelay,
    bool Function(AIServiceError)? shouldRetry,
  }) async {
    int attempt = 0;
    AIServiceError? lastError;

    while (attempt <= maxRetries) {
      try {
        if (attempt > 0) {
          final delay = _calculateDelay(attempt, baseDelay, maxDelay);

          AppLogger.i(
            'AI Service Retry',
            category: LogCategory.retry,
            component: serviceName,
            operation: operationName,
            context: {
              'attempt': attempt + 1,
              'maxRetries': maxRetries + 1,
              'delayMs': delay.inMilliseconds,
            },
          );

          await Future.delayed(delay);
        }

        final result = await operation();

        if (attempt > 0) {
          AppLogger.i(
            'AI Service Retry Success',
            category: LogCategory.retry,
            component: serviceName,
            operation: operationName,
            context: {
              'successfulAttempt': attempt + 1,
              'totalAttempts': attempt + 1,
            },
          );
        }

        return result;
      } catch (error) {
        final aiError = AIErrorHandler.handleError(
          error,
          serviceName,
          operationName,
        );
        lastError = aiError;

        // Check if we should retry
        final shouldRetryError =
            shouldRetry?.call(aiError) ?? aiError.isRetryable;

        if (attempt >= maxRetries || !shouldRetryError) {
          AppLogger.e(
            'AI Service Retry Failed',
            category: LogCategory.retry,
            component: serviceName,
            operation: operationName,
            context: {
              'totalAttempts': attempt + 1,
              'finalError': aiError.message,
              'errorType': aiError.type.toString(),
              'isRetryable': aiError.isRetryable,
            },
          );

          AIErrorHandler.logError(aiError);
          throw aiError;
        }

        AppLogger.w(
          'AI Service Retry Attempt Failed',
          category: LogCategory.retry,
          component: serviceName,
          operation: operationName,
          context: {
            'attempt': attempt + 1,
            'error': aiError.message,
            'errorType': aiError.type.toString(),
            'willRetry': true,
          },
        );

        attempt++;
      }
    }

    // This should never be reached, but just in case
    throw lastError ??
        AIServiceError(
          type: AIErrorType.unknown,
          message: 'Retry handler failed unexpectedly',
          serviceName: serviceName,
          operation: operationName,
          isRetryable: false,
        );
  }

  /// Execute multiple operations with retry logic in parallel
  static Future<List<T>> executeMultipleWithRetry<T>({
    required List<Future<T> Function()> operations,
    required String serviceName,
    required String operationName,
    int maxRetries = defaultMaxRetries,
    Duration baseDelay = defaultBaseDelay,
    Duration maxDelay = defaultMaxDelay,
    bool Function(AIServiceError)? shouldRetry,
  }) async {
    final futures =
        operations
            .map(
              (operation) => executeWithRetry<T>(
                operation: operation,
                serviceName: serviceName,
                operationName: operationName,
                maxRetries: maxRetries,
                baseDelay: baseDelay,
                maxDelay: maxDelay,
                shouldRetry: shouldRetry,
              ),
            )
            .toList();

    return await Future.wait(futures);
  }

  /// Execute an operation with circuit breaker pattern
  static Future<T> executeWithCircuitBreaker<T>({
    required Future<T> Function() operation,
    required String serviceName,
    required String operationName,
    int failureThreshold = 5,
    Duration recoveryTimeout = const Duration(minutes: 1),
  }) async {
    final circuitBreaker = _getCircuitBreaker(serviceName, operationName);

    if (circuitBreaker.isOpen) {
      if (DateTime.now().difference(circuitBreaker.lastFailureTime) >
          recoveryTimeout) {
        // Try to recover
        circuitBreaker.state = CircuitBreakerState.halfOpen;
        AppLogger.i(
          'Circuit Breaker Half-Open',
          category: LogCategory.network,
          component: serviceName,
          operation: operationName,
        );
      } else {
        throw AIServiceError(
          type: AIErrorType.serviceUnavailable,
          message: 'Circuit breaker is open for $serviceName.$operationName',
          serviceName: serviceName,
          operation: operationName,
          isRetryable: true,
        );
      }
    }

    try {
      final result = await operation();

      if (circuitBreaker.state == CircuitBreakerState.halfOpen) {
        circuitBreaker.reset();
        AppLogger.i(
          'Circuit Breaker Closed',
          category: LogCategory.network,
          component: serviceName,
          operation: operationName,
        );
      }

      return result;
    } catch (error) {
      final aiError = AIErrorHandler.handleError(
        error,
        serviceName,
        operationName,
      );

      circuitBreaker.recordFailure();

      if (circuitBreaker.failureCount >= failureThreshold) {
        circuitBreaker.open();
        AppLogger.w(
          'Circuit Breaker Opened',
          category: LogCategory.network,
          component: serviceName,
          operation: operationName,
          context: {
            'failureCount': circuitBreaker.failureCount,
            'threshold': failureThreshold,
          },
        );
      }

      throw aiError;
    }
  }

  /// Calculate exponential backoff delay with jitter
  static Duration _calculateDelay(
    int attempt,
    Duration baseDelay,
    Duration maxDelay,
  ) {
    final exponentialDelay = baseDelay * pow(2, attempt - 1);
    final jitter = Random().nextDouble() * 0.1; // 10% jitter
    final delayWithJitter = exponentialDelay * (1 + jitter);

    return delayWithJitter > maxDelay ? maxDelay : delayWithJitter;
  }

  /// Get or create circuit breaker for service operation
  static CircuitBreaker _getCircuitBreaker(
    String serviceName,
    String operationName,
  ) {
    final key = '$serviceName.$operationName';
    return _circuitBreakers.putIfAbsent(key, () => CircuitBreaker());
  }

  static final Map<String, CircuitBreaker> _circuitBreakers = {};
}

/// Circuit breaker implementation for AI services
class CircuitBreaker {
  CircuitBreakerState state = CircuitBreakerState.closed;
  int failureCount = 0;
  DateTime lastFailureTime = DateTime.now();

  bool get isOpen => state == CircuitBreakerState.open;
  bool get isClosed => state == CircuitBreakerState.closed;
  bool get isHalfOpen => state == CircuitBreakerState.halfOpen;

  void recordFailure() {
    failureCount++;
    lastFailureTime = DateTime.now();
  }

  void open() {
    state = CircuitBreakerState.open;
    lastFailureTime = DateTime.now();
  }

  void reset() {
    state = CircuitBreakerState.closed;
    failureCount = 0;
  }
}

/// Circuit breaker states
enum CircuitBreakerState {
  closed, // Normal operation
  open, // Failing, reject requests
  halfOpen, // Testing if service recovered
}

/// Retry configuration for different error types
class RetryConfig {
  final int maxRetries;
  final Duration baseDelay;
  final Duration maxDelay;
  final bool Function(AIServiceError)? shouldRetry;

  const RetryConfig({
    this.maxRetries = AIRetryHandler.defaultMaxRetries,
    this.baseDelay = AIRetryHandler.defaultBaseDelay,
    this.maxDelay = AIRetryHandler.defaultMaxDelay,
    this.shouldRetry,
  });

  /// Conservative retry config for critical operations
  static const conservative = RetryConfig(
    maxRetries: 2,
    baseDelay: Duration(seconds: 2),
    maxDelay: Duration(seconds: 10),
  );

  /// Aggressive retry config for non-critical operations
  static const aggressive = RetryConfig(
    maxRetries: 5,
    baseDelay: Duration(milliseconds: 500),
    maxDelay: Duration(seconds: 60),
  );

  /// Network-specific retry config
  static const network = RetryConfig(
    maxRetries: 3,
    baseDelay: Duration(seconds: 1),
    maxDelay: Duration(seconds: 30),
    shouldRetry: _shouldRetryNetworkError,
  );

  static bool _shouldRetryNetworkError(AIServiceError error) {
    return error.type == AIErrorType.network ||
        error.type == AIErrorType.timeout ||
        error.type == AIErrorType.serviceUnavailable;
  }
}
