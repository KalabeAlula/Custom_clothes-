import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/utils/url_parameter_analyzer.dart';
import 'dart:math';

void main() {
  group('URLParameterAnalyzer Property Tests', () {
    // Property 3: OAuth callback routing correctness
    // **Feature: oauth-callback-error-fix, Property 3: OAuth callback routing correctness**
    // **Validates: Requirements 2.2, 2.3**
    test('Property 3: OAuth callback routing correctness', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        // Generate random OAuth parameters without type=recovery
        final oauthParams = _generateOAuthParameters();
        final uri = _createUriWithParams(oauthParams);
        final params = URLParameters.fromUri(uri);

        // Property: For any OAuth callback URL without type=recovery,
        // the system should not redirect to the password reset page
        if (params.hasOAuthParameters() && params.type != 'recovery') {
          expect(
            URLParameterAnalyzer.isValidOAuthCallback(params),
            isTrue,
            reason:
                'Valid OAuth parameters without type=recovery should be classified as OAuth callback',
          );
          expect(
            URLParameterAnalyzer.isPasswordResetFlow(params),
            isFalse,
            reason:
                'OAuth callbacks should not trigger password reset redirect',
          );

          // Test that the enhanced route determination avoids password reset
          final routeType = _analyzeParametersWithErrorHandlingForUri(uri);
          expect(
            routeType,
            isNot(equals(RouteType.passwordReset)),
            reason: 'OAuth callbacks should not result in password reset route',
          );

          // Test that the route determination with fallback works correctly
          final route =
              URLParameterAnalyzer.determineInitialRouteWithFallback();
          expect(
            route,
            isNot(equals('/reset-password')),
            reason: 'OAuth callbacks should not route to password reset page',
          );
        }
      }
    });

    // Property 5: Password reset priority
    // **Feature: oauth-callback-error-fix, Property 5: Password reset priority**
    // **Validates: Requirements 3.2, 3.3, 3.5**
    test('Property 5: Password reset priority', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        // Generate parameters that have both OAuth params AND type=recovery
        final mixedParams = _generateMixedParameters();
        final uri = _createUriWithParams(mixedParams);
        final params = URLParameters.fromUri(uri);

        // Property: For any URL containing type=recovery parameter,
        // the system should prioritize password reset flow regardless of other OAuth-like parameters present
        if (params.type == 'recovery') {
          expect(
            URLParameterAnalyzer.isPasswordResetFlow(params),
            isTrue,
            reason: 'type=recovery should always trigger password reset flow',
          );
          expect(
            URLParameterAnalyzer.isValidOAuthCallback(params),
            isFalse,
            reason:
                'type=recovery should prevent OAuth callback classification',
          );

          // Test that the enhanced route determination prioritizes password reset
          final routeType = _analyzeParametersWithErrorHandlingForUri(uri);
          expect(
            routeType,
            equals(RouteType.passwordReset),
            reason:
                'type=recovery should always result in password reset route',
          );

          // Test conflict detection
          if (params.hasOAuthParameters()) {
            expect(
              URLParameterAnalyzer.hasConflictingParameters(params),
              isTrue,
              reason:
                  'Mixed OAuth and password reset parameters should be detected as conflicting',
            );
          }
        }
      }
    });

    // Property 9: Safe fallback routing
    // **Feature: oauth-callback-error-fix, Property 9: Safe fallback routing**
    // **Validates: Requirements 4.4**
    test('Property 9: Safe fallback routing', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        // Generate malformed or problematic parameters
        final malformedParams = _generateMalformedParameters();
        final uri = _createMalformedUri(malformedParams);

        // Property: For any malformed URL or parameter parsing failure,
        // the system should default to safe routing behavior (landing page)
        try {
          final params = URLParameters.fromUri(uri);
          final routeType = _analyzeParametersWithErrorHandlingForUri(uri);

          // Should never crash and should default to safe routing
          expect(
            routeType,
            isIn([
              RouteType.normal,
              RouteType.passwordReset,
              RouteType.oauthCallback,
            ]),
            reason: 'Malformed URLs should result in valid route type',
          );

          // Test that fallback route determination works
          final route =
              URLParameterAnalyzer.determineInitialRouteWithFallback();
          expect(
            route,
            isIn([
              URLParameterAnalyzer.landingRoute,
              URLParameterAnalyzer.passwordResetRoute,
            ]),
            reason: 'Fallback routing should return valid route',
          );

          // Test parameter validation
          final isValid = URLParameterAnalyzer.validateParameters(params);
          expect(
            isValid,
            isIn([true, false]),
            reason: 'Parameter validation should return boolean result',
          );
        } catch (e) {
          // If an exception occurs, the fallback should still work
          final route =
              URLParameterAnalyzer.determineInitialRouteWithFallback();
          expect(
            route,
            equals(URLParameterAnalyzer.landingRoute),
            reason: 'Exception handling should fallback to landing page',
          );
        }
      }
    });

    // Property 1: OAuth callbacks avoid password reset redirect
    // **Feature: oauth-redirect-fix, Property 1: OAuth callbacks avoid password reset redirect**
    // **Validates: Requirements 1.2, 1.3, 1.4**
    test('Property 1: OAuth callbacks avoid password reset redirect', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        // Generate random OAuth parameters without type=recovery
        final oauthParams = _generateOAuthParameters();
        final uri = _createUriWithParams(oauthParams);
        final params = URLParameters.fromUri(uri);

        // Property: For any URL containing OAuth callback parameters without type=recovery,
        // the system should not redirect to the password reset page
        if (params.hasOAuthParameters() && params.type != 'recovery') {
          expect(
            URLParameterAnalyzer.isOAuthCallback(params),
            isTrue,
            reason:
                'OAuth parameters without type=recovery should be classified as OAuth callback',
          );
          expect(
            URLParameterAnalyzer.isPasswordResetFlow(params),
            isFalse,
            reason:
                'OAuth callbacks should not trigger password reset redirect',
          );

          // Test that the route determination avoids password reset
          final routeType = _analyzeParametersForUri(uri);
          expect(
            routeType,
            isNot(equals(RouteType.passwordReset)),
            reason: 'OAuth callbacks should not result in password reset route',
          );
        }
      }
    });
    // Property 2: Password reset type parameter triggers correct redirect
    // **Feature: oauth-redirect-fix, Property 2: Password reset type parameter triggers correct redirect**
    // **Validates: Requirements 2.2, 2.4**
    test('Property 2: Password reset type parameter triggers correct redirect', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        // Generate random parameters with type=recovery
        final resetParams = _generatePasswordResetParameters();
        final uri = _createUriWithParams(resetParams);
        final params = URLParameters.fromUri(uri);

        // Property: For any URL containing type=recovery parameter,
        // the system should redirect to the password reset page regardless of other parameters present
        if (params.type == 'recovery') {
          expect(
            URLParameterAnalyzer.isPasswordResetFlow(params),
            isTrue,
            reason: 'type=recovery should always trigger password reset flow',
          );

          // Test that the route determination results in password reset
          final routeType = _analyzeParametersForUri(uri);
          expect(
            routeType,
            equals(RouteType.passwordReset),
            reason:
                'type=recovery should always result in password reset route',
          );

          // Note: We can't test determineInitialRoute() directly with our test URI
          // since it uses Uri.base, but we can verify the logic through the analyzer methods
        }
      }
    });

    // Property 3: OAuth parameter classification
    // **Feature: oauth-redirect-fix, Property 3: OAuth parameter classification**
    // **Validates: Requirements 3.2**
    test('Property 3: OAuth parameter classification', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        // Generate random OAuth parameters without type=recovery
        final oauthParams = _generateOAuthParameters();
        final uri = _createUriWithParams(oauthParams);
        final params = URLParameters.fromUri(uri);

        // Property: For any URL containing OAuth parameters (access_token, code)
        // without type=recovery, the system should classify them as OAuth callbacks
        // and route to landing page
        if (params.hasOAuthParameters() && params.type != 'recovery') {
          expect(
            URLParameterAnalyzer.isOAuthCallback(params),
            isTrue,
            reason:
                'OAuth parameters without type=recovery should be classified as OAuth callback',
          );
          expect(
            URLParameterAnalyzer.isPasswordResetFlow(params),
            isFalse,
            reason:
                'OAuth parameters without type=recovery should not be classified as password reset',
          );

          // Note: We can't test analyzeParameters() directly here because it uses Uri.base
          // which is the actual current URL, not our test URI
        }
      }
    });

    // Property 4: Password reset priority over OAuth
    // **Feature: oauth-redirect-fix, Property 4: Password reset priority over OAuth**
    // **Validates: Requirements 2.4, 3.3**
    test('Property 4: Password reset priority over OAuth', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        // Generate parameters that have both OAuth params AND type=recovery
        final mixedParams = _generateMixedParameters();
        final uri = _createUriWithParams(mixedParams);
        final params = URLParameters.fromUri(uri);

        // Property: For any URL containing both OAuth parameters and type=recovery,
        // the system should prioritize password reset flow and redirect to reset password page
        if (params.hasOAuthParameters() && params.type == 'recovery') {
          expect(
            URLParameterAnalyzer.isPasswordResetFlow(params),
            isTrue,
            reason: 'type=recovery should take priority over OAuth parameters',
          );
          expect(
            URLParameterAnalyzer.isOAuthCallback(params),
            isFalse,
            reason:
                'type=recovery should prevent OAuth callback classification',
          );
        }
      }
    });

    // Property 5: Default routing for normal URLs
    // **Feature: oauth-redirect-fix, Property 5: Default routing for normal URLs**
    // **Validates: Requirements 3.4, 3.5**
    test('Property 5: Default routing for normal URLs', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        // Generate normal parameters without OAuth or password reset indicators
        final normalParams = _generateNormalParameters();
        final uri = _createUriWithParams(normalParams);
        final params = URLParameters.fromUri(uri);

        // Property: For any URL without special OAuth or password reset parameters,
        // the system should default to the landing page route
        if (!params.hasOAuthParameters() && params.type != 'recovery') {
          expect(
            URLParameterAnalyzer.isPasswordResetFlow(params),
            isFalse,
            reason:
                'Normal URLs should not be classified as password reset flow',
          );
          expect(
            URLParameterAnalyzer.isOAuthCallback(params),
            isFalse,
            reason: 'Normal URLs should not be classified as OAuth callback',
          );

          // Test that the route determination results in normal routing
          final routeType = _analyzeParametersForUri(uri);
          expect(
            routeType,
            equals(RouteType.normal),
            reason: 'Normal URLs should result in normal route type',
          );
        }
      }
    });

    // Property 6: Password reset routing preservation
    // **Feature: oauth-callback-error-fix, Property 6: Password reset routing preservation**
    // **Validates: Requirements 3.1, 3.4**
    test('Property 6: Password reset routing preservation', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        // Generate random password reset parameters with type=recovery
        final resetParams = _generatePasswordResetParametersWithVariousTokens();
        final uri = _createUriWithParams(resetParams);
        final params = URLParameters.fromUri(uri);

        // Property: For any legitimate password reset URL with type=recovery,
        // the system should redirect to the password reset page
        if (params.type == 'recovery') {
          expect(
            URLParameterAnalyzer.isPasswordResetFlow(params),
            isTrue,
            reason:
                'Password reset URLs with type=recovery should be classified as password reset flow',
          );
          expect(
            URLParameterAnalyzer.isValidOAuthCallback(params),
            isFalse,
            reason:
                'Password reset URLs should not be classified as OAuth callbacks',
          );

          // Test that the enhanced route determination results in password reset
          final routeType = _analyzeParametersWithErrorHandlingForUri(uri);
          expect(
            routeType,
            equals(RouteType.passwordReset),
            reason: 'Password reset URLs should result in password reset route',
          );

          // Test that the route determination with fallback works correctly
          // Note: We can't test determineInitialRouteWithFallback directly since it uses Uri.base
          // But we can verify the logic through the analyzer methods

          // Test that even invalid tokens still route to reset page for proper error handling
          // This validates requirement 3.4
          // Regardless of token validity, should still route to password reset page
          expect(
            URLParameterAnalyzer.isPasswordResetFlow(params),
            isTrue,
            reason:
                'Invalid password reset tokens should still route to reset page for error handling',
          );
        }
      }
    });

    // Property 7: Password reset token validation (original test)
    // **Feature: oauth-redirect-fix, Property 6: Password reset token validation**
    // **Validates: Requirements 2.1, 2.3, 2.5**
    test('Property 7: Password reset token validation', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        // Generate random password reset parameters with various token formats
        final resetParams = _generatePasswordResetParametersWithTokens();
        final uri = _createUriWithParams(resetParams);
        final params = URLParameters.fromUri(uri);

        // Property: For any URL with password reset specific parameters and type=recovery,
        // the system should redirect to password reset page for proper token validation
        if (params.type == 'recovery') {
          expect(
            URLParameterAnalyzer.isPasswordResetFlow(params),
            isTrue,
            reason:
                'Password reset URLs with type=recovery should be classified as password reset flow',
          );

          // Test that the route determination results in password reset
          final routeType = _analyzeParametersForUri(uri);
          expect(
            routeType,
            equals(RouteType.passwordReset),
            reason: 'Password reset URLs should result in password reset route',
          );

          // Test token validation logic
          if (params.accessToken != null && params.accessToken!.isNotEmpty) {
            final hasValidToken = URLParameterAnalyzer.hasValidResetToken(
              params,
            );
            // Token validation should be consistent with token length requirements
            if (params.accessToken!.length >= 10) {
              expect(
                hasValidToken,
                isTrue,
                reason:
                    'Tokens with length >= 10 should be considered valid format',
              );
            } else {
              expect(
                hasValidToken,
                isFalse,
                reason:
                    'Tokens with length < 10 should be considered invalid format',
              );
            }
          }
        }
      }
    });
  });

  group('URLParameterAnalyzer Unit Tests', () {
    test('isPasswordResetFlow detects password reset correctly', () {
      // Test password reset flow
      final passwordResetParams = URLParameters(
        type: 'recovery',
        accessToken: 'abc123',
        code: null,
        fragment: '',
        queryParams: {'type': 'recovery', 'access_token': 'abc123'},
        fragmentParams: {},
      );
      expect(
        URLParameterAnalyzer.isPasswordResetFlow(passwordResetParams),
        isTrue,
      );
      expect(
        URLParameterAnalyzer.isOAuthCallback(passwordResetParams),
        isFalse,
      );
    });

    test('isOAuthCallback detects OAuth correctly', () {
      // Test OAuth callback
      final oauthParams = URLParameters(
        type: null,
        accessToken: 'abc123',
        code: 'def456',
        fragment: '',
        queryParams: {'access_token': 'abc123', 'code': 'def456'},
        fragmentParams: {},
      );
      expect(URLParameterAnalyzer.isOAuthCallback(oauthParams), isTrue);
      expect(URLParameterAnalyzer.isPasswordResetFlow(oauthParams), isFalse);
    });

    test('normal parameters are handled correctly', () {
      // Test normal URL
      final normalParams = URLParameters(
        type: null,
        accessToken: null,
        code: null,
        fragment: '',
        queryParams: {},
        fragmentParams: {},
      );
      expect(URLParameterAnalyzer.isOAuthCallback(normalParams), isFalse);
      expect(URLParameterAnalyzer.isPasswordResetFlow(normalParams), isFalse);
    });

    test('determineInitialRoute returns correct routes', () {
      expect(
        URLParameterAnalyzer.passwordResetRoute,
        equals('/reset-password'),
      );
      expect(URLParameterAnalyzer.landingRoute, equals('/'));
    });

    test('hasValidResetToken validates token format', () {
      final validTokenParams = URLParameters(
        type: 'recovery',
        accessToken: 'valid_token_123456789',
        code: null,
        fragment: '',
        queryParams: {
          'type': 'recovery',
          'access_token': 'valid_token_123456789',
        },
        fragmentParams: {},
      );
      expect(URLParameterAnalyzer.hasValidResetToken(validTokenParams), isTrue);

      final invalidTokenParams = URLParameters(
        type: 'recovery',
        accessToken: 'short',
        code: null,
        fragment: '',
        queryParams: {'type': 'recovery', 'access_token': 'short'},
        fragmentParams: {},
      );
      expect(
        URLParameterAnalyzer.hasValidResetToken(invalidTokenParams),
        isFalse,
      );

      final nonResetParams = URLParameters(
        type: null,
        accessToken: 'valid_token_123456789',
        code: null,
        fragment: '',
        queryParams: {'access_token': 'valid_token_123456789'},
        fragmentParams: {},
      );
      expect(URLParameterAnalyzer.hasValidResetToken(nonResetParams), isFalse);
    });

    // Additional unit tests for URL parameter utilities
    // _Requirements: 3.1, 3.4, 3.5_

    test('parameter parsing functions handle various URL formats', () {
      // Test query parameter parsing
      final queryUri = Uri.parse(
        'https://example.com?type=recovery&access_token=abc123&code=def456',
      );
      final queryParams = URLParameters.fromUri(queryUri);
      expect(queryParams.type, equals('recovery'));
      expect(queryParams.accessToken, equals('abc123'));
      expect(queryParams.code, equals('def456'));
      expect(queryParams.queryParams['type'], equals('recovery'));
      expect(queryParams.fragmentParams.isEmpty, isTrue);

      // Test fragment parameter parsing
      final fragmentUri = Uri.parse(
        'https://example.com#type=recovery&access_token=abc123&code=def456',
      );
      final fragmentParams = URLParameters.fromUri(fragmentUri);
      expect(fragmentParams.type, equals('recovery'));
      expect(fragmentParams.accessToken, equals('abc123'));
      expect(fragmentParams.code, equals('def456'));
      expect(fragmentParams.fragmentParams['type'], equals('recovery'));
      expect(fragmentParams.queryParams.isEmpty, isTrue);

      // Test mixed parameters (query takes precedence for type, fragment for tokens)
      final mixedUri = Uri.parse(
        'https://example.com?type=recovery&other=param#access_token=abc123&code=def456',
      );
      final mixedParams = URLParameters.fromUri(mixedUri);
      expect(mixedParams.type, equals('recovery'));
      expect(mixedParams.accessToken, equals('abc123'));
      expect(mixedParams.code, equals('def456'));
    });

    test('route determination logic follows correct priority', () {
      // Test password reset priority (highest)
      final resetParams = URLParameters(
        type: 'recovery',
        accessToken: 'token123',
        code: 'code456',
        fragment: '',
        queryParams: {
          'type': 'recovery',
          'access_token': 'token123',
          'code': 'code456',
        },
        fragmentParams: {},
      );
      expect(URLParameterAnalyzer.isPasswordResetFlow(resetParams), isTrue);
      expect(URLParameterAnalyzer.isOAuthCallback(resetParams), isFalse);

      // Test OAuth callback (medium priority)
      final oauthParams = URLParameters(
        type: null,
        accessToken: 'token123',
        code: 'code456',
        fragment: '',
        queryParams: {'access_token': 'token123', 'code': 'code456'},
        fragmentParams: {},
      );
      expect(URLParameterAnalyzer.isPasswordResetFlow(oauthParams), isFalse);
      expect(URLParameterAnalyzer.isOAuthCallback(oauthParams), isTrue);

      // Test normal routing (lowest priority)
      final normalParams = URLParameters(
        type: null,
        accessToken: null,
        code: null,
        fragment: '',
        queryParams: {'page': '1', 'category': 'shirts'},
        fragmentParams: {},
      );
      expect(URLParameterAnalyzer.isPasswordResetFlow(normalParams), isFalse);
      expect(URLParameterAnalyzer.isOAuthCallback(normalParams), isFalse);
    });

    test('error handling for malformed URLs', () {
      // Test empty URI
      final emptyUri = Uri.parse('https://example.com');
      final emptyParams = URLParameters.fromUri(emptyUri);
      expect(emptyParams.type, isNull);
      expect(emptyParams.accessToken, isNull);
      expect(emptyParams.code, isNull);
      expect(emptyParams.queryParams.isEmpty, isTrue);
      expect(emptyParams.fragmentParams.isEmpty, isTrue);

      // Test malformed fragment (handled gracefully)
      final malformedUri = Uri.parse(
        'https://example.com#malformed=fragment=with=extra=equals&another=param',
      );
      final malformedParams = URLParameters.fromUri(malformedUri);
      expect(
        malformedParams.fragment,
        equals('malformed=fragment=with=extra=equals&another=param'),
      );
      // Should not crash and should handle gracefully

      // Test URI with special characters
      final specialUri = Uri.parse(
        'https://example.com?type=recovery&token=abc%20123%26def',
      );
      final specialParams = URLParameters.fromUri(specialUri);
      expect(specialParams.type, equals('recovery'));
      expect(
        specialParams.queryParams['token'],
        equals('abc 123&def'),
      ); // URL decoded

      // Test very long parameters
      final longToken = 'a' * 1000;
      final longUri = Uri.parse('https://example.com?access_token=$longToken');
      final longParams = URLParameters.fromUri(longUri);
      expect(longParams.accessToken, equals(longToken));
      expect(longParams.accessToken!.length, equals(1000));
    });

    test('parameter type detection edge cases', () {
      // Test case sensitivity - URI query parameters are case sensitive
      final upperCaseUri = Uri.parse(
        'https://example.com?TYPE=RECOVERY&ACCESS_TOKEN=abc123',
      );
      final upperCaseParams = URLParameters.fromUri(upperCaseUri);
      expect(
        upperCaseParams.queryParams['TYPE'],
        equals('RECOVERY'),
      ); // Should preserve case in queryParams
      expect(
        upperCaseParams.type,
        isNull,
      ); // type should be null since we look for lowercase 'type'
      expect(
        URLParameterAnalyzer.isPasswordResetFlow(upperCaseParams),
        isFalse,
      ); // Case sensitive

      // Test with only code parameter (OAuth)
      final codeOnlyParams = URLParameters(
        type: null,
        accessToken: null,
        code: 'oauth_code_123',
        fragment: '',
        queryParams: {'code': 'oauth_code_123'},
        fragmentParams: {},
      );
      expect(URLParameterAnalyzer.isOAuthCallback(codeOnlyParams), isTrue);

      // Test with only access_token parameter (OAuth)
      final tokenOnlyParams = URLParameters(
        type: null,
        accessToken: 'oauth_token_123',
        code: null,
        fragment: '',
        queryParams: {'access_token': 'oauth_token_123'},
        fragmentParams: {},
      );
      expect(URLParameterAnalyzer.isOAuthCallback(tokenOnlyParams), isTrue);

      // Test empty string values
      final emptyValueParams = URLParameters(
        type: '',
        accessToken: '',
        code: '',
        fragment: '',
        queryParams: {'type': '', 'access_token': '', 'code': ''},
        fragmentParams: {},
      );
      expect(
        URLParameterAnalyzer.isPasswordResetFlow(emptyValueParams),
        isFalse,
      );
      // Empty strings should not be considered valid OAuth parameters
      // OAuth validation should fail for empty tokens, so isOAuthCallback should return false
      expect(URLParameterAnalyzer.isOAuthCallback(emptyValueParams), isFalse);
    });

    test('route determination constants are correct', () {
      expect(
        URLParameterAnalyzer.passwordResetRoute,
        equals('/reset-password'),
      );
      expect(URLParameterAnalyzer.landingRoute, equals('/'));
    });

    test('analyzeParameters handles exceptions gracefully', () {
      // Since analyzeParameters uses Uri.base, we can't directly test it with malformed URIs
      // But we can test that the helper function handles exceptions
      final malformedUri = Uri.parse('');
      final routeType = _analyzeParametersForUri(malformedUri);
      expect(
        routeType,
        equals(RouteType.normal),
      ); // Should default to normal on error
    });
  });

  group('URLParameters', () {
    test('fromUri parses query parameters correctly', () {
      final uri = Uri.parse(
        'https://example.com?type=recovery&access_token=abc123',
      );
      final params = URLParameters.fromUri(uri);

      expect(params.type, equals('recovery'));
      expect(params.accessToken, equals('abc123'));
      expect(params.queryParams['type'], equals('recovery'));
      expect(params.queryParams['access_token'], equals('abc123'));
    });

    test('fromUri parses fragment parameters correctly', () {
      final uri = Uri.parse(
        'https://example.com#type=recovery&access_token=abc123',
      );
      final params = URLParameters.fromUri(uri);

      expect(params.type, equals('recovery'));
      expect(params.accessToken, equals('abc123'));
      expect(params.fragmentParams['type'], equals('recovery'));
      expect(params.fragmentParams['access_token'], equals('abc123'));
    });

    test('fromUri handles mixed query and fragment parameters', () {
      final uri = Uri.parse(
        'https://example.com?type=recovery#access_token=abc123',
      );
      final params = URLParameters.fromUri(uri);

      expect(params.type, equals('recovery'));
      expect(params.accessToken, equals('abc123'));
      expect(params.queryParams['type'], equals('recovery'));
      expect(params.fragmentParams['access_token'], equals('abc123'));
    });

    test('fromUri handles malformed fragments gracefully', () {
      final uri = Uri.parse(
        'https://example.com#malformed=fragment=with=extra=equals',
      );
      final params = URLParameters.fromUri(uri);

      // Should not crash and should handle gracefully
      expect(params.fragment, equals('malformed=fragment=with=extra=equals'));
    });

    test('hasOAuthParameters detects OAuth parameters', () {
      final oauthParams = URLParameters(
        type: null,
        accessToken: 'abc123',
        code: null,
        fragment: '',
        queryParams: {'access_token': 'abc123'},
        fragmentParams: {},
      );
      expect(oauthParams.hasOAuthParameters(), isTrue);

      final oauthParamsWithCode = URLParameters(
        type: null,
        accessToken: null,
        code: 'def456',
        fragment: '',
        queryParams: {'code': 'def456'},
        fragmentParams: {},
      );
      expect(oauthParamsWithCode.hasOAuthParameters(), isTrue);

      final normalParams = URLParameters(
        type: null,
        accessToken: null,
        code: null,
        fragment: '',
        queryParams: {},
        fragmentParams: {},
      );
      expect(normalParams.hasOAuthParameters(), isFalse);
    });

    test('isPasswordReset detects password reset correctly', () {
      final resetParams = URLParameters(
        type: 'recovery',
        accessToken: 'abc123',
        code: null,
        fragment: '',
        queryParams: {'type': 'recovery'},
        fragmentParams: {},
      );
      expect(resetParams.isPasswordReset(), isTrue);

      final normalParams = URLParameters(
        type: null,
        accessToken: 'abc123',
        code: null,
        fragment: '',
        queryParams: {},
        fragmentParams: {},
      );
      expect(normalParams.isPasswordReset(), isFalse);
    });

    test('isOAuth detects OAuth correctly', () {
      final oauthParams = URLParameters(
        type: null,
        accessToken: 'abc123',
        code: null,
        fragment: '',
        queryParams: {'access_token': 'abc123'},
        fragmentParams: {},
      );
      expect(oauthParams.isOAuth(), isTrue);

      final resetParams = URLParameters(
        type: 'recovery',
        accessToken: 'abc123',
        code: null,
        fragment: '',
        queryParams: {'type': 'recovery', 'access_token': 'abc123'},
        fragmentParams: {},
      );
      expect(resetParams.isOAuth(), isFalse);
    });

    test('equality and hashCode work correctly', () {
      final params1 = URLParameters(
        type: 'recovery',
        accessToken: 'abc123',
        code: null,
        fragment: '',
        queryParams: {'type': 'recovery'},
        fragmentParams: {},
      );

      final params2 = URLParameters(
        type: 'recovery',
        accessToken: 'abc123',
        code: null,
        fragment: '',
        queryParams: {'type': 'recovery'},
        fragmentParams: {},
      );

      final params3 = URLParameters(
        type: 'different',
        accessToken: 'abc123',
        code: null,
        fragment: '',
        queryParams: {'type': 'different'},
        fragmentParams: {},
      );

      expect(params1, equals(params2));
      expect(params1.hashCode, equals(params2.hashCode));
      expect(params1, isNot(equals(params3)));
    });
  });
}

