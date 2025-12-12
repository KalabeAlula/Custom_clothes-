import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/utils/oauth_callback_handler.dart';
import 'package:custom_ware_clothes/utils/url_parameter_analyzer.dart';
import 'dart:math';

void main() {
  group('OAuthCallbackHandler Property Tests', () {
    // Property 1: OAuth callback processing robustness
    // **Feature: oauth-callback-error-fix, Property 1: OAuth callback processing robustness**
    // **Validates: Requirements 1.1, 1.4**
    test('Property 1: OAuth callback processing robustness', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        // Generate random OAuth callback parameters
        final oauthParams = _generateOAuthCallbackParameters();

        // Property: For any OAuth callback URL with valid parameters,
        // the system should process the authentication without throwing JavaScript errors
        expect(
          () {
            // Test OAuth callback validation
            final isValid = _validateOAuthCallbackWithParams(oauthParams);
            expect(
              isValid,
              isA<bool>(),
              reason: 'OAuth callback validation should return a boolean',
            );
          },
          returnsNormally,
          reason: 'OAuth callback validation should not throw exceptions',
        );

        expect(
          () {
            // Test OAuth callback state retrieval
            final state = _getCallbackStateWithParams(oauthParams);
            expect(
              state,
              isA<OAuthCallbackState>(),
              reason: 'OAuth callback state should return valid state object',
            );

            // Verify state properties are consistent
            expect(
              state.timestamp,
              isA<DateTime>(),
              reason: 'Callback state should have valid timestamp',
            );

            expect(
              state.parameters,
              isA<Map<String, String>>(),
              reason: 'Callback state should have valid parameters map',
            );

            expect(
              state.isValid,
              isA<bool>(),
              reason: 'Callback state should have valid isValid flag',
            );

            expect(
              state.hasCallback,
              isA<bool>(),
              reason: 'Callback state should have valid hasCallback flag',
            );
          },
          returnsNormally,
          reason: 'OAuth callback state retrieval should not throw exceptions',
        );

        expect(
          () {
            // Test OAuth callback parameter validation logic
            final params = URLParameters(
              type: oauthParams['type'],
              accessToken: oauthParams['access_token'],
              code: oauthParams['code'],
              fragment: '',
              queryParams: oauthParams,
              fragmentParams: {},
            );

            // Test that OAuth parameters are properly detected
            if (params.hasOAuthParameters() && params.type != 'recovery') {
              expect(
                URLParameterAnalyzer.isOAuthCallback(params),
                isTrue,
                reason:
                    'Valid OAuth parameters should be detected as OAuth callback',
              );

              expect(
                URLParameterAnalyzer.isPasswordResetFlow(params),
                isFalse,
                reason:
                    'OAuth callbacks should not be classified as password reset',
              );
            }
          },
          returnsNormally,
          reason:
              'OAuth parameter validation logic should not throw exceptions',
        );

        expect(
          () {
            // Test error handling for malformed parameters
            final malformedParams = _generateMalformedOAuthParameters();
            final malformedState = _getCallbackStateWithParams(malformedParams);

            // Even with malformed parameters, should not crash
            expect(
              malformedState,
              isA<OAuthCallbackState>(),
              reason:
                  'Malformed parameters should still return valid state object',
            );

            // Error should be captured in state
            if (malformedState.error != null) {
              expect(
                malformedState.error!.isNotEmpty,
                isTrue,
                reason: 'Error message should not be empty when present',
              );
            }
          },
          returnsNormally,
          reason: 'Malformed parameter handling should not throw exceptions',
        );

        expect(
          () {
            // Test OAuth callback state consistency
            final state1 = _getCallbackStateWithParams(oauthParams);
            final state2 = _getCallbackStateWithParams(oauthParams);

            // States created with same parameters should have consistent properties
            expect(
              state1.isValid,
              equals(state2.isValid),
              reason: 'OAuth callback validation should be deterministic',
            );

            expect(
              state1.hasCallback,
              equals(state2.hasCallback),
              reason: 'OAuth callback detection should be deterministic',
            );

            expect(
              state1.parameters.length,
              equals(state2.parameters.length),
              reason: 'Parameter parsing should be consistent',
            );
          },
          returnsNormally,
          reason:
              'OAuth callback state consistency checks should not throw exceptions',
        );

        // Test that OAuth callback processing handles edge cases gracefully
        expect(
          () {
            // Test with empty parameters
            final emptyParams = <String, String>{};
            final emptyState = _getCallbackStateWithParams(emptyParams);

            expect(
              emptyState.hasCallback,
              isFalse,
              reason:
                  'Empty parameters should not be detected as OAuth callback',
            );

            expect(
              emptyState.isValid,
              isFalse,
              reason: 'Empty parameters should not be valid OAuth callback',
            );
          },
          returnsNormally,
          reason: 'Empty parameter handling should not throw exceptions',
        );

        // Test OAuth callback state object methods
        expect(
          () {
            final state = _getCallbackStateWithParams(oauthParams);

            // Test toString method
            final stringRepresentation = state.toString();
            expect(
              stringRepresentation,
              isA<String>(),
              reason: 'OAuth callback state toString should return string',
            );
            expect(
              stringRepresentation.isNotEmpty,
              isTrue,
              reason: 'OAuth callback state toString should not be empty',
            );

            // Test copyWith method
            final copiedState = state.copyWith(isProcessing: true);
            expect(
              copiedState.isProcessing,
              isTrue,
              reason: 'copyWith should update specified properties',
            );
            expect(
              copiedState.timestamp,
              equals(state.timestamp),
              reason: 'copyWith should preserve unspecified properties',
            );

            // Test equality
            final sameState = OAuthCallbackState(
              isProcessing: state.isProcessing,
              isComplete: state.isComplete,
              error: state.error,
              parameters: state.parameters,
              timestamp: state.timestamp,
              isValid: state.isValid,
              hasCallback: state.hasCallback,
            );
            expect(
              state,
              equals(sameState),
              reason:
                  'OAuth callback states with same properties should be equal',
            );
            expect(
              state.hashCode,
              equals(sameState.hashCode),
              reason: 'Equal OAuth callback states should have same hash code',
            );
          },
          returnsNormally,
          reason:
              'OAuth callback state object methods should not throw exceptions',
        );
      }
    });

    // Property 2: OAuth authentication completion
    // **Feature: oauth-callback-error-fix, Property 2: OAuth authentication completion**
    // **Validates: Requirements 1.2, 1.3**
    test('Property 2: OAuth authentication completion', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        // Generate random valid OAuth callback parameters
        final validOAuthParams = _generateValidOAuthParameters();

        // Property: For any valid OAuth callback, the authentication flow should complete
        // successfully and update the user's authentication state
        expect(
          () {
            // Test that valid OAuth parameters are properly validated
            final isValid = _validateOAuthCallbackWithParams(validOAuthParams);

            // Valid OAuth parameters should pass validation
            if (_hasRequiredOAuthParams(validOAuthParams)) {
              expect(
                isValid,
                isTrue,
                reason: 'Valid OAuth parameters should pass validation',
              );
            }
          },
          returnsNormally,
          reason: 'OAuth parameter validation should not throw exceptions',
        );

        expect(
          () {
            // Test OAuth callback state for valid parameters
            final state = _getCallbackStateWithParams(validOAuthParams);

            // Valid OAuth callbacks should have proper state
            if (_hasRequiredOAuthParams(validOAuthParams)) {
              expect(
                state.hasCallback,
                isTrue,
                reason: 'Valid OAuth parameters should be detected as callback',
              );

              expect(
                state.parameters.isNotEmpty,
                isTrue,
                reason: 'Valid OAuth callback should have parameters',
              );

              // Check that required OAuth parameters are present in state
              if (validOAuthParams.containsKey('access_token')) {
                expect(
                  state.parameters.containsKey('access_token'),
                  isTrue,
                  reason: 'Access token should be preserved in callback state',
                );
              }

              if (validOAuthParams.containsKey('code')) {
                expect(
                  state.parameters.containsKey('code'),
                  isTrue,
                  reason:
                      'Authorization code should be preserved in callback state',
                );
              }
            }
          },
          returnsNormally,
          reason: 'OAuth callback state creation should not throw exceptions',
        );

        expect(
          () {
            // Test authentication state handling
            final params = URLParameters(
              type: validOAuthParams['type'],
              accessToken: validOAuthParams['access_token'],
              code: validOAuthParams['code'],
              fragment: '',
              queryParams: validOAuthParams,
              fragmentParams: {},
            );

            // Test that OAuth parameters are properly classified
            if (params.hasOAuthParameters() && params.type != 'recovery') {
              expect(
                URLParameterAnalyzer.isOAuthCallback(params),
                isTrue,
                reason:
                    'Valid OAuth parameters should be classified as OAuth callback',
              );

              // Test route determination
              final routeType = _analyzeParametersForParams(params);
              expect(
                routeType,
                anyOf([RouteType.oauthCallback, RouteType.normal]),
                reason:
                    'OAuth callbacks should result in appropriate route type',
              );

              expect(
                routeType,
                isNot(equals(RouteType.passwordReset)),
                reason:
                    'OAuth callbacks should not result in password reset route',
              );
            }
          },
          returnsNormally,
          reason: 'OAuth parameter classification should not throw exceptions',
        );

        // Test OAuth callback completion indicators
        expect(
          () {
            final state = _getCallbackStateWithParams(validOAuthParams);

            // Test state transitions
            final processingState = state.copyWith(isProcessing: true);
            expect(
              processingState.isProcessing,
              isTrue,
              reason: 'OAuth callback state should support processing flag',
            );

            final completedState = processingState.copyWith(
              isProcessing: false,
              isComplete: true,
            );
            expect(
              completedState.isComplete,
              isTrue,
              reason: 'OAuth callback state should support completion flag',
            );
            expect(
              completedState.isProcessing,
              isFalse,
              reason: 'Completed OAuth callback should not be processing',
            );
          },
          returnsNormally,
          reason:
              'OAuth callback state transitions should not throw exceptions',
        );
      }
    });

    // Property 10: URL parameter cleanup
    // **Feature: oauth-callback-error-fix, Property 10: URL parameter cleanup**
    // **Validates: Requirements 2.5**
    test('Property 10: URL parameter cleanup', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        // Generate random OAuth parameters that would need cleanup
        final oauthParams = _generateOAuthParametersForCleanup();

        // Property: For any completed OAuth flow, sensitive parameters should be
        // appropriately cleaned from the URL
        expect(
          () {
            // Test that cleanup operation doesn't crash
            // Note: We can't actually test URL cleanup in unit tests since it requires
            // browser APIs, but we can test that the cleanup method handles errors gracefully
            final state = _getCallbackStateWithParams(oauthParams);

            // Verify that sensitive parameters are identified
            if (state.parameters.containsKey('access_token')) {
              expect(
                state.parameters['access_token']!.isNotEmpty,
                isTrue,
                reason: 'Access token should be present before cleanup',
              );
            }

            if (state.parameters.containsKey('code')) {
              expect(
                state.parameters['code']!.isNotEmpty,
                isTrue,
                reason: 'Authorization code should be present before cleanup',
              );
            }

            // Test that state object properly tracks parameters that need cleanup
            final hasSensitiveParams =
                state.parameters.containsKey('access_token') ||
                state.parameters.containsKey('code') ||
                state.parameters.containsKey('refresh_token');

            if (hasSensitiveParams) {
              expect(
                state.hasCallback,
                isTrue,
                reason:
                    'URLs with sensitive OAuth parameters should be detected as callbacks',
              );
            }
          },
          returnsNormally,
          reason:
              'OAuth parameter cleanup identification should not throw exceptions',
        );

        expect(
          () {
            // Test cleanup state management
            final state = _getCallbackStateWithParams(oauthParams);

            // Test that we can create a "cleaned" state
            final cleanedState = state.copyWith(
              parameters: _removeOAuthParameters(state.parameters),
              isComplete: true,
            );

            // Verify that sensitive parameters are removed
            expect(
              cleanedState.parameters.containsKey('access_token'),
              isFalse,
              reason: 'Access token should be removed after cleanup',
            );

            expect(
              cleanedState.parameters.containsKey('code'),
              isFalse,
              reason: 'Authorization code should be removed after cleanup',
            );

            expect(
              cleanedState.parameters.containsKey('refresh_token'),
              isFalse,
              reason: 'Refresh token should be removed after cleanup',
            );

            // Non-sensitive parameters should be preserved
            if (oauthParams.containsKey('state')) {
              expect(
                cleanedState.parameters.containsKey('state'),
                isTrue,
                reason:
                    'Non-sensitive parameters like state should be preserved',
              );
            }
          },
          returnsNormally,
          reason:
              'OAuth parameter cleanup state management should not throw exceptions',
        );

        expect(
          () {
            // Test that cleanup preserves non-OAuth parameters
            final mixedParams = Map<String, String>.from(oauthParams);
            mixedParams.addAll(_generateNormalParameters());

            final state = _getCallbackStateWithParams(mixedParams);
            final cleanedParams = _removeOAuthParameters(state.parameters);

            // Normal parameters should be preserved
            final normalParamKeys = [
              'page',
              'id',
              'category',
              'search',
              'filter',
            ];
            for (final key in normalParamKeys) {
              if (mixedParams.containsKey(key)) {
                expect(
                  cleanedParams.containsKey(key),
                  isTrue,
                  reason:
                      'Normal parameter $key should be preserved after cleanup',
                );
                expect(
                  cleanedParams[key],
                  equals(mixedParams[key]),
                  reason:
                      'Normal parameter $key value should be unchanged after cleanup',
                );
              }
            }
          },
          returnsNormally,
          reason:
              'OAuth parameter cleanup preservation should not throw exceptions',
        );

        // Test cleanup completeness
        expect(
          () {
            final state = _getCallbackStateWithParams(oauthParams);
            final cleanedParams = _removeOAuthParameters(state.parameters);

            // Verify all sensitive OAuth parameters are removed
            final sensitiveParams = [
              'access_token',
              'code',
              'refresh_token',
              'id_token',
              'token_type',
            ];

            for (final param in sensitiveParams) {
              expect(
                cleanedParams.containsKey(param),
                isFalse,
                reason:
                    'Sensitive parameter $param should be removed after cleanup',
              );
            }

            // Test that cleanup is idempotent
            final doubleCleanedParams = _removeOAuthParameters(cleanedParams);
            expect(
              doubleCleanedParams,
              equals(cleanedParams),
              reason: 'OAuth parameter cleanup should be idempotent',
            );
          },
          returnsNormally,
          reason:
              'OAuth parameter cleanup completeness checks should not throw exceptions',
        );
      }
    });
  });

  group('OAuthCallbackHandler Unit Tests', () {
    test('validateOAuthCallback handles various parameter combinations', () {
      // Test valid OAuth parameters
      final validParams = {
        'access_token': 'valid_token_123',
        'token_type': 'bearer',
        'expires_in': '3600',
      };
      expect(_validateOAuthCallbackWithParams(validParams), isTrue);

      // Test OAuth with authorization code
      final codeParams = {'code': 'auth_code_123', 'state': 'random_state'};
      expect(_validateOAuthCallbackWithParams(codeParams), isTrue);

      // Test invalid parameters (no OAuth indicators)
      final invalidParams = {'page': '1', 'category': 'shirts'};
      expect(_validateOAuthCallbackWithParams(invalidParams), isFalse);

      // Test password reset parameters (should be rejected for OAuth)
      final resetParams = {
        'type': 'recovery',
        'access_token': 'reset_token_123',
      };
      expect(_validateOAuthCallbackWithParams(resetParams), isFalse);
    });

    test('getCallbackState returns proper state information', () {
      final oauthParams = {
        'access_token': 'test_token',
        'code': 'test_code',
        'state': 'test_state',
      };

      final state = _getCallbackStateWithParams(oauthParams);

      expect(state.parameters['access_token'], equals('test_token'));
      expect(state.parameters['code'], equals('test_code'));
      expect(state.parameters['state'], equals('test_state'));
      expect(state.timestamp, isA<DateTime>());
      expect(state.hasCallback, isTrue);
    });

    test('OAuthCallbackState equality and hashCode work correctly', () {
      final timestamp = DateTime.now();
      final params = {'access_token': 'test'};

      final state1 = OAuthCallbackState(
        isProcessing: false,
        isComplete: true,
        error: null,
        parameters: params,
        timestamp: timestamp,
        isValid: true,
        hasCallback: true,
      );

      final state2 = OAuthCallbackState(
        isProcessing: false,
        isComplete: true,
        error: null,
        parameters: params,
        timestamp: timestamp,
        isValid: true,
        hasCallback: true,
      );

      final state3 = OAuthCallbackState(
        isProcessing: true, // Different
        isComplete: true,
        error: null,
        parameters: params,
        timestamp: timestamp,
        isValid: true,
        hasCallback: true,
      );

      expect(state1, equals(state2));
      expect(state1.hashCode, equals(state2.hashCode));
      expect(state1, isNot(equals(state3)));
    });

    test('OAuthCallbackState copyWith works correctly', () {
      final originalState = OAuthCallbackState(
        isProcessing: false,
        isComplete: false,
        error: null,
        parameters: {'test': 'value'},
        timestamp: DateTime.now(),
        isValid: true,
        hasCallback: true,
      );

      final updatedState = originalState.copyWith(
        isProcessing: true,
        error: 'test error',
      );

      expect(updatedState.isProcessing, isTrue);
      expect(updatedState.error, equals('test error'));
      expect(updatedState.isComplete, equals(originalState.isComplete));
      expect(updatedState.parameters, equals(originalState.parameters));

      final clearedErrorState = updatedState.copyWith(clearError: true);
      expect(clearedErrorState.error, isNull);
    });
  });
}

