import 'dart:async';
import 'dart:io';
import '../utils/logger.dart';

/// Comprehensive error handling for AI services
class AIErrorHandler {
  /// Handle and categorize AI service errors
  static AIServiceError handleError(
    dynamic error,
    String serviceName,
    String operation,
  ) {
    if (error is AIServiceError) {
      return error; // Already processed
    }

    if (error is TimeoutException) {
      return AIServiceError(
        type: AIErrorType.timeout,
        message: 'Request timeout for $serviceName.$operation',
        serviceName: serviceName,
        operation: operation,
        originalError: error,
        isRetryable: true,
      );
    }

    if (error is SocketException) {
      return AIServiceError(
        type: AIErrorType.network,
        message: 'Network error for $serviceName.$operation: ${error.message}',
        serviceName: serviceName,
        operation: operation,
        originalError: error,
        isRetryable: true,
      );
    }

    if (error is FormatException) {
      return AIServiceError(
        type: AIErrorType.parsing,
        message:
            'Response parsing error for $serviceName.$operation: ${error.message}',
        serviceName: serviceName,
        operation: operation,
        originalError: error,
        isRetryable: false,
      );
    }

    if (error is HttpException) {
      final statusCode = _extractStatusCode(error.message);
      return AIServiceError(
        type: _categorizeHttpError(statusCode),
        message: 'HTTP error for $serviceName.$operation: ${error.message}',
        serviceName: serviceName,
        operation: operation,
        originalError: error,
        statusCode: statusCode,
        isRetryable: _isRetryableHttpError(statusCode),
      );
    }

    // Generic error
    return AIServiceError(
      type: AIErrorType.unknown,
      message:
          'Unexpected error for $serviceName.$operation: ${error.toString()}',
      serviceName: serviceName,
      operation: operation,
      originalError: error,
      isRetryable: false,
    );
  }

  /// Get user-friendly error message
  static String getUserFriendlyMessage(AIServiceError error) {
    switch (error.type) {
      case AIErrorType.network:
        return 'Unable to connect to AI services. Please check your internet connection and try again.';

      case AIErrorType.timeout:
        return 'The AI service is taking longer than expected. Please try again.';

      case AIErrorType.rateLimited:
        return 'Too many requests. Please wait a moment before trying again.';

      case AIErrorType.authentication:
        return 'AI service authentication failed. Please contact support.';

      case AIErrorType.invalidInput:
        return 'The uploaded file is not supported or is corrupted. Please try a different image.';

      case AIErrorType.serviceUnavailable:
        return 'AI services are temporarily unavailable. Please try again later.';

      case AIErrorType.quotaExceeded:
        return 'AI service quota exceeded. Please try again later or contact support.';

      case AIErrorType.parsing:
        return 'Unable to process the AI service response. Please try again.';

      case AIErrorType.unknown:
        return 'An unexpected error occurred. Please try again or contact support.';
    }
  }

  /// Get suggested recovery actions
  static List<String> getRecoveryActions(AIServiceError error) {
    switch (error.type) {
      case AIErrorType.network:
        return [
          'Check your internet connection',
          'Try again in a few moments',
          'Switch to a different network if available',
        ];

      case AIErrorType.timeout:
        return [
          'Try again with a smaller image',
          'Check your internet connection speed',
          'Try again later when the service is less busy',
        ];

      case AIErrorType.rateLimited:
        return [
          'Wait a few minutes before trying again',
          'Reduce the frequency of requests',
        ];

      case AIErrorType.authentication:
        return [
          'Contact support for assistance',
          'Check if the service is properly configured',
        ];

      case AIErrorType.invalidInput:
        return [
          'Try a different image file',
          'Ensure the image is in a supported format (PNG, JPG, JPEG)',
          'Check that the image file is not corrupted',
        ];

      case AIErrorType.serviceUnavailable:
        return [
          'Try again in a few minutes',
          'Check the service status page',
          'Use manual customization options in the meantime',
        ];

      case AIErrorType.quotaExceeded:
        return [
          'Try again later',
          'Contact support to increase quota limits',
          'Use cached results when available',
        ];

      case AIErrorType.parsing:
        return [
          'Try the operation again',
          'Contact support if the problem persists',
        ];

      case AIErrorType.unknown:
        return [
          'Try the operation again',
          'Restart the application if the problem persists',
          'Contact support with error details',
        ];
    }
  }