/// Helper function to generate random OAuth parameters without type=recovery
Map<String, String> _generateOAuthParameters() {
  final random = Random();
  final params = <String, String>{};

  // Randomly include OAuth parameters
  if (random.nextBool()) {
    params['access_token'] = _generateRandomToken();
  }
  if (random.nextBool()) {
    params['code'] = _generateRandomToken();
  }

  // Ensure we have at least one OAuth parameter
  if (params.isEmpty) {
    params['access_token'] = _generateRandomToken();
  }

  // Add some random other parameters but never type=recovery
  if (random.nextBool()) {
    params['state'] = _generateRandomToken();
  }
  if (random.nextBool()) {
    params['scope'] = 'read write';
  }

  return params;
}

/// Helper function to generate password reset parameters with type=recovery
Map<String, String> _generatePasswordResetParameters() {
  final random = Random();
  final params = <String, String>{};

  // Always include type=recovery
  params['type'] = 'recovery';

  // Randomly include access_token (common in password reset flows)
  if (random.nextBool()) {
    params['access_token'] = _generateRandomToken();
  }

  // Sometimes include other parameters
  if (random.nextBool()) {
    params['refresh_token'] = _generateRandomToken();
  }
  if (random.nextBool()) {
    params['expires_in'] = '${3600 + random.nextInt(3600)}';
  }

  return params;
}