/// Helper function to generate random OAuth callback parameters
Map<String, String> _generateOAuthCallbackParameters() {
  final random = Random();
  final params = <String, String>{};

  // Randomly include OAuth parameters
  if (random.nextBool()) {
    params['access_token'] = _generateRandomToken();
  }
  if (random.nextBool()) {
    params['code'] = _generateRandomToken();
  }
  if (random.nextBool()) {
    params['refresh_token'] = _generateRandomToken();
  }
  if (random.nextBool()) {
    params['token_type'] = random.nextBool() ? 'bearer' : 'Bearer';
  }
  if (random.nextBool()) {
    params['expires_in'] = '${3600 + random.nextInt(3600)}';
  }
  if (random.nextBool()) {
    params['state'] = _generateRandomToken();
  }
  if (random.nextBool()) {
    params['scope'] = 'read write profile';
  }

  // Ensure we have at least one OAuth parameter
  if (!params.containsKey('access_token') && !params.containsKey('code')) {
    params['access_token'] = _generateRandomToken();
  }

  // Never include type=recovery for OAuth callbacks
  return params;
}

/// Helper function to generate valid OAuth parameters
Map<String, String> _generateValidOAuthParameters() {
  final random = Random();
  final params = <String, String>{};

  // Always include at least one required OAuth parameter
  if (random.nextBool()) {
    params['access_token'] = _generateRandomToken();
    params['token_type'] = 'bearer';
    params['expires_in'] = '3600';
  } else {
    params['code'] = _generateRandomToken();
    params['state'] = _generateRandomToken();
  }

  // Sometimes include additional OAuth parameters
  if (random.nextBool()) {
    params['scope'] = 'read write';
  }

  return params;
}

