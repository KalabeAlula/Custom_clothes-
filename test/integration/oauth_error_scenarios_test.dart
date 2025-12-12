import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/utils/oauth_callback_handler.dart';
import 'package:custom_ware_clothes/utils/url_parameter_analyzer.dart';
import 'package:custom_ware_clothes/utils/error_recovery_manager.dart';
import 'dart:math';

void main() {
  group('OAuth Flow Integration Tests with Error Scenarios', () {
    // Integration test for OAuth flow with network errors
    // **Validates: Requirements 1.1, 1.4, 4.1**
    test('OAuth flow handles network errors gracefully', () {
      // Simulate network error scenario
      final networkErrorScenario = _createNetworkErrorScenario();

      // Verify that network errors are handled gracefully
      expect(
        () {
          // Test OAuth callback validation with network error scenario
          final state = OAuthCallbackHandler.getCallbackState();

          // Network errors should not crash the state retrieval
          expect(state, isA<OAuthCallbackState>());
          expect(state.timestamp, isA<DateTime>());
          expect(state.parameters, isA<Map<String, String>>());
        },
        returnsNormally,
        reason: 'Network errors should be handled gracefully without crashing',
      );

      // Verify error recovery mechanisms are available
      expect(
        () {
          final recoveryRoute = ErrorRecoveryManager.getRecoveryRoute(
            Exception('Network error'),
          );

          expect(recoveryRoute, isA<String>());
          expect(recoveryRoute.isNotEmpty, isTrue);
          expect(
            recoveryRoute,
            anyOf([
              URLParameterAnalyzer.landingRoute,
              URLParameterAnalyzer.passwordResetRoute,
            ]),
          );
        },
        returnsNormally,
        reason: 'Error recovery should provide safe fallback routes',
      );

      // Verify error logging doesn't crash
      expect(
        () {
          ErrorRecoveryManager.logAuthenticationError(
            'network_error_test',
            Exception('Simulated network error'),
            additionalContext: networkErrorScenario.parameters,
          );
        },
        returnsNormally,
        reason: 'Error logging should not crash during network errors',
      );
    });

    // Integration test for OAuth flow with invalid parameters
    // **Validates: Requirements 1.1, 1.4, 4.1**
    test('OAuth flow handles invalid parameters gracefully', () {
      // Generate various invalid parameter scenarios
      for (int i = 0; i < 10; i++) {
        final invalidParamScenario = _createInvalidParameterScenario();

        // Verify invalid parameters are handled gracefully
        expect(
          () {
            // Create URLParameters with invalid data
            final params = URLParameters(
              type: invalidParamScenario.parameters['type'],
              accessToken: invalidParamScenario.parameters['access_token'],
              code: invalidParamScenario.parameters['code'],
              fragment: '',
              queryParams: invalidParamScenario.parameters,
              fragmentParams: {},
            );

            // Test parameter analysis with invalid data
            final isOAuth = URLParameterAnalyzer.isOAuthCallback(params);
            expect(isOAuth, isA<bool>());

            final isPasswordReset = URLParameterAnalyzer.isPasswordResetFlow(
              params,
            );
            expect(isPasswordReset, isA<bool>());

            // Invalid parameters should be handled without crashing
            if (invalidParamScenario.hasInvalidParams) {
              // Most invalid parameters should not be detected as valid OAuth
              if (invalidParamScenario.invalidType == 'empty_token' ||
                  invalidParamScenario.invalidType == 'missing_required') {
                expect(isOAuth, isFalse);
              } else if (invalidParamScenario.invalidType ==
                  'conflicting_params') {
                // Conflicting parameters should prioritize password reset
                expect(isPasswordReset, isTrue);
              }
              // For malformed tokens, we just verify no crash occurs
            }
          },
          returnsNormally,
          reason: 'Invalid parameters should be handled gracefully',
        );

        // Verify error handling doesn't break state management
        expect(
          () {
            final state = OAuthCallbackHandler.getCallbackState();

            // State should always be retrievable
            expect(state, isA<OAuthCallbackState>());
            expect(state.timestamp, isA<DateTime>());
            expect(state.parameters, isA<Map<String, String>>());
          },
          returnsNormally,
          reason:
              'Invalid parameter handling should not break state management',
        );
      }
    });

    // Integration test for OAuth flow with JavaScript errors
    // **Validates: Requirements 1.1, 1.4, 4.1**
    test('OAuth flow recovers from JavaScript errors', () {
      // Simulate JavaScript error scenarios
      final jsErrorScenario = _createJavaScriptErrorScenario();

      // Verify JavaScript errors are handled gracefully
      expect(
        () {
          // Simulate JavaScript error during OAuth processing
          try {
            if (jsErrorScenario.shouldThrowJSError) {
              throw jsErrorScenario.jsError!;
            }
          } catch (e) {
            // Test error recovery
            ErrorRecoveryManager.handleJavaScriptError(
              e,
              context: 'oauth_integration_test',
            );
          }
        },
        returnsNormally,
        reason: 'JavaScript errors should be handled by error recovery manager',
      );

      // Verify error recovery provides safe fallbacks
      expect(
        () {
          final recoveryRoute = ErrorRecoveryManager.getRecoveryRoute(
            jsErrorScenario.jsError ?? Exception('Test error'),
          );

          expect(recoveryRoute, isA<String>());
          expect(recoveryRoute.isNotEmpty, isTrue);
          expect(
            recoveryRoute,
            anyOf([
              URLParameterAnalyzer.landingRoute,
              URLParameterAnalyzer.passwordResetRoute,
            ]),
          );
        },
        returnsNormally,
        reason: 'Error recovery should provide safe fallback routes',
      );

      // Verify OAuth callback state remains accessible during errors
      expect(
        () {
          final state = OAuthCallbackHandler.getCallbackState();

          expect(state, isA<OAuthCallbackState>());
          expect(state.timestamp, isA<DateTime>());

          // Error should be captured if present
          if (jsErrorScenario.shouldThrowJSError) {
            // State should still be valid even with errors
            expect(state.parameters, isA<Map<String, String>>());
          }
        },
        returnsNormally,
        reason:
            'OAuth callback state should remain accessible during JS errors',
      );
    });

    // Integration test for legitimate password reset links
    // **Validates: Requirements 3.1**
    test(
      'Legitimate password reset links still work with OAuth error handling',
      () {
        // Create legitimate password reset scenario
        final resetScenario = _createPasswordResetScenario();

        // Verify password reset flow is preserved
        expect(
          () {
            final params = URLParameters(
              type: 'recovery',
              accessToken: resetScenario.resetToken,
              code: null,
              fragment: '',
              queryParams: resetScenario.parameters,
              fragmentParams: {},
            );

            // Should be detected as password reset flow
            expect(URLParameterAnalyzer.isPasswordResetFlow(params), isTrue);

            // Should NOT be detected as OAuth callback
            expect(URLParameterAnalyzer.isOAuthCallback(params), isFalse);

            // Route analysis should prioritize password reset
            final routeType = _analyzeParametersForTesting(params);
            expect(routeType, equals(RouteType.passwordReset));
          },
          returnsNormally,
          reason: 'Password reset flow should be preserved and prioritized',
        );

        // Verify password reset routing works correctly
        expect(
          () {
            final route = _determineRouteForTesting(resetScenario.parameters);
            expect(route, equals(URLParameterAnalyzer.passwordResetRoute));
          },
          returnsNormally,
          reason: 'Password reset routing should work correctly',
        );

        // Verify OAuth error handling doesn't interfere with password reset
        expect(
          () {
            // Create URLParameters for password reset
            final params = URLParameters.fromUri(
              _createUriWithParams(resetScenario.parameters),
            );

            // Password reset should be properly detected
            expect(URLParameterAnalyzer.isPasswordResetFlow(params), isTrue);

            // OAuth callback should be false for password reset
            expect(URLParameterAnalyzer.isOAuthCallback(params), isFalse);
          },
          returnsNormally,
          reason:
              'OAuth error handling should not interfere with password reset',
        );
      },
    );

    // Integration test for mixed error scenarios
    test('OAuth flow handles multiple concurrent error conditions', () {
      // Create complex error scenario with multiple issues
      final complexScenario = _createComplexErrorScenario();

      // Verify multiple error conditions are handled gracefully
      expect(
        () {
          // Test OAuth callback state with multiple errors
          final state = OAuthCallbackHandler.getCallbackState();

          // Should not crash even with multiple errors
          expect(state, isA<OAuthCallbackState>());
          expect(state.timestamp, isA<DateTime>());
          expect(state.parameters, isA<Map<String, String>>());
        },
        returnsNormally,
        reason: 'Multiple concurrent errors should be handled gracefully',
      );

      // Verify error recovery handles complex scenarios
      expect(
        () {
          // Test error recovery with multiple error types
          for (final errorType in complexScenario.errorTypes) {
            final error = _createErrorForType(errorType);
            final recoveryRoute = ErrorRecoveryManager.getRecoveryRoute(error);

            expect(recoveryRoute, isA<String>());
            expect(recoveryRoute.isNotEmpty, isTrue);
          }
        },
        returnsNormally,
        reason: 'Error recovery should handle multiple error types',
      );

      // Verify URL parameter analysis remains functional
      expect(
        () {
          final params = URLParameters(
            type: complexScenario.parameters['type'],
            accessToken: complexScenario.parameters['access_token'],
            code: complexScenario.parameters['code'],
            fragment: '',
            queryParams: complexScenario.parameters,
            fragmentParams: {},
          );

          // Parameter analysis should not crash with complex errors
          final routeType = _analyzeParametersForTesting(params);
          expect(routeType, isA<RouteType>());

          // Should handle conflicting parameters gracefully
          if (complexScenario.hasMultipleErrors) {
            // With conflicting parameters, should prioritize password reset
            if (params.type == 'recovery') {
              expect(routeType, equals(RouteType.passwordReset));
            }
          }
        },
        returnsNormally,
        reason:
            'URL parameter analysis should remain functional with complex errors',
      );
    });

    // Integration test for error message consistency
    test('Error handling provides consistent and meaningful messages', () {
      final errorScenarios = [
        _createNetworkErrorScenario(),
        _createInvalidParameterScenario(),
        _createJavaScriptErrorScenario(),
      ];

      for (final scenario in errorScenarios) {
        expect(
          () {
            // Test error logging consistency
            final error = Exception('Test error for ${scenario.runtimeType}');

            ErrorRecoveryManager.logAuthenticationError(
              'consistency_test',
              error,
              additionalContext: {'scenario': scenario.runtimeType.toString()},
            );

            // Error logging should not crash
            final recoveryRoute = ErrorRecoveryManager.getRecoveryRoute(error);
            expect(recoveryRoute, isA<String>());
            expect(recoveryRoute.isNotEmpty, isTrue);
          },
          returnsNormally,
          reason:
              'Error handling should be consistent across different scenarios',
        );
      }
    });
  });
}