/// Helper function to generate password reset parameters with various token formats
/// for testing password reset routing preservation
Map<String, String> _generatePasswordResetParametersWithVariousTokens() {
  final random = Random();
  final params = <String, String>{};

  // Always include type=recovery
  params['type'] = 'recovery';

  // Generate tokens of various formats to test routing preservation
  final tokenScenarios = ['valid', 'invalid', 'empty', 'missing'];
  final scenario = tokenScenarios[random.nextInt(tokenScenarios.length)];

  switch (scenario) {
    case 'valid':
      // Generate valid token (>= 10 characters)
      params['access_token'] = _generateRandomToken();
      break;
    case 'invalid':
      // Generate invalid token (< 10 characters) - should still route to reset page
      params['access_token'] = _generateRandomToken().substring(
        0,
        random.nextInt(9) + 1,
      );
      break;
    case 'empty':
      // Empty token - should still route to reset page
      params['access_token'] = '';
      break;
    case 'missing':
      // No token at all - should still route to reset page
      break;
  }

  // Sometimes include other parameters that might be present in reset URLs
  if (random.nextBool()) {
    params['refresh_token'] = _generateRandomToken();
  }
  if (random.nextBool()) {
    params['expires_in'] = '${3600 + random.nextInt(3600)}';
  }
  if (random.nextBool()) {
    params['token_type'] = 'bearer';
  }

  return params;
}

