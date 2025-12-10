import 'dart:convert';

/// Utility class for extracting tokens from password reset URLs
class TokenExtractor {
  /// Extracts the reset token from the current URL
  static String? extractTokenFromUrl() {
    try {
      final uri = Uri.base;

      // Check query parameters first (most common case)
      final queryParams = uri.queryParameters;

      // Look for token in standard Supabase format
      if (queryParams.containsKey('token')) {
        return queryParams['token'];
      } else if (queryParams.containsKey('type') &&
          queryParams['type'] == 'recovery' &&
          queryParams.containsKey('access_token')) {
        // Alternative format used by Supabase
        return queryParams['access_token'];
      }

      // If token not found in query parameters, check hash fragment
      final hash = uri.fragment;
      if (hash.isNotEmpty) {
        final hashParams = Uri.splitQueryString(hash);
        if (hashParams.containsKey('token')) {
          return hashParams['token'];
        }
        if (hashParams.containsKey('access_token')) {
          return hashParams['access_token'];
        }
      }

      return null;
    } catch (e) {
      // Handle malformed URLs gracefully
      return null;
    }
  }

  /// Extracts email from the URL if present
  static String? extractEmailFromUrl() {
    try {
      final uri = Uri.base;

      // Check query parameters
      final queryParams = uri.queryParameters;
      if (queryParams.containsKey('email')) {
        return queryParams['email'];
      }

      // Check hash fragment
      final hash = uri.fragment;
      if (hash.isNotEmpty) {
        final hashParams = Uri.splitQueryString(hash);
        if (hashParams.containsKey('email')) {
          return hashParams['email'];
        }
      }

      return null;
    } catch (e) {
      // Handle malformed URLs gracefully
      return null;
    }
  }

  /// Attempts to extract email from a JWT token payload
  static String? extractEmailFromToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length == 3) {
        // This looks like a JWT, try to decode the payload
        final payload = parts[1];
        final normalized = base64Url.normalize(payload);
        final decoded = utf8.decode(base64Url.decode(normalized));
        final data = jsonDecode(decoded) as Map<String, dynamic>;

        // Check for email in the payload
        if (data.containsKey('email')) {
          return data['email'];
        }
      }
    } catch (e) {
      // Handle malformed tokens gracefully
    }
    return null;
  }

  /// Validates if a token appears to be in valid format
  static bool isValidTokenFormat(String? token) {
    if (token == null || token.isEmpty) {
      return false;
    }

    // Basic validation - token should be reasonably long and contain valid characters
    if (token.length < 10) {
      return false;
    }

    // Check if it looks like a JWT (has dots) or a simple token (alphanumeric + some special chars)
    final jwtPattern = RegExp(
      r'^[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$',
    );
    final simpleTokenPattern = RegExp(r'^[A-Za-z0-9_-]+$');

    return jwtPattern.hasMatch(token) || simpleTokenPattern.hasMatch(token);
  }
}

/// Utility class for password validation
class PasswordValidator {
  /// Validates password strength requirements
  static String? validatePassword(String password) {
    if (password.isEmpty) {
      return 'Password is required';
    }

    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }

    // Additional strength requirements can be added here if needed
    // For now, keeping it simple to match existing patterns

    return null; // No error
  }

  /// Validates that passwords match
  static String? validatePasswordMatch(
    String password,
    String confirmPassword,
  ) {
    if (confirmPassword.isEmpty) {
      return 'Please confirm your password';
    }

    if (password != confirmPassword) {
      return 'Passwords do not match';
    }

    return null; // No error
  }

  /// Validates email format
  static String? validateEmail(String email) {
    if (email.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    return null; // No error
  }

  /// Validates password strength with more detailed requirements
  static String? validatePasswordStrength(String password) {
    final basicValidation = validatePassword(password);
    if (basicValidation != null) {
      return basicValidation;
    }

    // Additional strength checks can be added here if needed
    // For now, keeping consistent with existing auth patterns

    return null; // No error
  }
}