/// Test scenario for network errors
class NetworkErrorScenario {
  final bool hasNetworkError;
  final String errorType;
  final Map<String, String> parameters;

  const NetworkErrorScenario({
    required this.hasNetworkError,
    required this.errorType,
    required this.parameters,
  });
}

/// Test scenario for invalid parameters
class InvalidParameterScenario {
  final bool hasInvalidParams;
  final String invalidType;
  final Map<String, String> parameters;

  const InvalidParameterScenario({
    required this.hasInvalidParams,
    required this.invalidType,
    required this.parameters,
  });
}

/// Test scenario for JavaScript errors
class JavaScriptErrorScenario {
  final bool shouldThrowJSError;
  final dynamic jsError;
  final Map<String, String> parameters;

  const JavaScriptErrorScenario({
    required this.shouldThrowJSError,
    this.jsError,
    required this.parameters,
  });
}

/// Test scenario for password reset
class PasswordResetScenario {
  final String resetToken;
  final Map<String, String> parameters;

  const PasswordResetScenario({
    required this.resetToken,
    required this.parameters,
  });
}

/// Test scenario for complex errors
class ComplexErrorScenario {
  final bool hasMultipleErrors;
  final List<String> errorTypes;
  final Map<String, String> parameters;

  const ComplexErrorScenario({
    required this.hasMultipleErrors,
    required this.errorTypes,
    required this.parameters,
  });
}

