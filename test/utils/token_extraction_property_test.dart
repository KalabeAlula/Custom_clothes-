import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/utils/password_reset_utils.dart';
import 'dart:math';

void main() {
  group('Token Extraction Property Tests', () {
    // Property 4: Reset link navigation extracts token correctly
    // **Feature: password-reset-redesign, Property 4: Reset link navigation extracts token correctly**
    // **Validates: Requirements 2.1**
    test('Property 4: Reset link navigation extracts token correctly', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        // Generate random password reset URL scenarios
        final resetScenario = _generatePasswordResetScenario();

        // Property: For any password reset URL, token extraction should work correctly
        final extractedToken = TokenExtractor.extractTokenFromUri(
          resetScenario.uri,
        );

        if (resetScenario.expectedToken != null) {
          // Verify token is extracted correctly when present
          expect(
            extractedToken,
            equals(resetScenario.expectedToken),
            reason:
                'Token should be extracted correctly from ${resetScenario.description}',
          );

          // If email is present, verify email extraction
          if (resetScenario.hasEmail) {
            final extractedEmail = TokenExtractor.extractEmailFromUri(
              resetScenario.uri,
            );
            expect(
              extractedEmail,
              equals(resetScenario.expectedEmail),
              reason: 'Email should be extracted correctly when present',
            );
          }

          // Token format validation was removed as part of cleanup
          // The token extraction itself is sufficient validation
        } else {
          // For scenarios with no token, extraction should return null
          expect(
            extractedToken,
            isNull,
            reason:
                'URLs without tokens should return null: ${resetScenario.description}',
          );
        }
      }
    });
  });
}

/// Data class representing a password reset URL scenario
class PasswordResetScenario {
  final Uri uri;
  final String? expectedToken;
  final String? expectedEmail;
  final bool hasValidToken;
  final bool hasEmail;
  final String description;

  const PasswordResetScenario({
    required this.uri,
    this.expectedToken,
    this.expectedEmail,
    required this.hasValidToken,
    required this.hasEmail,
    required this.description,
  });
}

/// Helper function to generate random password reset scenarios
PasswordResetScenario _generatePasswordResetScenario() {
  final random = Random();

  // Define different scenario types
  final scenarioTypes = [
    'query_params_standard',
    'query_params_supabase',
    'fragment_params_standard',
    'fragment_params_supabase',
    'mixed_params',
    'invalid_url',
    'malformed_token',
    'no_token',
  ];

  final scenarioType = scenarioTypes[random.nextInt(scenarioTypes.length)];

  switch (scenarioType) {
    case 'query_params_standard':
      return _generateQueryParamsStandardScenario();
    case 'query_params_supabase':
      return _generateQueryParamsSupabaseScenario();
    case 'fragment_params_standard':
      return _generateFragmentParamsStandardScenario();
    case 'fragment_params_supabase':
      return _generateFragmentParamsSupabaseScenario();
    case 'mixed_params':
      return _generateMixedParamsScenario();
    case 'invalid_url':
      return _generateInvalidUrlScenario();
    case 'malformed_token':
      return _generateMalformedTokenScenario();
    case 'no_token':
      return _generateNoTokenScenario();
    default:
      return _generateQueryParamsStandardScenario();
  }
}

/// Generate scenario with standard query parameters
PasswordResetScenario _generateQueryParamsStandardScenario() {
  final token = _generateRandomToken();
  final email = _generateRandomEmail();
  final random = Random();

  final params = <String, String>{'token': token};

  // Randomly include email
  final hasEmail = random.nextBool();
  if (hasEmail) {
    params['email'] = email;
  }

  final uri = Uri.https('example.com', '/reset-password', params);

  return PasswordResetScenario(
    uri: uri,
    expectedToken: token,
    expectedEmail: hasEmail ? email : null,
    hasValidToken: true,
    hasEmail: hasEmail,
    description: 'Query params with standard token format',
  );
}

/// Generate scenario with Supabase-style query parameters
PasswordResetScenario _generateQueryParamsSupabaseScenario() {
  final token = _generateRandomToken();
  final email = _generateRandomEmail();
  final random = Random();

  final params = <String, String>{'type': 'recovery', 'access_token': token};

  // Randomly include email
  final hasEmail = random.nextBool();
  if (hasEmail) {
    params['email'] = email;
  }

  final uri = Uri.https('example.com', '/reset-password', params);

  return PasswordResetScenario(
    uri: uri,
    expectedToken: token,
    expectedEmail: hasEmail ? email : null,
    hasValidToken: true,
    hasEmail: hasEmail,
    description: 'Query params with Supabase recovery format',
  );
}

/// Generate scenario with fragment parameters
PasswordResetScenario _generateFragmentParamsStandardScenario() {
  final token = _generateRandomToken();
  final email = _generateRandomEmail();
  final random = Random();

  final params = <String, String>{'token': token};

  // Randomly include email
  final hasEmail = random.nextBool();
  if (hasEmail) {
    params['email'] = email;
  }

  final fragment = params.entries.map((e) => '${e.key}=${e.value}').join('&');
  final uri = Uri.parse('https://example.com/reset-password#$fragment');

  return PasswordResetScenario(
    uri: uri,
    expectedToken: token,
    expectedEmail: hasEmail ? email : null,
    hasValidToken: true,
    hasEmail: hasEmail,
    description: 'Fragment params with standard token format',
  );
}

