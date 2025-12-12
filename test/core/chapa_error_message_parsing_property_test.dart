import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/Core/chapa_error_handler.dart';
import 'dart:convert';
import 'dart:math';

/// **Feature: chapa-payment-fix, Property 12: Error Message Parsing**
/// **Validates: Requirements 3.2**
///
/// Property: For any error response from the Chapa API, the system should parse and return meaningful error messages
void main() {
  group('Chapa Error Message Parsing Property Tests', () {
    test(
      'Property 12: Error message parsing should extract meaningful messages from API responses',
      () {
        final random = Random();

        // Run property test with 100 iterations
        for (int i = 0; i < 100; i++) {
          // Generate random status codes and response bodies
          final statusCode = _generateRandomStatusCode(random);
          final responseBody = _generateRandomResponseBody(random);

          // Parse the error
          final chapaError = ChapaErrorHandler.parseApiError(
            statusCode,
            responseBody,
          );

          // Verify that error parsing always produces meaningful results
          expect(
            chapaError.message,
            isNotEmpty,
            reason:
                'Error message should never be empty for status $statusCode',
          );

          expect(
            chapaError.userFriendlyMessage,
            isNotEmpty,
            reason:
                'User-friendly message should never be empty for status $statusCode',
          );

          expect(
            chapaError.category,
            isNotNull,
            reason:
                'Error category should always be assigned for status $statusCode',
          );

          expect(
            chapaError.severity,
            isNotNull,
            reason:
                'Error severity should always be assigned for status $statusCode',
          );

          // Verify that context contains relevant information
          expect(
            chapaError.context,
            isNotNull,
            reason:
                'Error context should always be provided for status $statusCode',
          );

          expect(
            chapaError.context!['statusCode'],
            equals(statusCode),
            reason: 'Context should contain the original status code',
          );

          // Verify that technical details are provided
          expect(
            chapaError.technicalDetails,
            isNotNull,
            reason: 'Technical details should always be provided for debugging',
          );

          // Verify that error categorization is appropriate for status code
          _verifyErrorCategorization(statusCode, chapaError);

          // Verify that user messages are user-friendly (no technical jargon)
          _verifyUserFriendlyMessage(chapaError.userFriendlyMessage!);
        }
      },
    );

    test(
      'Property 12: Error parsing should handle malformed JSON gracefully',
      () {
        final random = Random();

        // Test with various malformed JSON responses
        for (int i = 0; i < 50; i++) {
          final statusCode = _generateRandomStatusCode(random);
          final malformedJson = _generateMalformedJson(random);

          // Should not throw exception
          expect(
            () {
              final chapaError = ChapaErrorHandler.parseApiError(
                statusCode,
                malformedJson,
              );

              // Should still produce meaningful error
              expect(chapaError.message, isNotEmpty);
              expect(chapaError.userFriendlyMessage, isNotEmpty);
              expect(chapaError.category, isNotNull);
            },
            returnsNormally,
            reason: 'Error parsing should handle malformed JSON gracefully',
          );
        }
      },
    );

    test(
      'Property 12: Error parsing should preserve original error information',
      () {
        final random = Random();

        for (int i = 0; i < 100; i++) {
          final statusCode = _generateRandomStatusCode(random);
          final responseBody = _generateRandomResponseBody(random);

          final chapaError = ChapaErrorHandler.parseApiError(
            statusCode,
            responseBody,
          );

          // Original information should be preserved in context or technical details
          expect(
            chapaError.context!['rawResponse'],
            equals(responseBody),
            reason: 'Original response body should be preserved in context',
          );

          expect(
            chapaError.technicalDetails,
            contains(statusCode.toString()),
            reason: 'Technical details should contain status code information',
          );

          // If response contains JSON with message, it should be extracted
          try {
            final jsonData = json.decode(responseBody);
            if (jsonData is Map<String, dynamic> &&
                jsonData.containsKey('message')) {
              expect(
                chapaError.message,
                contains(jsonData['message']),
                reason: 'API message should be extracted from JSON response',
              );
            }
          } catch (e) {
            // Not JSON, that's fine
          }
        }
      },
    );
  });
}

/// Generate random HTTP status codes that could be returned by Chapa API
int _generateRandomStatusCode(Random random) {
  final statusCodes = [200, 400, 401, 403, 404, 422, 429, 500, 502, 503, 504];
  return statusCodes[random.nextInt(statusCodes.length)];
}

/// Generate random response bodies that could be returned by Chapa API
String _generateRandomResponseBody(Random random) {
  final responseTypes = [
    // Valid JSON with message
    () => json.encode({
      'message': _generateRandomMessage(random),
      'error': 'VALIDATION_ERROR',
      'status': 'failed',
    }),
    // Valid JSON without message
    () => json.encode({'error': 'UNKNOWN_ERROR', 'status': 'failed'}),
    // Empty JSON
    () => '{}',
    // Empty string
    () => '',
    // Plain text error
    () => 'Internal Server Error',
    // HTML error page
    () => '<html><body>Error 500</body></html>',
  ];

  final generator = responseTypes[random.nextInt(responseTypes.length)];
  return generator();
}

/// Generate random error messages
String _generateRandomMessage(Random random) {
  final messages = [
    'Invalid API key provided',
    'Insufficient funds',
    'Transaction not found',
    'Invalid request parameters',
    'Rate limit exceeded',
    'Service temporarily unavailable',
    'Authentication failed',
    'Invalid transaction reference',
    'Payment method not supported',
    'Currency not supported',
  ];

  return messages[random.nextInt(messages.length)];
}

/// Generate malformed JSON strings
String _generateMalformedJson(Random random) {
  final malformedTypes = [
    '{"message": "error"', // Missing closing brace
    '{"message": }', // Missing value
    '{message: "error"}', // Missing quotes on key
    '{"message": "error",}', // Trailing comma
    'null',
    'undefined',
    '{"message": "error" "status": "failed"}', // Missing comma
    '[{"message": "error"}', // Missing closing bracket
  ];

  return malformedTypes[random.nextInt(malformedTypes.length)];
}

/// Verify that error categorization matches the status code
void _verifyErrorCategorization(int statusCode, ChapaError error) {
  switch (statusCode) {
    case 400:
    case 422:
      expect(
        error.category,
        equals(ChapaErrorCategory.validation),
        reason: 'Status $statusCode should be categorized as validation error',
      );
      break;
    case 401:
    case 403:
      expect(
        error.category,
        equals(ChapaErrorCategory.configuration),
        reason:
            'Status $statusCode should be categorized as configuration error',
      );
      break;
    case 404:
    case 429:
    case 500:
    case 502:
    case 503:
    case 504:
      expect(
        error.category,
        equals(ChapaErrorCategory.api),
        reason: 'Status $statusCode should be categorized as API error',
      );
      break;
  }
}

/// Verify that user-friendly messages don't contain technical jargon
void _verifyUserFriendlyMessage(String message) {
  final technicalTerms = [
    'HTTP',
    'JSON',
    'API',
    'null',
    'exception',
    'stack trace',
    'debug',
    'parse',
    'serialize',
  ];

  final lowerMessage = message.toLowerCase();

  // User-friendly messages should avoid technical terms
  for (final term in technicalTerms) {
    expect(
      lowerMessage.contains(term.toLowerCase()),
      isFalse,
      reason: 'User-friendly message should not contain technical term: $term',
    );
  }

  // Should be helpful and actionable
  expect(
    message.length,
    greaterThan(10),
    reason: 'User-friendly message should be descriptive',
  );
}