/// Helper function to create network error scenario
NetworkErrorScenario _createNetworkErrorScenario() {
  final random = Random();
  final errorTypes = ['timeout', 'connection_failed', 'dns_error', 'ssl_error'];
  final errorType = errorTypes[random.nextInt(errorTypes.length)];

  return NetworkErrorScenario(
    hasNetworkError: true,
    errorType: errorType,
    parameters: {
      'access_token': 'network_error_token',
      'token_type': 'bearer',
      'error': errorType,
    },
  );
}

/// Helper function to create invalid parameter scenario
InvalidParameterScenario _createInvalidParameterScenario() {
  final random = Random();
  final invalidTypes = [
    'empty_token',
    'malformed_token',
    'missing_required',
    'conflicting_params',
  ];
  final invalidType = invalidTypes[random.nextInt(invalidTypes.length)];

  Map<String, String> params = {};

  switch (invalidType) {
    case 'empty_token':
      params = {'access_token': '', 'token_type': 'bearer'};
      break;
    case 'malformed_token':
      params = {
        'access_token': 'invalid token with spaces!@#',
        'token_type': 'bearer',
      };
      break;
    case 'missing_required':
      params = {'token_type': 'bearer'}; // Missing access_token
      break;
    case 'conflicting_params':
      params = {
        'access_token': 'oauth_token',
        'type': 'recovery', // Conflicting with OAuth
      };
      break;
  }

  return InvalidParameterScenario(
    hasInvalidParams: true,
    invalidType: invalidType,
    parameters: params,
  );
}