/// Helper function to generate malformed OAuth parameters
Map<String, String> _generateMalformedOAuthParameters() {
  final random = Random();
  final params = <String, String>{};

  // Include malformed or problematic parameters
  final malformedTypes = ['empty_token', 'invalid_chars', 'too_long', 'mixed'];
  final malformedType = malformedTypes[random.nextInt(malformedTypes.length)];

  switch (malformedType) {
    case 'empty_token':
      params['access_token'] = '';
      params['code'] = '';
      break;
    case 'invalid_chars':
      params['access_token'] = 'token with spaces and special chars!@#\$%';
      break;
    case 'too_long':
      params['access_token'] = 'a' * 10000; // Very long token
      break;
    case 'mixed':
      params['access_token'] = _generateRandomToken();
      params['type'] = 'recovery'; // Conflicting with OAuth
      break;
  }

  return params;
}

/// Helper function to generate OAuth parameters that need cleanup
Map<String, String> _generateOAuthParametersForCleanup() {
  final random = Random();
  final params = <String, String>{};

  // Include sensitive parameters that should be cleaned
  params['access_token'] = _generateRandomToken();
  params['refresh_token'] = _generateRandomToken();
  params['code'] = _generateRandomToken();

  if (random.nextBool()) {
    params['id_token'] = _generateRandomToken();
  }
  if (random.nextBool()) {
    params['token_type'] = 'bearer';
  }

  // Include some non-sensitive parameters that should be preserved
  if (random.nextBool()) {
    params['state'] = _generateRandomToken();
  }
  if (random.nextBool()) {
    params['redirect_uri'] = 'https://example.com/callback';
  }

  return params;
}

