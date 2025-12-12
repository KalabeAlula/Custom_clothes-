import 'dart:convert';
import 'dart:developer' as developer;

/// Enum representing different categories of errors that can occur during Chapa payment processing
enum ChapaErrorCategory {
  configuration,
  network,
  api,
  validation,
  businessLogic,
}

/// Enum representing different error severity levels
enum ErrorSeverity { debug, info, warning, error, critical }

/// Class representing a structured Chapa error with categorization and context
class ChapaError {
  final ChapaErrorCategory category;
  final ErrorSeverity severity;
  final String message;
  final String? technicalDetails;
  final String? userFriendlyMessage;
  final Map<String, dynamic>? context;
  final DateTime timestamp;

  ChapaError({
    required this.category,
    required this.severity,
    required this.message,
    this.technicalDetails,
    this.userFriendlyMessage,
    this.context,
  }) : timestamp = DateTime.now();

  /// Convert error to a map for logging purposes
  Map<String, dynamic> toLogMap() {
    return {
      'category': category.name,
      'severity': severity.name,
      'message': message,
      'technicalDetails': technicalDetails,
      'userFriendlyMessage': userFriendlyMessage,
      'context': context,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

/// Enhanced error handler for Chapa payment processing
class ChapaErrorHandler {
  static const String _loggerName = 'ChapaErrorHandler';

  /// Parse and categorize HTTP response errors from Chapa API
  static ChapaError parseApiError(int statusCode, String responseBody) {
    try {
      // Try to parse JSON response for structured error information
      final Map<String, dynamic>? errorData = _tryParseJson(responseBody);

      final String apiMessage = errorData?['message'] ?? 'Unknown API error';
      final String? errorCode = errorData?['error']?.toString();

      // Categorize based on status code
      ChapaErrorCategory category;
      ErrorSeverity severity;
      String userMessage;

      switch (statusCode) {
        case 400:
        case 422:
          category = ChapaErrorCategory.validation;
          severity = ErrorSeverity.error;
          userMessage =
              'Invalid payment information provided. Please check your details and try again.';
          break;
        case 401:
          category = ChapaErrorCategory.configuration;
          severity = ErrorSeverity.critical;
          userMessage =
              'Payment service authentication failed. Please contact support.';
          break;
        case 403:
          category = ChapaErrorCategory.configuration;
          severity = ErrorSeverity.critical;
          userMessage =
              'Payment service access denied. Please contact support.';
          break;
        case 404:
          category = ChapaErrorCategory.api;
          severity = ErrorSeverity.error;
          userMessage =
              'Payment service endpoint not found. Please try again later.';
          break;
        case 429:
          category = ChapaErrorCategory.api;
          severity = ErrorSeverity.warning;
          userMessage =
              'Too many payment requests. Please wait a moment and try again.';
          break;
        case 500:
        case 502:
        case 503:
        case 504:
          category = ChapaErrorCategory.api;
          severity = ErrorSeverity.error;
          userMessage =
              'Payment service is temporarily unavailable. Please try again in a few minutes.';
          break;
        default:
          category = ChapaErrorCategory.api;
          severity = ErrorSeverity.error;
          userMessage =
              'An unexpected error occurred during payment processing. Please try again.';
      }

      return ChapaError(
        category: category,
        severity: severity,
        message: 'HTTP $statusCode: $apiMessage',
        technicalDetails:
            'Status: $statusCode, Response: $responseBody, Error Code: $errorCode',
        userFriendlyMessage: userMessage,
        context: {
          'statusCode': statusCode,
          'apiMessage': apiMessage,
          'errorCode': errorCode,
          'rawResponse': responseBody,
        },
      );
    } catch (e) {
      return ChapaError(
        category: ChapaErrorCategory.api,
        severity: ErrorSeverity.error,
        message: 'Failed to parse API error response',
        technicalDetails: 'Parse error: $e, Raw response: $responseBody',
        userFriendlyMessage:
            'An unexpected error occurred during payment processing. Please try again.',
        context: {
          'statusCode': statusCode,
          'parseError': e.toString(),
          'rawResponse': responseBody,
        },
      );
    }
  }

  /// Handle network-related errors (timeouts, connection failures, etc.)
  static ChapaError handleNetworkError(dynamic error) {
    String message;
    String userMessage;
    ErrorSeverity severity;
    Map<String, dynamic> context = {'originalError': error.toString()};

    final errorString = error.toString().toLowerCase();

    // Check for timeout errors first (most specific)
    if (errorString.contains('timeout') ||
        errorString.contains('timeoutexception') ||
        errorString.contains('timed out')) {
      message = 'Network timeout during payment processing';
      userMessage =
          'The payment request timeout occurred. Please check your internet connection and try again.';
      severity = ErrorSeverity.warning;
      context['errorType'] = 'timeout';
    } else if (errorString.contains('handshakeexception') ||
        errorString.contains('certificate') ||
        errorString.contains('ssl')) {
      message = 'SSL/TLS handshake failed during payment processing';
      userMessage =
          'Secure connection to payment service failed. Please try again.';
      severity = ErrorSeverity.error;
      context['errorType'] = 'ssl';
    } else if (errorString.contains('socketexception') ||
        errorString.contains('connection')) {
      // Check if it's a timeout-related socket exception
      if (errorString.contains('timed out')) {
        message = 'Network timeout during payment processing';
        userMessage =
            'The payment request timeout occurred. Please check your internet connection and try again.';
        severity = ErrorSeverity.warning;
        context['errorType'] = 'timeout';
      } else {
        message = 'Network connection failed during payment processing';
        userMessage =
            'Unable to connect to payment service. Please check your internet connection and try again.';
        severity = ErrorSeverity.error;
        context['errorType'] = 'connection';
      }
    } else {
      message = 'Unknown network error during payment processing';
      userMessage =
          'A network error occurred. Please check your internet connection and try again.';
      severity = ErrorSeverity.error;
      context['errorType'] = 'unknown';
    }

    return ChapaError(
      category: ChapaErrorCategory.network,
      severity: severity,
      message: message,
      technicalDetails: error.toString(),
      userFriendlyMessage: userMessage,
      context: context,
    );
  }

  /// Handle configuration-related errors
  static ChapaError handleConfigurationError(
    String message, {
    Map<String, dynamic>? context,
  }) {
    final effectiveMessage =
        message.trim().isEmpty ? 'Configuration error occurred' : message;
    return ChapaError(
      category: ChapaErrorCategory.configuration,
      severity: ErrorSeverity.critical,
      message: effectiveMessage,
      technicalDetails: 'Configuration validation failed: $effectiveMessage',
      userFriendlyMessage:
          'Payment service is not properly configured. Please contact support.',
      context: context ?? {},
    );
  }

  /// Handle validation errors for payment requests
  static ChapaError handleValidationError(String field, String issue) {
    return ChapaError(
      category: ChapaErrorCategory.validation,
      severity: ErrorSeverity.error,
      message: 'Validation failed for field: $field',
      technicalDetails: 'Field: $field, Issue: $issue',
      userFriendlyMessage:
          'Invalid $field provided. Please check your information and try again.',
      context: {'field': field, 'issue': issue},
    );
  }

  /// Handle business logic errors
  static ChapaError handleBusinessLogicError(
    String message, {
    Map<String, dynamic>? context,
  }) {
    return ChapaError(
      category: ChapaErrorCategory.businessLogic,
      severity: ErrorSeverity.error,
      message: message,
      technicalDetails: message,
      userFriendlyMessage:
          'Unable to process payment due to business rules. Please contact support if this persists.',
      context: context ?? {},
    );
  }

  /// Log error with appropriate level and structured format
  static void logError(ChapaError error) {
    final logData = error.toLogMap();

    switch (error.severity) {
      case ErrorSeverity.debug:
        developer.log(
          'DEBUG: ${error.message}',
          name: _loggerName,
          level: 500, // Debug level
          error: error.technicalDetails,
        );
        break;
      case ErrorSeverity.info:
        developer.log(
          'INFO: ${error.message}',
          name: _loggerName,
          level: 800, // Info level
        );
        break;
      case ErrorSeverity.warning:
        developer.log(
          'WARNING: ${error.message}',
          name: _loggerName,
          level: 900, // Warning level
          error: error.technicalDetails,
        );
        break;
      case ErrorSeverity.error:
        developer.log(
          'ERROR: ${error.message}',
          name: _loggerName,
          level: 1000, // Error level
          error: error.technicalDetails,
        );
        break;
      case ErrorSeverity.critical:
        developer.log(
          'CRITICAL: ${error.message}',
          name: _loggerName,
          level: 1200, // Critical level
          error: error.technicalDetails,
        );
        break;
    }

    // Also log structured data for debugging
    developer.log(
      'Structured error data: ${logData.toString()}',
      name: _loggerName,
      level: error.severity == ErrorSeverity.critical ? 1200 : 1000,
    );
  }

  /// Try to parse JSON response, return null if parsing fails
  static Map<String, dynamic>? _tryParseJson(String responseBody) {
    try {
      final dynamic parsed =
          responseBody.isNotEmpty
              ? (responseBody.startsWith('{') || responseBody.startsWith('[')
                  ? _parseJsonString(responseBody)
                  : null)
              : null;
      return parsed is Map<String, dynamic> ? parsed : null;
    } catch (e) {
      return null;
    }
  }

  /// Helper method to parse JSON string
  static dynamic _parseJsonString(String jsonString) {
    try {
      return json.decode(jsonString);
    } catch (e) {
      return null;
    }
  }
}