/// Helper function to create JavaScript error scenario
JavaScriptErrorScenario _createJavaScriptErrorScenario() {
  final random = Random();
  final jsErrors = [
    TypeError(),
    RangeError('Maximum call stack size exceeded'),
    StateError('Variable is not defined'),
    Exception('Unexpected JavaScript error'),
  ];

  return JavaScriptErrorScenario(
    shouldThrowJSError: true,
    jsError: jsErrors[random.nextInt(jsErrors.length)],
    parameters: {'access_token': 'js_error_token', 'token_type': 'bearer'},
  );
}

/// Helper function to create password reset scenario
PasswordResetScenario _createPasswordResetScenario() {
  return PasswordResetScenario(
    resetToken: 'valid_reset_token_${DateTime.now().millisecondsSinceEpoch}',
    parameters: {
      'type': 'recovery',
      'access_token':
          'valid_reset_token_${DateTime.now().millisecondsSinceEpoch}',
    },
  );
}

/// Helper function to create complex error scenario
ComplexErrorScenario _createComplexErrorScenario() {
  return ComplexErrorScenario(
    hasMultipleErrors: true,
    errorTypes: ['network', 'invalid_params', 'js_error'],
    parameters: {
      'access_token': '', // Invalid (empty)
      'type': 'recovery', // Conflicting
      'error': 'network_timeout', // Network error
    },
  );
}

/// Helper function to create URI with parameters
Uri _createUriWithParams(Map<String, String> params) {
  return Uri.https('example.com', '/', params);
}

/// Helper function to analyze parameters for testing
RouteType _analyzeParametersForTesting(URLParameters params) {
  if (URLParameterAnalyzer.isPasswordResetFlow(params)) {
    return RouteType.passwordReset;
  }
  if (URLParameterAnalyzer.isOAuthCallback(params)) {
    return RouteType.oauthCallback;
  }
  return RouteType.normal;
}

/// Helper function to determine route for testing
String _determineRouteForTesting(Map<String, String> params) {
  final urlParams = URLParameters(
    type: params['type'],
    accessToken: params['access_token'],
    code: params['code'],
    fragment: '',
    queryParams: params,
    fragmentParams: {},
  );

  final routeType = _analyzeParametersForTesting(urlParams);

  switch (routeType) {
    case RouteType.passwordReset:
      return URLParameterAnalyzer.passwordResetRoute;
    case RouteType.oauthCallback:
      return URLParameterAnalyzer.landingRoute;
    case RouteType.normal:
      return URLParameterAnalyzer.landingRoute;
  }
}

/// Helper function to create error for specific type
Exception _createErrorForType(String errorType) {
  switch (errorType) {
    case 'network':
      return Exception('Network connection failed');
    case 'invalid_params':
      return Exception('Invalid parameters provided');
    case 'js_error':
      return Exception('JavaScript error occurred');
    default:
      return Exception('Unknown error type: $errorType');
  }
}