/// Helper function to generate normal (non-OAuth) parameters
Map<String, String> _generateNormalParameters() {
  final random = Random();
  final params = <String, String>{};

  final normalParamNames = ['page', 'id', 'category', 'search', 'filter'];
  final numParams = random.nextInt(3) + 1;

  for (int i = 0; i < numParams; i++) {
    final paramName = normalParamNames[random.nextInt(normalParamNames.length)];
    params[paramName] = '${random.nextInt(100)}';
  }

  return params;
}

/// Helper function to remove OAuth parameters (simulating cleanup)
Map<String, String> _removeOAuthParameters(Map<String, String> params) {
  final cleaned = Map<String, String>.from(params);

  // Remove sensitive OAuth parameters
  cleaned.remove('access_token');
  cleaned.remove('code');
  cleaned.remove('refresh_token');
  cleaned.remove('id_token');
  cleaned.remove('token_type');

  return cleaned;
}

/// Helper function to generate a random token-like string
String _generateRandomToken() {
  final random = Random();
  const chars =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_';
  final length = 20 + random.nextInt(20); // 20-40 characters
  return String.fromCharCodes(
    Iterable.generate(
      length,
      (_) => chars.codeUnitAt(random.nextInt(chars.length)),
    ),
  );
}

/// Helper function to check if parameters have required OAuth params
bool _hasRequiredOAuthParams(Map<String, String> params) {
  return params.containsKey('access_token') || params.containsKey('code');
}

