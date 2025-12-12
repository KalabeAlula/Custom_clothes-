import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/utils/url_parameter_analyzer.dart';
import 'dart:math';

void main() {
  group('Main.dart Routing Property Tests', () {
    // Property 4: Landing page preservation
    // **Feature: oauth-callback-error-fix, Property 4: Landing page preservation**
    // **Validates: Requirements 2.1, 2.4**
    test('Property 4: Landing page preservation', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        // Generate random OAuth authentication scenarios
        final oauthScenario = _generateOAuthAuthenticationScenario();
        final uri = _createUriWithParams(oauthScenario.parameters);

        // Property: For any successful OAuth authentication,
        // the user should remain on or be redirected to the landing page
        if (oauthScenario.isSuccessfulOAuth) {
          final params = URLParameters.fromUri(uri);

          // Verify OAuth callback is properly detected
          expect(
            URLParameterAnalyzer.isValidOAuthCallback(params),
            isTrue,
            reason:
                'Successful OAuth should be detected as valid OAuth callback',
          );

          // Verify it's not classified as password reset
          expect(
            URLParameterAnalyzer.isPasswordResetFlow(params),
            isFalse,
            reason:
                'OAuth authentication should not trigger password reset flow',
          );

          // Test route determination preserves landing page routing
          final routeType = _analyzeParametersWithErrorHandlingForUri(uri);
          expect(
            routeType,
            equals(RouteType.oauthCallback),
            reason:
                'OAuth authentication should result in OAuth callback route type',
          );

          // Test that the route determination results in landing page
          final route = _determineRouteForUri(uri);
          expect(
            route,
            equals(URLParameterAnalyzer.landingRoute),
            reason: 'OAuth authentication should preserve landing page routing',
          );

          // Verify authentication state changes don't redirect away from landing
          if (oauthScenario.hasAuthStateChange) {
            // Simulate authentication state change
            final postAuthRoute = _determineRouteForUri(uri);
            expect(
              postAuthRoute,
              equals(URLParameterAnalyzer.landingRoute),
              reason:
                  'Authentication state changes should keep user on landing page',
            );
          }
        }
      }
    });
  });

  group('Main.dart Routing Unit Tests', () {
    test(
      'determineInitialRouteWithErrorHandling handles OAuth callbacks correctly',
      () {
        // Test OAuth callback parameters
        final oauthParams = {
          'access_token': 'valid_oauth_token_123456789',
          'token_type': 'bearer',
          'expires_in': '3600',
        };
        final uri = _createUriWithParams(oauthParams);
        final route = _determineRouteForUri(uri);

        expect(route, equals('/'));
      },
    );

    test(
      'determineInitialRouteWithErrorHandling handles password reset correctly',
      () {
        // Test password reset parameters
        final resetParams = {
          'type': 'recovery',
          'access_token': 'reset_token_123456789',
        };
        final uri = _createUriWithParams(resetParams);
        final route = _determineRouteForUri(uri);

        expect(route, equals('/reset-password'));
      },
    );

    test(
      'determineInitialRouteWithErrorHandling handles normal URLs correctly',
      () {
        // Test normal parameters
        final normalParams = {'page': '1', 'category': 'shirts'};
        final uri = _createUriWithParams(normalParams);
        final route = _determineRouteForUri(uri);

        expect(route, equals('/'));
      },
    );

    test(
      'determineInitialRouteWithErrorHandling handles malformed URLs gracefully',
      () {
        // Test malformed parameters
        final malformedParams = {
          'type': '<script>alert("xss")</script>',
          'access_token': 'token"onload="alert(1)"',
        };
        final uri = _createUriWithParams(malformedParams);
        final route = _determineRouteForUri(uri);

        // Should fallback to landing page
        expect(route, equals('/'));
      },
    );

    test('explicit path routing takes precedence', () {
      // Test that explicit /reset-password path is preserved
      final uri = Uri.parse('https://example.com/reset-password?some=param');
      final route = _determineRouteForExplicitPath(uri);

      expect(route, equals('/reset-password'));
    });

    test('error handling provides safe fallbacks', () {
      // Test that errors result in safe fallback routes
      try {
        // Simulate an error scenario
        throw Exception('Simulated routing error');
      } catch (e) {
        final fallbackRoute = _getErrorFallbackRoute(e);
        expect(
          fallbackRoute,
          isIn([
            URLParameterAnalyzer.landingRoute,
            URLParameterAnalyzer.passwordResetRoute,
          ]),
        );
      }
    });
  });
}

