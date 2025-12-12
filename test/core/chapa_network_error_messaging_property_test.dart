import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/Core/chapa_error_handler.dart';
import 'dart:math';

/// **Feature: chapa-payment-fix, Property 5: Network Error Messaging**
/// **Validates: Requirements 1.5**
///
/// Property: For any network connectivity failure during API communication, the system should provide clear, user-friendly error messages
void main() {
  group('Chapa Network Error Messaging Property Tests', () {
    test('Property 5: Network errors should provide clear, user-friendly messages', () {
      final random = Random();

      // Run property test with 100 iterations
      for (int i = 0; i < 100; i++) {
        // Generate different types of network errors
        final networkError = _generateNetworkError(random);

        // Handle the network error
        final chapaError = ChapaErrorHandler.handleNetworkError(networkError);

        // Verify that network errors are properly categorized
        expect(
          chapaError.category,
          equals(ChapaErrorCategory.network),
          reason: 'Network errors should be categorized as network errors',
        );

        // Verify that error message is meaningful
        expect(
          chapaError.message,
          isNotEmpty,
          reason: 'Network error message should not be empty',
        );

        expect(
          chapaError.message.toLowerCase(),
          anyOf([
            contains('network'),
            contains('connection'),
            contains('timeout'),
            contains('ssl'),
            contains('tls'),
          ]),
          reason:
              'Network error message should indicate the type of network issue',
        );

        // Verify that user-friendly message is provided
        expect(
          chapaError.userFriendlyMessage,
          isNotNull,
          reason: 'User-friendly message should be provided for network errors',
        );

        expect(
          chapaError.userFriendlyMessage!,
          isNotEmpty,
          reason: 'User-friendly message should not be empty',
        );

        // Verify that user message is actually user-friendly (no technical jargon)
        final userMessage = chapaError.userFriendlyMessage!.toLowerCase();

        final technicalTerms = [
          'exception',
          'stack trace',
          'null pointer',
          'socketexception',
          'handshakeexception',
          'timeoutexception',
          'http status',
          'tcp',
          'ssl handshake',
          'certificate chain',
        ];

        for (final term in technicalTerms) {
          expect(
            userMessage.contains(term),
            isFalse,
            reason:
                'User message should not contain technical term "$term": ${chapaError.userFriendlyMessage}',
          );
        }

        // Verify that user message provides actionable guidance
        expect(
          userMessage,
          anyOf([
            contains('try again'),
            contains('check'),
            contains('connection'),
            contains('internet'),
            contains('wait'),
          ]),
          reason:
              'User message should provide actionable guidance: ${chapaError.userFriendlyMessage}',
        );

        // Verify that technical details are preserved for debugging
        expect(
          chapaError.technicalDetails,
          isNotNull,
          reason: 'Technical details should be preserved for debugging',
        );

        expect(
          chapaError.technicalDetails!,
          contains(networkError.toString()),
          reason: 'Technical details should contain original error information',
        );

        // Verify that context contains error type information
        expect(
          chapaError.context,
          isNotNull,
          reason: 'Context should be provided',
        );

        expect(
          chapaError.context!['errorType'],
          isNotNull,
          reason: 'Context should identify the specific type of network error',
        );

        expect(
          chapaError.context!['originalError'],
          equals(networkError.toString()),
          reason: 'Original error should be preserved in context',
        );
      }
    });

    test(
      'Property 5: Different network error types should have appropriate user messages',
      () {
        final networkErrorTypes = {
          'timeout': [
            'TimeoutException: Operation timed out',
            'Connection timeout',
            'Request timed out after 30 seconds',
          ],
          'connection': [
            'SocketException: Connection refused',
            'SocketException: Network is unreachable',
            'Connection failed',
          ],
          'ssl': [
            'HandshakeException: Handshake error',
            'Certificate verification failed',
            'SSL connection error',
          ],
        };

        for (final errorType in networkErrorTypes.keys) {
          for (final errorMessage in networkErrorTypes[errorType]!) {
            final chapaError = ChapaErrorHandler.handleNetworkError(
              Exception(errorMessage),
            );

            // Verify error type is correctly identified
            expect(
              chapaError.context!['errorType'],
              equals(errorType),
              reason:
                  'Error type should be correctly identified for: $errorMessage',
            );

            // Verify user message is appropriate for the error type
            final userMessage = chapaError.userFriendlyMessage!.toLowerCase();

            switch (errorType) {
              case 'timeout':
                expect(
                  userMessage,
                  contains('timeout'),
                  reason:
                      'Timeout errors should mention timeout in user message: $errorMessage',
                );
                expect(
                  chapaError.severity,
                  equals(ErrorSeverity.warning),
                  reason: 'Timeout errors should be warnings: $errorMessage',
                );
                break;
              case 'connection':
                expect(
                  userMessage,
                  anyOf([
                    contains('connect'),
                    contains('connection'),
                    contains('network'),
                  ]),
                  reason:
                      'Connection errors should mention connection issues: $errorMessage',
                );
                break;
              case 'ssl':
                expect(
                  userMessage,
                  anyOf([
                    contains('secure'),
                    contains('connection'),
                    contains('certificate'),
                  ]),
                  reason:
                      'SSL errors should mention secure connection: $errorMessage',
                );
                break;
            }

            // All network errors should suggest checking internet connection
            expect(
              userMessage,
              anyOf([
                contains('internet'),
                contains('connection'),
                contains('network'),
              ]),
              reason:
                  'All network errors should suggest checking connection: $errorMessage',
            );
          }
        }
      },
    );

    test(
      'Property 5: Network error messages should be consistent and helpful',
      () {
        final random = Random();

        for (int i = 0; i < 50; i++) {
          final networkError = _generateNetworkError(random);
          final chapaError = ChapaErrorHandler.handleNetworkError(networkError);

          final userMessage = chapaError.userFriendlyMessage!;

          // Verify message structure and quality
          expect(
            userMessage.length,
            greaterThan(20),
            reason: 'User message should be descriptive: $userMessage',
          );

          expect(
            userMessage.length,
            lessThan(200),
            reason: 'User message should be concise: $userMessage',
          );

          expect(
            userMessage,
            matches(RegExp(r'^[A-Z]')),
            reason:
                'User message should start with capital letter: $userMessage',
          );

          expect(
            userMessage,
            matches(RegExp(r'[.!?]$')),
            reason:
                'User message should end with proper punctuation: $userMessage',
          );

          // Should not contain multiple consecutive spaces or newlines
          expect(
            userMessage.contains('  '),
            isFalse,
            reason:
                'User message should not contain multiple spaces: $userMessage',
          );

          expect(
            userMessage.contains('\n'),
            isFalse,
            reason: 'User message should not contain newlines: $userMessage',
          );

          // Should provide actionable guidance
          final actionableWords = [
            'try',
            'check',
            'again',
            'wait',
            'ensure',
            'verify',
          ];
          final containsActionableWord = actionableWords.any(
            (word) => userMessage.toLowerCase().contains(word),
          );

          expect(
            containsActionableWord,
            isTrue,
            reason:
                'User message should contain actionable guidance: $userMessage',
          );

          // Should be empathetic and professional
          final negativeWords = ['failed', 'error', 'broken', 'wrong'];
          final positiveWords = ['please', 'try', 'check', 'again'];

          final negativeCount =
              negativeWords
                  .where((word) => userMessage.toLowerCase().contains(word))
                  .length;
          final positiveCount =
              positiveWords
                  .where((word) => userMessage.toLowerCase().contains(word))
                  .length;

          expect(
            positiveCount,
            greaterThanOrEqualTo(negativeCount),
            reason:
                'User message should be more positive than negative: $userMessage',
          );
        }
      },
    );

    test(
      'Property 5: Network error context should preserve debugging information',
      () {
        final random = Random();

        for (int i = 0; i < 100; i++) {
          final networkError = _generateNetworkError(random);
          final chapaError = ChapaErrorHandler.handleNetworkError(networkError);

          // Verify that all necessary debugging information is preserved
          expect(
            chapaError.context,
            isNotNull,
            reason: 'Context should always be provided',
          );

          expect(
            chapaError.context!['originalError'],
            equals(networkError.toString()),
            reason: 'Original error should be preserved exactly',
          );

          expect(
            chapaError.context!['errorType'],
            isNotNull,
            reason: 'Error type should be identified',
          );

          expect(
            chapaError.context!['errorType'],
            isIn(['timeout', 'connection', 'ssl', 'unknown']),
            reason: 'Error type should be one of the known types',
          );

          // Verify that technical details contain useful information
          expect(
            chapaError.technicalDetails,
            isNotNull,
            reason: 'Technical details should be provided',
          );

          expect(
            chapaError.technicalDetails!,
            isNotEmpty,
            reason: 'Technical details should not be empty',
          );

          expect(
            chapaError.technicalDetails!,
            equals(networkError.toString()),
            reason: 'Technical details should contain the full original error',
          );

          // Verify that error can be logged properly
          final logMap = chapaError.toLogMap();
          expect(
            logMap['category'],
            equals('network'),
            reason: 'Log should preserve network category',
          );

          expect(
            logMap['context'],
            isNotNull,
            reason: 'Log should preserve context',
          );

          expect(
            logMap['technicalDetails'],
            isNotNull,
            reason: 'Log should preserve technical details',
          );
        }
      },
    );

    test(
      'Property 5: Network error handling should be resilient to edge cases',
      () {
        final edgeCases = [
          null,
          '',
          'null',
          'undefined',
          Exception(''),
          Exception('   '),
          Exception('A' * 1000), // Very long error
          Exception('Error with special chars: !@#\$%^&*(){}[]|\\:";\'<>?,./'),
          Exception('Error\nwith\nnewlines'),
          Exception('Error\twith\ttabs'),
        ];

        for (final edgeCase in edgeCases) {
          // Should not throw exception
          expect(
            () {
              final chapaError = ChapaErrorHandler.handleNetworkError(edgeCase);

              // Should still produce valid error
              expect(
                chapaError.category,
                equals(ChapaErrorCategory.network),
                reason: 'Should handle edge case gracefully: $edgeCase',
              );

              expect(
                chapaError.message,
                isNotEmpty,
                reason:
                    'Should produce non-empty message for edge case: $edgeCase',
              );

              expect(
                chapaError.userFriendlyMessage,
                isNotNull,
                reason: 'Should produce user message for edge case: $edgeCase',
              );

              expect(
                chapaError.userFriendlyMessage!,
                isNotEmpty,
                reason:
                    'Should produce non-empty user message for edge case: $edgeCase',
              );

              expect(
                chapaError.context,
                isNotNull,
                reason: 'Should produce context for edge case: $edgeCase',
              );
            },
            returnsNormally,
            reason: 'Should handle edge case without throwing: $edgeCase',
          );
        }
      },
    );
  });
}