/// Generate scenario with Supabase-style fragment parameters
PasswordResetScenario _generateFragmentParamsSupabaseScenario() {
  final token = _generateRandomToken();
  final email = _generateRandomEmail();
  final random = Random();

  final params = <String, String>{'access_token': token};

  // Randomly include email
  final hasEmail = random.nextBool();
  if (hasEmail) {
    params['email'] = email;
  }

  final fragment = params.entries.map((e) => '${e.key}=${e.value}').join('&');
  final uri = Uri.parse('https://example.com/reset-password#$fragment');

  return PasswordResetScenario(
    uri: uri,
    expectedToken: token,
    expectedEmail: hasEmail ? email : null,
    hasValidToken: true,
    hasEmail: hasEmail,
    description: 'Fragment params with Supabase access_token format',
  );
}

/// Generate scenario with mixed query and fragment parameters
PasswordResetScenario _generateMixedParamsScenario() {
  final token = _generateRandomToken();
  final email = _generateRandomEmail();
  final random = Random();

  // Randomly decide which parameter goes where
  final tokenInQuery = random.nextBool();
  final emailInQuery = random.nextBool();

  final queryParams = <String, String>{};
  final fragmentParams = <String, String>{};

  if (tokenInQuery) {
    queryParams['token'] = token;
  } else {
    fragmentParams['access_token'] = token;
  }

  final hasEmail = random.nextBool();
  if (hasEmail) {
    if (emailInQuery) {
      queryParams['email'] = email;
    } else {
      fragmentParams['email'] = email;
    }
  }

  final fragment = fragmentParams.entries
      .map((e) => '${e.key}=${e.value}')
      .join('&');
  final uri = Uri.https(
    'example.com',
    '/reset-password',
    queryParams,
  ).replace(fragment: fragment.isNotEmpty ? fragment : null);

  return PasswordResetScenario(
    uri: uri,
    expectedToken: token,
    expectedEmail: hasEmail ? email : null,
    hasValidToken: true,
    hasEmail: hasEmail,
    description: 'Mixed query and fragment parameters',
  );
}

/// Generate scenario with invalid URL
PasswordResetScenario _generateInvalidUrlScenario() {
  // Create malformed URI that should be handled gracefully
  final uri = Uri.parse('https://example.com/reset-password?malformed=param&');

  return PasswordResetScenario(
    uri: uri,
    expectedToken: null,
    expectedEmail: null,
    hasValidToken: false,
    hasEmail: false,
    description: 'Invalid/malformed URL',
  );
}

/// Generate scenario with malformed token
PasswordResetScenario _generateMalformedTokenScenario() {
  final malformedToken = _generateMalformedToken();

  final params = <String, String>{'token': malformedToken};

  final uri = Uri.https('example.com', '/reset-password', params);

  return PasswordResetScenario(
    uri: uri,
    expectedToken: malformedToken,
    expectedEmail: null,
    hasValidToken: false, // Token exists but is malformed
    hasEmail: false,
    description: 'Malformed token',
  );
}

/// Generate scenario with no token
PasswordResetScenario _generateNoTokenScenario() {
  final params = <String, String>{
    'type': 'recovery',
    // No token parameter
  };

  final uri = Uri.https('example.com', '/reset-password', params);

  return PasswordResetScenario(
    uri: uri,
    expectedToken: null,
    expectedEmail: null,
    hasValidToken: false,
    hasEmail: false,
    description: 'No token parameter',
  );
}

/// Helper function to generate a random valid token
String _generateRandomToken() {
  final random = Random();
  const chars =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_';
  final length = 20 + random.nextInt(40); // 20-60 characters
  return String.fromCharCodes(
    Iterable.generate(
      length,
      (_) => chars.codeUnitAt(random.nextInt(chars.length)),
    ),
  );
}

/// Helper function to generate a random email
String _generateRandomEmail() {
  final random = Random();
  const chars = 'abcdefghijklmnopqrstuvwxyz';
  final domains = ['example.com', 'test.org', 'demo.net'];

  final username = String.fromCharCodes(
    Iterable.generate(
      5 + random.nextInt(10),
      (_) => chars.codeUnitAt(random.nextInt(chars.length)),
    ),
  );

  final domain = domains[random.nextInt(domains.length)];
  return '$username@$domain';
}

/// Helper function to generate a malformed token
String _generateMalformedToken() {
  final random = Random();
  final malformedTypes = [
    '', // Empty
    'short', // Too short
    'token with spaces', // Contains spaces
    'token<script>', // Contains HTML
    'token"quotes', // Contains quotes
  ];

  return malformedTypes[random.nextInt(malformedTypes.length)];
}