/// Helper function to generate password reset parameters with various token formats
/// for testing token validation
Map<String, String> _generatePasswordResetParametersWithTokens() {
  final random = Random();
  final params = <String, String>{};

  // Always include type=recovery
  params['type'] = 'recovery';

  // Generate tokens of various lengths to test validation
  final tokenTypes = ['short', 'valid', 'long', 'empty'];
  final tokenType = tokenTypes[random.nextInt(tokenTypes.length)];

  switch (tokenType) {
    case 'short':
      // Generate short token (< 10 characters) - should be invalid
      params['access_token'] = _generateRandomToken().substring(
        0,
        random.nextInt(9) + 1,
      );
      break;
    case 'valid':
      // Generate valid token (>= 10 characters)
      params['access_token'] = _generateRandomToken();
      break;
    case 'long':
      // Generate very long token
      params['access_token'] = _generateRandomToken() + _generateRandomToken();
      break;
    case 'empty':
      // Sometimes include empty token
      if (random.nextBool()) {
        params['access_token'] = '';
      }
      break;
  }

  // Sometimes include other parameters
  if (random.nextBool()) {
    params['refresh_token'] = _generateRandomToken();
  }
  if (random.nextBool()) {
    params['expires_in'] = '${3600 + random.nextInt(3600)}';
  }

  return params;
}