/// Generate different types of network errors
dynamic _generateNetworkError(Random random) {
  final networkErrorTypes = [
    // Timeout errors
    () => Exception(
      'TimeoutException: Operation timed out after ${random.nextInt(60) + 1} seconds',
    ),
    () => Exception('Connection timeout'),
    () => Exception('Read timeout occurred'),
    () =>
        Exception('Request timed out after ${random.nextInt(30000) + 1000}ms'),

    // Connection errors
    () => Exception(
      'SocketException: Connection refused (OS Error: Connection refused, errno = 111)',
    ),
    () => Exception(
      'SocketException: Network is unreachable (OS Error: Network is unreachable, errno = 101)',
    ),
    () => Exception(
      'SocketException: Connection reset by peer (OS Error: Connection reset by peer, errno = 104)',
    ),
    () => Exception('Connection failed to ${_generateRandomHost(random)}'),
    () => Exception('Unable to connect to remote server'),

    // SSL/TLS errors
    () => Exception(
      'HandshakeException: Handshake error in client (OS Error: CERTIFICATE_VERIFY_FAILED)',
    ),
    () =>
        Exception('HandshakeException: Connection terminated during handshake'),
    () => Exception('Certificate verification failed'),
    () => Exception('SSL connection error'),

    // Generic network errors
    () => Exception('Network error occurred'),
    () => Exception('HTTP request failed'),
    () => Exception('DNS resolution failed'),
    () => Exception('Proxy connection failed'),
  ];

  final generator = networkErrorTypes[random.nextInt(networkErrorTypes.length)];
  return generator();
}

/// Generate random host names for connection errors
String _generateRandomHost(Random random) {
  final hosts = [
    'api.chapa.co',
    'payment.service.com',
    'secure.gateway.net',
    'api.example.org',
    'service.domain.io',
  ];

  return hosts[random.nextInt(hosts.length)];
}
