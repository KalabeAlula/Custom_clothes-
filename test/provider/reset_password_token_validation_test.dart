import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'dart:math';

void main() {
  group('Reset Password Token Validation Property Tests', () {
    // Property 5: Token validation determines form display
    // **Feature: password-reset-redesign, Property 5: Token validation determines form display**
    // **Validates: Requirements 2.2**
    test('Property 5: Token validation determines form display', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        final container = ProviderContainer();
        final resetPasswordNotifier = container.read(
          resetPasswordFormProvider.notifier,
        );

        // Generate random token scenarios
        final tokenScenario = _generateRandomTokenScenario();
        final token = tokenScenario['token'] as String?;
        final expectedValid = tokenScenario['expectedValid'] as bool;

        // Property: For any token provided to the reset password page,
        // the system should validate the token and display the appropriate UI
        // (form for valid tokens, error for invalid tokens)

        // Test token validation
        resetPasswordNotifier.validateToken(token);
        final state = container.read(resetPasswordFormProvider);

        // Verify that token validation correctly determines form display state
        expect(
          state.isTokenValid,
          equals(expectedValid),
          reason:
              'Token validation should correctly determine validity for token: $token',
        );

        // For invalid tokens, verify error message is set
        if (!expectedValid) {
          expect(
            state.error,
            isNotNull,
            reason: 'Invalid tokens should set an error message',
          );
          expect(
            state.error!.isNotEmpty,
            isTrue,
            reason: 'Error message should not be empty for invalid tokens',
          );
          expect(
            _isUserFriendlyErrorMessage(state.error!),
            isTrue,
            reason: 'Error message should be user-friendly',
          );
        }

        // For valid tokens, verify no error is set initially
        if (expectedValid) {
          expect(
            state.error,
            isNull,
            reason: 'Valid tokens should not set an error message initially',
          );
        }

        // Verify state consistency
        expect(
          state.isTokenValid == expectedValid,
          isTrue,
          reason:
              'Token validity state should be consistent with validation result',
        );

        container.dispose();
      }
    });

    test('Property 5a: Token validation consistency', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        final container = ProviderContainer();
        final resetPasswordNotifier = container.read(
          resetPasswordFormProvider.notifier,
        );

        final token = _generateRandomToken();

        // Property: Same token should produce consistent validation results
        resetPasswordNotifier.validateToken(token);
        final state1 = container.read(resetPasswordFormProvider);

        // Reset and validate again
        final container2 = ProviderContainer();
        final resetPasswordNotifier2 = container2.read(
          resetPasswordFormProvider.notifier,
        );
        resetPasswordNotifier2.validateToken(token);
        final state2 = container2.read(resetPasswordFormProvider);

        expect(
          state1.isTokenValid,
          equals(state2.isTokenValid),
          reason: 'Same token should produce consistent validation results',
        );

        container.dispose();
        container2.dispose();
      }
    });

    test('Property 5b: Token validation error handling', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        final container = ProviderContainer();
        final resetPasswordNotifier = container.read(
          resetPasswordFormProvider.notifier,
        );

        // Generate various invalid token scenarios
        final invalidToken = _generateInvalidToken();

        // Property: Invalid tokens should always result in appropriate error handling
        expect(
          () => resetPasswordNotifier.validateToken(invalidToken),
          returnsNormally,
          reason:
              'Token validation should not throw exceptions for invalid tokens',
        );

        final state = container.read(resetPasswordFormProvider);

        // Verify invalid tokens are handled properly
        expect(
          state.isTokenValid,
          isFalse,
          reason: 'Invalid tokens should result in isTokenValid = false',
        );

        expect(
          state.error,
          isNotNull,
          reason: 'Invalid tokens should set an error message',
        );

        container.dispose();
      }
    });

    test('Property 5c: Token validation state isolation', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        final container = ProviderContainer();
        final resetPasswordNotifier = container.read(
          resetPasswordFormProvider.notifier,
        );

        final token1 = _generateRandomToken();
        final token2 = _generateRandomToken();

        // Property: Token validation should not be affected by previous validations
        resetPasswordNotifier.validateToken(token1);
        final state1 = container.read(resetPasswordFormProvider);

        resetPasswordNotifier.validateToken(token2);
        final state2 = container.read(resetPasswordFormProvider);

        // Verify that the second validation is independent of the first
        final expectedValid2 = _isValidToken(token2);
        expect(
          state2.isTokenValid,
          equals(expectedValid2),
          reason:
              'Token validation should be independent of previous validations',
        );

        container.dispose();
      }
    });
  });

  group('Reset Password Token Validation Unit Tests', () {
    test('validateToken sets isTokenValid to false for null token', () {
      final container = ProviderContainer();
      final notifier = container.read(resetPasswordFormProvider.notifier);

      notifier.validateToken(null);
      final state = container.read(resetPasswordFormProvider);

      expect(state.isTokenValid, isFalse);
      expect(state.error, isNotNull);
      expect(state.error, contains('No reset token found'));

      container.dispose();
    });

    test('validateToken sets isTokenValid to false for empty token', () {
      final container = ProviderContainer();
      final notifier = container.read(resetPasswordFormProvider.notifier);

      notifier.validateToken('');
      final state = container.read(resetPasswordFormProvider);

      expect(state.isTokenValid, isFalse);
      expect(state.error, isNotNull);
      expect(state.error, contains('No reset token found'));

      container.dispose();
    });

    test('validateToken sets isTokenValid to true for non-empty token', () {
      final container = ProviderContainer();
      final notifier = container.read(resetPasswordFormProvider.notifier);

      notifier.validateToken('valid_token_123');
      final state = container.read(resetPasswordFormProvider);

      expect(state.isTokenValid, isTrue);
      expect(state.error, isNull);

      container.dispose();
    });
  });
}