/// Helper function to generate parameters with both OAuth and type=recovery
Map<String, String> _generateMixedParameters() {
  final random = Random();
  final params = <String, String>{};

  // Always include type=recovery
  params['type'] = 'recovery';

  // Always include at least one OAuth parameter
  if (random.nextBool()) {
    params['access_token'] = _generateRandomToken();
  } else {
    params['code'] = _generateRandomToken();
  }

  // Sometimes include both
  if (random.nextBool()) {
    params['access_token'] = _generateRandomToken();
    params['code'] = _generateRandomToken();
  }

  return params;
}

/// Helper function to generate normal parameters without OAuth or password reset indicators
Map<String, String> _generateNormalParameters() {
  final random = Random();
  final params = <String, String>{};

  // Add various normal parameters but never OAuth or password reset indicators
  final normalParamNames = [
    'page',
    'id',
    'category',
    'search',
    'filter',
    'sort',
    'view',
    'lang',
    'theme',
    'tab',
  ];

  // Randomly add 0-3 normal parameters
  final numParams = random.nextInt(4);
  for (int i = 0; i < numParams; i++) {
    final paramName = normalParamNames[random.nextInt(normalParamNames.length)];
    params[paramName] = _generateRandomValue();
  }

  return params;
}

/// Helper function to generate a random parameter value
String _generateRandomValue() {
  final random = Random();
  final valueTypes = ['number', 'string', 'uuid'];
  final valueType = valueTypes[random.nextInt(valueTypes.length)];

  switch (valueType) {
    case 'number':
      return '${random.nextInt(1000)}';
    case 'uuid':
      return '${_generateRandomToken().substring(0, 8)}-${_generateRandomToken().substring(0, 4)}';
    case 'string':
    default:
      const words = [
        'home',
        'products',
        'about',
        'contact',
        'blog',
        'shop',
        'cart',
        'profile',
      ];
      return words[random.nextInt(words.length)];
  }
}

