import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/Core/chapa_error_handler.dart';
import 'dart:math';

/// **Feature: chapa-payment-fix, Property 15: Critical Error Logging**
/// **Validates: Requirements 3.5**
///
/// Property: For any critical error during payment processing, the system should log detailed debugging information
void main() {
  group('Chapa Critical Error Logging Property Tests', () {
    test(
      'Property 15: Critical errors should log detailed debugging information',
      () {
        final random = Random();

        // Run property test with 100 iterations
        for (int i = 0; i < 100; i++) {
          // Generate different types of critical errors
          final criticalError = _generateCriticalError(random);

          // Verify that critical errors have appropriate severity
          expect(
            criticalError.severity,
            equals(ErrorSeverity.critical),
            reason: 'Critical errors should have critical severity',
          );

          // Verify that error message is meaningful and detailed
          expect(
            criticalError.message,
            isNotEmpty,
            reason: 'Critical error message should not be empty',
          );

          expect(
            criticalError.message.length,
            greaterThan(10),
            reason: 'Critical error message should be descriptive',
          );

          // Verify that technical details are provided for debugging
          expect(
            criticalError.technicalDetails,
            isNotNull,
            reason:
                'Technical details should always be provided for critical errors',
          );

          expect(
            criticalError.technicalDetails!,
            isNotEmpty,
            reason: 'Technical details should not be empty for critical errors',
          );

          // Verify that context contains debugging information
          expect(
            criticalError.context,
            isNotNull,
            reason: 'Context should be provided for debugging',
          );

          expect(
            criticalError.context!,
            isNotEmpty,
            reason: 'Context should contain debugging information',
          );

          // Verify that timestamp is recorded
          expect(
            criticalError.timestamp,
            isNotNull,
            reason: 'Timestamp should be recorded for critical errors',
          );

          expect(
            criticalError.timestamp.isBefore(
              DateTime.now().add(Duration(seconds: 1)),
            ),
            isTrue,
            reason: 'Timestamp should be recent',
          );

          // Verify that error can be converted to log format with all details
          final logMap = criticalError.toLogMap();
          expect(
            logMap,
            isA<Map<String, dynamic>>(),
            reason: 'Critical error should be convertible to log format',
          );

          expect(
            logMap['category'],
            isNotNull,
            reason: 'Log format should include category',
          );

          expect(
            logMap['severity'],
            equals('critical'),
            reason: 'Log format should preserve critical severity',
          );

          expect(
            logMap['message'],
            equals(criticalError.message),
            reason: 'Log format should preserve message',
          );

          expect(
            logMap['technicalDetails'],
            equals(criticalError.technicalDetails),
            reason: 'Log format should preserve technical details',
          );

          expect(
            logMap['context'],
            equals(criticalError.context),
            reason: 'Log format should preserve context',
          );

          expect(
            logMap['timestamp'],
            isNotNull,
            reason: 'Log format should include timestamp',
          );

          // Verify that user-friendly message is provided even for critical errors
          expect(
            criticalError.userFriendlyMessage,
            isNotNull,
            reason:
                'User-friendly message should be provided even for critical errors',
          );

          expect(
            criticalError.userFriendlyMessage!,
            isNotEmpty,
            reason: 'User-friendly message should not be empty',
          );
        }
      },
    );

    test(
      'Property 15: Critical error logging should preserve all debugging context',
      () {
        final random = Random();

        for (int i = 0; i < 50; i++) {
          final errorMessage = _generateRandomErrorMessage(random);
          final context = _generateRandomContext(random);

          final criticalError = ChapaErrorHandler.handleConfigurationError(
            errorMessage,
            context: context,
          );

          // Verify that all provided context is preserved
          expect(
            criticalError.context,
            isNotNull,
            reason: 'Context should be preserved',
          );

          for (final key in context.keys) {
            expect(
              criticalError.context!.containsKey(key),
              isTrue,
              reason: 'Context should preserve key: $key',
            );

            expect(
              criticalError.context![key],
              equals(context[key]),
              reason: 'Context should preserve value for key: $key',
            );
          }

          // Verify that technical details contain the error message
          expect(
            criticalError.technicalDetails,
            contains(errorMessage),
            reason:
                'Technical details should contain the original error message',
          );

          // Verify that the error is properly categorized as configuration
          expect(
            criticalError.category,
            equals(ChapaErrorCategory.configuration),
            reason: 'Configuration errors should be properly categorized',
          );

          // Verify that critical severity is maintained
          expect(
            criticalError.severity,
            equals(ErrorSeverity.critical),
            reason: 'Configuration errors should have critical severity',
          );
        }
      },
    );

    test(
      'Property 15: Critical errors should maintain consistency across different error types',
      () {
        final errorTypes = [
          () => ChapaErrorHandler.handleConfigurationError(
            'Missing API key',
            context: {'operation': 'payment_init'},
          ),
          () => ChapaErrorHandler.handleConfigurationError(
            'Invalid credentials',
            context: {'credential_type': 'secret_key'},
          ),
          () => ChapaErrorHandler.handleConfigurationError(
            'Environment mismatch',
            context: {'expected': 'production', 'actual': 'development'},
          ),
        ];

        for (final errorGenerator in errorTypes) {
          final criticalError = errorGenerator();

          // All critical errors should have consistent structure
          expect(
            criticalError.severity,
            equals(ErrorSeverity.critical),
            reason: 'All configuration errors should be critical',
          );

          expect(
            criticalError.category,
            equals(ChapaErrorCategory.configuration),
            reason: 'All should be configuration category',
          );

          expect(
            criticalError.message,
            isNotEmpty,
            reason: 'All critical errors should have messages',
          );

          expect(
            criticalError.technicalDetails,
            isNotNull,
            reason: 'All critical errors should have technical details',
          );

          expect(
            criticalError.userFriendlyMessage,
            isNotNull,
            reason: 'All critical errors should have user-friendly messages',
          );

          expect(
            criticalError.context,
            isNotNull,
            reason: 'All critical errors should have context',
          );

          expect(
            criticalError.timestamp,
            isNotNull,
            reason: 'All critical errors should have timestamps',
          );

          // Verify log format consistency
          final logMap = criticalError.toLogMap();
          expect(
            logMap.keys,
            containsAll([
              'category',
              'severity',
              'message',
              'technicalDetails',
              'userFriendlyMessage',
              'context',
              'timestamp',
            ]),
            reason:
                'Log format should be consistent across all critical errors',
          );
        }
      },
    );

    test(
      'Property 15: Critical error logging should handle edge cases gracefully',
      () {
        // Test with null context
        final errorWithNullContext = ChapaErrorHandler.handleConfigurationError(
          'Test error with null context',
        );

        expect(
          errorWithNullContext.context,
          isNotNull,
          reason: 'Context should never be null, even when not provided',
        );

        expect(
          errorWithNullContext.context!,
          isEmpty,
          reason: 'Context should be empty map when not provided',
        );

        // Test with empty message
        final errorWithEmptyMessage =
            ChapaErrorHandler.handleConfigurationError('');

        expect(
          errorWithEmptyMessage.message,
          isNotEmpty,
          reason: 'Message should not be empty even when empty string provided',
        );

        expect(
          errorWithEmptyMessage.technicalDetails,
          isNotNull,
          reason:
              'Technical details should be provided even for empty messages',
        );

        // Test with very long message
        final longMessage = 'A' * 1000;
        final errorWithLongMessage = ChapaErrorHandler.handleConfigurationError(
          longMessage,
        );

        expect(
          errorWithLongMessage.message,
          equals(longMessage),
          reason: 'Long messages should be preserved completely',
        );

        expect(
          errorWithLongMessage.technicalDetails,
          contains(longMessage),
          reason: 'Technical details should contain the full long message',
        );

        // Test with special characters
        final specialMessage =
            'Error with special chars: !@#\$%^&*(){}[]|\\:";\'<>?,./';
        final errorWithSpecialChars =
            ChapaErrorHandler.handleConfigurationError(specialMessage);

        expect(
          errorWithSpecialChars.message,
          equals(specialMessage),
          reason: 'Special characters should be preserved in messages',
        );

        final logMap = errorWithSpecialChars.toLogMap();
        expect(
          logMap['message'],
          equals(specialMessage),
          reason: 'Special characters should be preserved in log format',
        );
      },
    );
  });
}