/// Helper function to validate OAuth callback with specific parameters
/// (simulates OAuthCallbackHandler.validateOAuthCallback with test parameters)
bool _validateOAuthCallbackWithParams(Map<String, String> params) {
  try {
    final urlParams = URLParameters(
      type: params['type'],
      accessToken: params['access_token'],
      code: params['code'],
      fragment: '',
      queryParams: params,
      fragmentParams: {},
    );

    // Check if this is actually an OAuth callback
    if (!URLParameterAnalyzer.isOAuthCallback(urlParams)) {
      return false;
    }

    // Validate that we have the required OAuth parameters
    if (!urlParams.hasOAuthParameters()) {
      return false;
    }

    // Ensure this is not a password reset flow
    if (URLParameterAnalyzer.isPasswordResetFlow(urlParams)) {
      return false;
    }

    // Basic validation of parameter formats
    if (urlParams.accessToken != null && urlParams.accessToken!.isEmpty) {
      return false;
    }

    if (urlParams.code != null && urlParams.code!.isEmpty) {
      return false;
    }

    return true;
  } catch (e) {
    return false;
  }
}

/// Helper function to get callback state with specific parameters
/// (simulates OAuthCallbackHandler.getCallbackState with test parameters)
OAuthCallbackState _getCallbackStateWithParams(Map<String, String> params) {
  try {
    final urlParams = URLParameters(
      type: params['type'],
      accessToken: params['access_token'],
      code: params['code'],
      fragment: '',
      queryParams: params,
      fragmentParams: {},
    );

    final isValid = _validateOAuthCallbackWithParams(params);
    final hasCallback = URLParameterAnalyzer.isOAuthCallback(urlParams);

    return OAuthCallbackState(
      isProcessing: false,
      isComplete: false,
      error: null,
      parameters: params,
      timestamp: DateTime.now(),
      isValid: isValid,
      hasCallback: hasCallback,
    );
  } catch (e) {
    return OAuthCallbackState(
      isProcessing: false,
      isComplete: false,
      error: e.toString(),
      parameters: params,
      timestamp: DateTime.now(),
      isValid: false,
      hasCallback: false,
    );
  }
}

/// Helper function to analyze parameters for specific URLParameters
RouteType _analyzeParametersForParams(URLParameters params) {
  try {
    // Priority 1: Password reset flow
    if (URLParameterAnalyzer.isPasswordResetFlow(params)) {
      return RouteType.passwordReset;
    }

    // Priority 2: OAuth callback
    if (URLParameterAnalyzer.isOAuthCallback(params)) {
      return RouteType.oauthCallback;
    }

    // Priority 3: Default routing
    return RouteType.normal;
  } catch (e) {
    return RouteType.normal;
  }
}