  /// Log error with appropriate level
  static void logError(AIServiceError error) {
    final logData = {
      'errorType': error.type.toString(),
      'serviceName': error.serviceName,
      'operation': error.operation,
      'message': error.message,
      'isRetryable': error.isRetryable,
      'statusCode': error.statusCode,
      'timestamp': error.timestamp.toIso8601String(),
    };

    switch (error.type) {
      case AIErrorType.network:
      case AIErrorType.timeout:
      case AIErrorType.rateLimited:
        AppLogger.w(
          'AI Service Error',
          category: LogCategory.network,
          component: error.serviceName,
          operation: error.operation,
          context: logData,
        );
        break;

      case AIErrorType.authentication:
      case AIErrorType.serviceUnavailable:
      case AIErrorType.quotaExceeded:
        AppLogger.e(
          'AI Service Error',
          category: LogCategory.network,
          component: error.serviceName,
          operation: error.operation,
          context: logData,
        );
        break;

      case AIErrorType.invalidInput:
      case AIErrorType.parsing:
        AppLogger.i(
          'AI Service Error',
          category: LogCategory.general,
          component: error.serviceName,
          operation: error.operation,
          context: logData,
        );
        break;

      case AIErrorType.unknown:
        AppLogger.e(
          'AI Service Unexpected Error',
          category: LogCategory.general,
          component: error.serviceName,
          operation: error.operation,
          context: logData,
        );
        break;
    }
  }

  /// Extract status code from HTTP error message
  static int? _extractStatusCode(String message) {
    final regex = RegExp(r'(\d{3})');
    final match = regex.firstMatch(message);
    return match != null ? int.tryParse(match.group(1)!) : null;
  }

  /// Categorize HTTP errors by status code
  static AIErrorType _categorizeHttpError(int? statusCode) {
    if (statusCode == null) return AIErrorType.unknown;

    switch (statusCode) {
      case 400:
        return AIErrorType.invalidInput;
      case 401:
      case 403:
        return AIErrorType.authentication;
      case 429:
        return AIErrorType.rateLimited;
      case 500:
      case 502:
      case 503:
      case 504:
        return AIErrorType.serviceUnavailable;
      default:
        if (statusCode >= 400 && statusCode < 500) {
          return AIErrorType.invalidInput;
        } else if (statusCode >= 500) {
          return AIErrorType.serviceUnavailable;
        }
        return AIErrorType.unknown;
    }
  }

  /// Check if HTTP error is retryable
  static bool _isRetryableHttpError(int? statusCode) {
    if (statusCode == null) return false;

    // Retryable status codes
    return [429, 500, 502, 503, 504].contains(statusCode);
  }
}

/// AI service error types
enum AIErrorType {
  network,
  timeout,
  rateLimited,
  authentication,
  invalidInput,
  serviceUnavailable,
  quotaExceeded,
  parsing,
  unknown,
}

/// Structured AI service error
class AIServiceError implements Exception {
  final AIErrorType type;
  final String message;
  final String serviceName;
  final String operation;
  final dynamic originalError;
  final int? statusCode;
  final bool isRetryable;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  AIServiceError({
    required this.type,
    required this.message,
    required this.serviceName,
    required this.operation,
    this.originalError,
    this.statusCode,
    required this.isRetryable,
    DateTime? timestamp,
    this.metadata,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Create a network error
  factory AIServiceError.network(
    String serviceName,
    String operation, {
    dynamic originalError,
  }) {
    return AIServiceError(
      type: AIErrorType.network,
      message: 'Network error for $serviceName.$operation',
      serviceName: serviceName,
      operation: operation,
      originalError: originalError,
      isRetryable: true,
    );
  }

  /// Create a timeout error
  factory AIServiceError.timeout(
    String serviceName,
    String operation, {
    dynamic originalError,
  }) {
    return AIServiceError(
      type: AIErrorType.timeout,
      message: 'Timeout error for $serviceName.$operation',
      serviceName: serviceName,
      operation: operation,
      originalError: originalError,
      isRetryable: true,
    );
  }

  /// Create a rate limit error
  factory AIServiceError.rateLimited(String serviceName, String operation) {
    return AIServiceError(
      type: AIErrorType.rateLimited,
      message: 'Rate limit exceeded for $serviceName.$operation',
      serviceName: serviceName,
      operation: operation,
      isRetryable: true,
    );
  }

  /// Create an authentication error
  factory AIServiceError.authentication(String serviceName, String operation) {
    return AIServiceError(
      type: AIErrorType.authentication,
      message: 'Authentication failed for $serviceName.$operation',
      serviceName: serviceName,
      operation: operation,
      isRetryable: false,
    );
  }

  /// Create an invalid input error
  factory AIServiceError.invalidInput(
    String serviceName,
    String operation,
    String details,
  ) {
    return AIServiceError(
      type: AIErrorType.invalidInput,
      message: 'Invalid input for $serviceName.$operation: $details',
      serviceName: serviceName,
      operation: operation,
      isRetryable: false,
    );
  }

  @override
  String toString() {
    return 'AIServiceError{type: $type, service: $serviceName, operation: $operation, message: $message, retryable: $isRetryable}';
  }
}