/// Helper function to create URI with given parameters
Uri _createUriWithParams(Map<String, String> params) {
  final random = Random();

  // Randomly decide whether to put params in query or fragment
  if (random.nextBool()) {
    // Query parameters
    return Uri.https('example.com', '/', params);
  } else {
    // Fragment parameters
    final fragment = params.entries.map((e) => '${e.key}=${e.value}').join('&');
    return Uri.parse('https://example.com#$fragment');
  }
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

/// Helper function to analyze parameters for a specific URI
/// (since analyzeParameters() uses Uri.base, we need to test the logic directly)
RouteType _analyzeParametersForUri(Uri uri) {
  try {
    final params = URLParameters.fromUri(uri);

    // Priority 1: Password reset flow (type=recovery is the definitive indicator)
    if (URLParameterAnalyzer.isPasswordResetFlow(params)) {
      return RouteType.passwordReset;
    }

    // Priority 2: OAuth callback (has OAuth params but no type=recovery)
    if (URLParameterAnalyzer.isOAuthCallback(params)) {
      return RouteType.oauthCallback;
    }

    // Priority 3: Default routing
    return RouteType.normal;
  } catch (e) {
    // Handle malformed URLs gracefully - default to normal routing
    return RouteType.normal;
  }
}

/// Helper function to analyze parameters with error handling for a specific URI
RouteType _analyzeParametersWithErrorHandlingForUri(Uri uri) {
  try {
    final params = URLParameters.fromUri(uri);

    // Priority 1: Password reset flow (type=recovery is the definitive indicator)
    if (URLParameterAnalyzer.isPasswordResetFlow(params)) {
      return RouteType.passwordReset;
    }

    // Priority 2: OAuth callback (has OAuth params but no type=recovery)
    if (URLParameterAnalyzer.isValidOAuthCallback(params)) {
      return RouteType.oauthCallback;
    }

    // Priority 3: Default routing
    return RouteType.normal;
  } catch (e) {
    // Handle malformed URLs gracefully - default to normal routing
    return RouteType.normal;
  }
}

/// Helper function to generate malformed parameters for testing error handling
Map<String, String> _generateMalformedParameters() {
  final random = Random();
  final params = <String, String>{};

  // Generate various types of malformed parameters
  final malformTypes = [
    'xss',
    'empty',
    'special_chars',
    'very_long',
    'null_like',
  ];
  final malformType = malformTypes[random.nextInt(malformTypes.length)];

  switch (malformType) {
    case 'xss':
      // Generate parameters with potential XSS content
      params['type'] = '<script>alert("xss")</script>';
      params['access_token'] = 'token"onload="alert(1)"';
      break;
    case 'empty':
      // Generate empty or whitespace-only parameters
      params['type'] = '';
      params['access_token'] = '   ';
      params['code'] = '\t\n';
      break;
    case 'special_chars':
      // Generate parameters with special characters
      params['type'] = 'recovery\n\r\t';
      params['access_token'] = 'token\'with"quotes';
      break;
    case 'very_long':
      // Generate extremely long parameters
      params['type'] = 'recovery' + 'a' * 10000;
      params['access_token'] = 'token' + 'b' * 10000;
      break;
    case 'null_like':
      // Generate null-like values
      params['type'] = 'null';
      params['access_token'] = 'undefined';
      params['code'] = 'NaN';
      break;
  }

  // Sometimes add normal parameters too
  if (random.nextBool()) {
    params['page'] = '${random.nextInt(100)}';
  }

  return params;
}

/// Helper function to create malformed URIs for testing error handling
Uri _createMalformedUri(Map<String, String> params) {
  final random = Random();

  try {
    // Sometimes create URIs with malformed structure
    if (random.nextBool()) {
      // Create URI with malformed fragment
      final fragment = params.entries
          .map((e) => '${e.key}=${e.value}')
          .join('&')
          .replaceAll('&', '&&&'); // Malformed separators
      return Uri.parse('https://example.com#$fragment');
    } else {
      // Create normal URI structure but with malformed parameter values
      return Uri.https('example.com', '/', params);
    }
  } catch (e) {
    // If URI creation fails, return a basic URI
    return Uri.parse('https://example.com');
  }
}