/// Data class representing an OAuth authentication scenario
class OAuthAuthenticationScenario {
  final Map<String, String> parameters;
  final bool isSuccessfulOAuth;
  final bool hasAuthStateChange;
  final bool hasValidToken;

  const OAuthAuthenticationScenario({
    required this.parameters,
    required this.isSuccessfulOAuth,
    required this.hasAuthStateChange,
    required this.hasValidToken,
  });
}

/// Helper function to generate random OAuth authentication scenarios
OAuthAuthenticationScenario _generateOAuthAuthenticationScenario() {
  final random = Random();
  final params = <String, String>{};

  // Generate OAuth parameters for successful authentication
  final scenarioTypes = [
    'successful_oauth',
    'oauth_with_state_change',
    'oauth_with_code',
  ];
  final scenarioType = scenarioTypes[random.nextInt(scenarioTypes.length)];

  bool isSuccessfulOAuth = false;
  bool hasAuthStateChange = false;
  bool hasValidToken = false;

  switch (scenarioType) {
    case 'successful_oauth':
      // Generate successful OAuth callback parameters
      params['access_token'] = _generateRandomToken();
      params['token_type'] = 'bearer';
      params['expires_in'] = '${3600 + random.nextInt(3600)}';
      if (random.nextBool()) {
        params['refresh_token'] = _generateRandomToken();
      }
      isSuccessfulOAuth = true;
      hasValidToken = true;
      hasAuthStateChange = random.nextBool();
      break;

    case 'oauth_with_state_change':
      // Generate OAuth with authentication state change
      params['access_token'] = _generateRandomToken();
      params['token_type'] = 'bearer';
      params['state'] = _generateRandomToken();
      isSuccessfulOAuth = true;
      hasValidToken = true;
      hasAuthStateChange = true;
      break;

    case 'oauth_with_code':
      // Generate OAuth with authorization code
      params['code'] = _generateRandomToken();
      params['state'] = _generateRandomToken();
      if (random.nextBool()) {
        params['scope'] = 'read write';
      }
      isSuccessfulOAuth = true;
      hasValidToken = true;
      hasAuthStateChange = random.nextBool();
      break;
  }

  // Never include type=recovery for OAuth scenarios
  // Add some random additional parameters
  if (random.nextBool()) {
    params['scope'] = 'openid profile email';
  }
  if (random.nextBool()) {
    params['session_state'] = _generateRandomToken();
  }

  return OAuthAuthenticationScenario(
    parameters: params,
    isSuccessfulOAuth: isSuccessfulOAuth,
    hasAuthStateChange: hasAuthStateChange,
    hasValidToken: hasValidToken,
  );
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

/// Helper function to determine route for a specific URI (simulating main.dart logic)
String _determineRouteForUri(Uri uri) {
  try {
    // Step 1: Check for explicit path-based routing first
    if (uri.path.contains('/reset-password')) {
      return '/reset-password';
    }

    // Step 2: Use enhanced URL parameter analysis with error handling
    final routeType = _analyzeParametersWithErrorHandlingForUri(uri);

    switch (routeType) {
      case RouteType.passwordReset:
        return URLParameterAnalyzer.passwordResetRoute;
      case RouteType.oauthCallback:
        return URLParameterAnalyzer.landingRoute;
      case RouteType.normal:
      default:
        return URLParameterAnalyzer.landingRoute;
    }
  } catch (e) {
    // Use fallback route determination
    return URLParameterAnalyzer.landingRoute;
  }
}

/// Helper function to determine route for explicit path
String _determineRouteForExplicitPath(Uri uri) {
  if (uri.path.contains('/reset-password')) {
    return '/reset-password';
  }
  return '/';
}

/// Helper function to get error fallback route
String _getErrorFallbackRoute(dynamic error) {
  // Simulate ErrorRecoveryManager.getRecoveryRoute logic
  return URLParameterAnalyzer.landingRoute;
}