/// Helper function to generate random token scenarios
Map<String, dynamic> _generateRandomTokenScenario() {
  final random = Random();
  final scenarios = [
    // Valid token scenarios (any non-null, non-empty string is valid)
    {'token': 'valid_token_123456789', 'expectedValid': true},
    {
      'token':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c',
      'expectedValid': true,
    },
    {'token': 'abcdef1234567890abcdef1234567890', 'expectedValid': true},
    {'token': 'reset_token_with_underscores_123', 'expectedValid': true},
    {'token': 'ResetToken123WithMixedCase', 'expectedValid': true},
    {'token': '   ', 'expectedValid': true}, // whitespace is non-empty
    {'token': 'short', 'expectedValid': true}, // any non-empty string is valid
    {'token': '123', 'expectedValid': true}, // any non-empty string is valid
    // Invalid token scenarios (only null and empty string are invalid)
    {'token': null, 'expectedValid': false},
    {'token': '', 'expectedValid': false},
  ];

  return scenarios[random.nextInt(scenarios.length)];
}

/// Helper function to generate random token
String? _generateRandomToken() {
  final random = Random();
  final tokenTypes = [
    null,
    '',
    '   ',
    'short',
    '123',
    'valid_token_123456789',
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c',
    'abcdef1234567890abcdef1234567890',
    'reset_token_with_underscores_123',
    'ResetToken123WithMixedCase',
    _generateRandomValidToken(),
    _generateRandomInvalidToken(),
  ];

  return tokenTypes[random.nextInt(tokenTypes.length)];
}

/// Helper function to generate random valid token
String _generateRandomValidToken() {
  final random = Random();
  final chars =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-';
  final length = random.nextInt(20) + 10; // 10-30 characters

  return String.fromCharCodes(
    Iterable.generate(
      length,
      (_) => chars.codeUnitAt(random.nextInt(chars.length)),
    ),
  );
}

/// Helper function to generate random invalid token
String _generateRandomInvalidToken() {
  final random = Random();
  final invalidTokens = [
    '',
    '   ',
    'a',
    '12',
    'short',
    '123456789', // exactly 9 characters (too short)
  ];

  return invalidTokens[random.nextInt(invalidTokens.length)];
}

/// Helper function to generate invalid token
String? _generateInvalidToken() {
  final random = Random();
  final invalidTokens = [
    null,
    '', // only null and empty string are invalid based on current implementation
  ];

  return invalidTokens[random.nextInt(invalidTokens.length)];
}

/// Helper function to check if a token is valid based on current validation logic
bool _isValidToken(String? token) {
  // Based on the current implementation in ResetPasswordFormNotifier.validateToken
  // The method only sets isTokenValid to false for null or empty tokens
  // All other tokens are considered valid (default state is isTokenValid = true)
  return token != null && token.isNotEmpty;
}

/// Helper function to check if error message is user-friendly
bool _isUserFriendlyErrorMessage(String message) {
  // Check for user-friendly characteristics
  return message.isNotEmpty &&
      !message.contains('null') &&
      !message.contains('Exception') &&
      !message.contains('Error:') &&
      message.length > 5 &&
      (message.contains('reset') ||
          message.contains('token') ||
          message.contains('link') ||
          message.contains('request'));
}