/// Generate different types of critical errors
ChapaError _generateCriticalError(Random random) {
  final errorTypes = [
    () => ChapaErrorHandler.handleConfigurationError(
      'Missing required API key',
      context: {'operation': 'payment_initialization'},
    ),
    () => ChapaErrorHandler.handleConfigurationError(
      'Invalid secret key format',
      context: {'key_length': random.nextInt(100)},
    ),
    () => ChapaErrorHandler.handleConfigurationError(
      'Environment configuration mismatch',
      context: {
        'expected_env': 'production',
        'actual_env': 'development',
        'timestamp': DateTime.now().toIso8601String(),
      },
    ),
    () => ChapaErrorHandler.handleConfigurationError(
      'Authentication credentials expired',
      context: {
        'expiry_date': DateTime.now().subtract(
          Duration(days: random.nextInt(30)),
        ),
      },
    ),
    () => ChapaErrorHandler.handleConfigurationError(
      'Service endpoint unreachable',
      context: {
        'endpoint': 'https://api.chapa.co/v1/transaction/initialize',
        'retry_count': random.nextInt(5),
      },
    ),
  ];

  final generator = errorTypes[random.nextInt(errorTypes.length)];
  return generator();
}

/// Generate random error messages
String _generateRandomErrorMessage(Random random) {
  final messages = [
    'Configuration validation failed',
    'Missing required environment variable',
    'Invalid API endpoint configuration',
    'Authentication service unavailable',
    'Database connection failed',
    'Service initialization error',
    'Critical system component failure',
    'Security validation failed',
    'Resource allocation error',
    'System integrity check failed',
  ];

  return messages[random.nextInt(messages.length)];
}

/// Generate random context maps
Map<String, dynamic> _generateRandomContext(Random random) {
  final contexts = <Map<String, dynamic>>[
    {
      'operation': 'payment_init',
      'user_id': 'user_${random.nextInt(10000)}',
      'timestamp': DateTime.now().toIso8601String(),
    },
    {
      'service': 'chapa_api',
      'endpoint': '/v1/transaction/initialize',
      'method': 'POST',
      'status_code': 500 + random.nextInt(5),
    },
    {
      'environment': random.nextBool() ? 'production' : 'development',
      'version': '1.${random.nextInt(10)}.${random.nextInt(10)}',
      'build_number': random.nextInt(1000),
    },
    {
      'error_count': random.nextInt(10),
      'last_success': DateTime.now().subtract(
        Duration(hours: random.nextInt(24)),
      ),
      'retry_attempts': random.nextInt(5),
    },
    {}, // Empty context
  ];

  return contexts[random.nextInt(contexts.length)];
}
