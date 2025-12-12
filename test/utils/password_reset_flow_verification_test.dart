import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/utils/url_parameter_analyzer.dart';

void main() {
  group('Password Reset Flow Verification', () {
    test('password reset routing still works with enhanced logic', () {
      // Test various password reset URL formats
      final testCases = [
        // Standard password reset URL
        {
          'uri': Uri.parse(
            'https://example.com?type=recovery&access_token=valid_token_123456789',
          ),
          'expectedRoute': RouteType.passwordReset,
          'description': 'Standard password reset URL',
        },
        // Password reset URL with fragment parameters
        {
          'uri': Uri.parse(
            'https://example.com#type=recovery&access_token=valid_token_123456789',
          ),
          'expectedRoute': RouteType.passwordReset,
          'description': 'Password reset URL with fragment parameters',
        },
        // Password reset URL with mixed parameters
        {
          'uri': Uri.parse(
            'https://example.com?type=recovery#access_token=valid_token_123456789',
          ),
          'expectedRoute': RouteType.passwordReset,
          'description': 'Password reset URL with mixed parameters',
        },
      ];

      for (final testCase in testCases) {
        final uri = testCase['uri'] as Uri;
        final expectedRoute = testCase['expectedRoute'] as RouteType;
        final description = testCase['description'] as String;

        final params = URLParameters.fromUri(uri);

        // Verify password reset flow is detected
        expect(
          URLParameterAnalyzer.isPasswordResetFlow(params),
          isTrue,
          reason: '$description should be detected as password reset flow',
        );

        // Verify it's not classified as OAuth callback
        expect(
          URLParameterAnalyzer.isValidOAuthCallback(params),
          isFalse,
          reason: '$description should not be classified as OAuth callback',
        );

        // Verify route type determination
        final routeType = _analyzeParametersForUri(uri);
        expect(
          routeType,
          equals(expectedRoute),
          reason: '$description should result in password reset route',
        );
      }
    });

    test('priority handling when both OAuth and reset parameters are present', () {
      // Test URLs with both OAuth and password reset parameters
      final mixedParameterCases = [
        // Query parameters with both OAuth and type=recovery
        {
          'uri': Uri.parse(
            'https://example.com?type=recovery&access_token=token123&code=oauth_code456',
          ),
          'description': 'Mixed OAuth and password reset in query parameters',
        },
        // Fragment parameters with both OAuth and type=recovery
        {
          'uri': Uri.parse(
            'https://example.com#type=recovery&access_token=token123&code=oauth_code456',
          ),
          'description':
              'Mixed OAuth and password reset in fragment parameters',
        },
        // Mixed locations - type=recovery in query, OAuth in fragment
        {
          'uri': Uri.parse(
            'https://example.com?type=recovery#access_token=token123&code=oauth_code456',
          ),
          'description': 'type=recovery in query, OAuth in fragment',
        },
        // Mixed locations - OAuth in query, type=recovery in fragment
        {
          'uri': Uri.parse(
            'https://example.com?access_token=token123&code=oauth_code456#type=recovery',
          ),
          'description': 'OAuth in query, type=recovery in fragment',
        },
      ];

      for (final testCase in mixedParameterCases) {
        final uri = testCase['uri'] as Uri;
        final description = testCase['description'] as String;

        final params = URLParameters.fromUri(uri);

        // Verify password reset takes priority
        expect(
          URLParameterAnalyzer.isPasswordResetFlow(params),
          isTrue,
          reason: '$description should prioritize password reset flow',
        );

        // Verify it's not classified as OAuth callback when type=recovery is present
        expect(
          URLParameterAnalyzer.isValidOAuthCallback(params),
          isFalse,
          reason:
              '$description should not be classified as OAuth callback when type=recovery is present',
        );

        // Verify conflicting parameters are detected
        expect(
          URLParameterAnalyzer.hasConflictingParameters(params),
          isTrue,
          reason: '$description should detect conflicting parameters',
        );

        // Verify route type determination prioritizes password reset
        final routeType = _analyzeParametersForUri(uri);
        expect(
          routeType,
          equals(RouteType.passwordReset),
          reason:
              '$description should result in password reset route due to priority',
        );
      }
    });

    test('invalid reset tokens still route to reset page for error handling', () {
      // Test various invalid token scenarios
      final invalidTokenCases = [
        // Short token (< 10 characters)
        {
          'uri': Uri.parse(
            'https://example.com?type=recovery&access_token=short',
          ),
          'description': 'Short invalid token',
        },
        // Empty token
        {
          'uri': Uri.parse('https://example.com?type=recovery&access_token='),
          'description': 'Empty token',
        },
        // No token at all
        {
          'uri': Uri.parse('https://example.com?type=recovery'),
          'description': 'No token parameter',
        },
        // Malformed token
        {
          'uri': Uri.parse(
            'https://example.com?type=recovery&access_token=malformed<token>',
          ),
          'description': 'Malformed token with special characters',
        },
      ];

      for (final testCase in invalidTokenCases) {
        final uri = testCase['uri'] as Uri;
        final description = testCase['description'] as String;

        final params = URLParameters.fromUri(uri);

        // Verify password reset flow is still detected even with invalid tokens
        expect(
          URLParameterAnalyzer.isPasswordResetFlow(params),
          isTrue,
          reason:
              '$description should still be detected as password reset flow',
        );

        // Verify route type determination still results in password reset
        final routeType = _analyzeParametersForUri(uri);
        expect(
          routeType,
          equals(RouteType.passwordReset),
          reason:
              '$description should still route to password reset page for error handling',
        );

        // Verify token validation works correctly
        final hasValidToken = URLParameterAnalyzer.hasValidResetToken(params);
        if (params.accessToken != null && params.accessToken!.length >= 10) {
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
            reason: 'Invalid tokens should be detected as invalid',
          );
        }
      }
    });

    test('route determination fallback works correctly', () {
      // Test that the fallback mechanism works when errors occur
      try {
        final route = URLParameterAnalyzer.determineInitialRouteWithFallback();

        // Should return a valid route
        expect(
          route,
          isIn([
            URLParameterAnalyzer.landingRoute,
            URLParameterAnalyzer.passwordResetRoute,
          ]),
          reason: 'Fallback route determination should return valid route',
        );
      } catch (e) {
        fail('Fallback route determination should not throw exceptions: $e');
      }
    });
  });
}

/// Helper function to analyze parameters for a specific URI
RouteType _analyzeParametersForUri(Uri uri) {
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
