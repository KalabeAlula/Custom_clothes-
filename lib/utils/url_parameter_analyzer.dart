import 'logger.dart';

/// Utility class for analyzing URL parameters to distinguish between
/// OAuth callbacks and password reset flows
class URLParameterAnalyzer {
  /// Enum representing different types of routes based on URL parameters
  static const String passwordResetRoute = '/reset-password';
  static const String landingRoute = '/';

  /// Analyzes the current URL parameters and determines the appropriate route type
  /// with comprehensive error handling and priority-based parameter analysis
  static RouteType analyzeParametersWithErrorHandling() {
    try {
      final uri = Uri.base;
      final params = URLParameters.fromUri(uri);

      AppLogger.d('Starting URL parameter analysis for URI: ${uri.toString()}');
      AppLogger.d('Parsed parameters: $params');

      // Validate parameters before processing
      if (!validateParameters(params)) {
        AppLogger.d(
          'Parameter validation failed, defaulting to normal routing',
        );
        return RouteType.normal;
      }

      // Check for conflicting parameters and resolve using priority rules
      if (hasConflictingParameters(params)) {
        AppLogger.d(
          'Conflicting OAuth and password reset parameters detected, resolving conflicts',
        );
        return resolveParameterConflicts(params);
      }

      // Priority 1: Password reset flow (type=recovery is the definitive indicator)
      if (isDefinitivePasswordReset(params)) {
        AppLogger.d('Definitive password reset flow detected (type=recovery)');
        return RouteType.passwordReset;
      }

      // Priority 2: Email verification flow (type=signup with access_token)
      if (isEmailVerificationFlow(params)) {
        AppLogger.d('Email verification flow detected (type=signup)');
        return RouteType.emailVerification;
      }

      // Priority 3: OAuth callback (has OAuth params but no type=recovery or type=signup)
      if (isDefinitiveOAuthCallback(params)) {
        AppLogger.d(
          'Definitive OAuth callback detected (OAuth params without type=recovery)',
        );
        return RouteType.oauthCallback;
      }

      // Priority 3: Default routing
      AppLogger.d('No special parameters detected, using normal routing');
      return RouteType.normal;
    } catch (e) {
      // Handle malformed URLs gracefully - default to normal routing
      AppLogger.e('Error analyzing URL parameters: $e', criticalError: false);
      return RouteType.normal;
    }
  }

  /// Legacy method for backward compatibility
  static RouteType analyzeParameters() {
    return analyzeParametersWithErrorHandling();
  }

  /// Determines if the URL parameters definitively indicate a password reset flow
  /// The definitive indicator is type=recovery parameter - this takes highest priority
  static bool isDefinitivePasswordReset([URLParameters? params]) {
    params ??= URLParameters.fromUri(Uri.base);

    final isPasswordReset = params.type == 'recovery';
    if (isPasswordReset) {
      AppLogger.d(
        'Definitive password reset detected: type=recovery parameter found',
      );
    }
    return isPasswordReset;
  }

  /// Determines if the URL parameters indicate an email verification flow
  /// Email verification callbacks have type=signup with access_token
  static bool isEmailVerificationFlow([URLParameters? params]) {
    params ??= URLParameters.fromUri(Uri.base);

    final isEmailVerification =
        params.type == 'signup' && params.accessToken != null;
    if (isEmailVerification) {
      AppLogger.d(
        'Email verification flow detected: type=signup with access_token',
      );
    }
    return isEmailVerification;
  }

  /// Determines if the URL parameters definitively indicate an OAuth callback
  /// OAuth callbacks have access_token or code but MUST NOT have type=recovery
  static bool isDefinitiveOAuthCallback([URLParameters? params]) {
    params ??= URLParameters.fromUri(Uri.base);

    // Must not be a password reset flow (type=recovery takes priority)
    if (isDefinitivePasswordReset(params)) {
      AppLogger.d('Not OAuth callback: type=recovery parameter takes priority');
      return false;
    }

    // Check for OAuth-specific parameters
    final hasOAuthParams = params.hasOAuthParameters();
    if (!hasOAuthParams) {
      AppLogger.d('URL parameters do not indicate OAuth callback');
      return false;
    }

    // Validate OAuth parameters for proper format
    if (!validateOAuthParameters(params)) {
      AppLogger.d('OAuth parameters present but validation failed');
      return false;
    }

    AppLogger.d(
      'Definitive OAuth callback detected: OAuth parameters found without type=recovery',
    );
    return true;
  }

  /// Resolves conflicts between OAuth and password reset parameters using priority rules
  /// Priority order: 1) type=recovery (password reset), 2) type=signup (email verification), 3) OAuth parameters, 4) normal routing
  static RouteType resolveParameterConflicts(URLParameters params) {
    AppLogger.d('Resolving parameter conflicts with priority-based analysis');

    // Highest priority: type=recovery always wins
    if (params.type == 'recovery') {
      AppLogger.d(
        'Conflict resolution: type=recovery takes highest priority -> password reset',
      );
      return RouteType.passwordReset;
    }

    // Second priority: type=signup (email verification)
    if (params.type == 'signup' && params.accessToken != null) {
      AppLogger.d(
        'Conflict resolution: type=signup with access_token -> email verification',
      );
      return RouteType.emailVerification;
    }

    // Medium priority: OAuth parameters (if no type=recovery or type=signup)
    if (params.hasOAuthParameters()) {
      AppLogger.d(
        'Conflict resolution: OAuth parameters detected without type=recovery -> OAuth callback',
      );
      return RouteType.oauthCallback;
    }

    // Lowest priority: normal routing
    AppLogger.d(
      'Conflict resolution: no definitive parameters -> normal routing',
    );
    return RouteType.normal;
  }

  /// Determines if the URL parameters indicate a password reset flow
  /// The definitive indicator is type=recovery parameter
  /// @deprecated Use isDefinitivePasswordReset() for clearer intent
  static bool isPasswordResetFlow([URLParameters? params]) {
    return isDefinitivePasswordReset(params);
  }

  /// Determines if the URL parameters indicate an OAuth callback
  /// OAuth callbacks have access_token or code but no type=recovery
  /// @deprecated Use isDefinitiveOAuthCallback() for clearer intent
  static bool isOAuthCallback([URLParameters? params]) {
    return isDefinitiveOAuthCallback(params);
  }

  /// Validates if OAuth callback parameters are properly formatted
  static bool isValidOAuthCallback([URLParameters? params]) {
    try {
      params ??= URLParameters.fromUri(Uri.base);

      // Must not be a password reset flow (type=recovery takes priority)
      if (isDefinitivePasswordReset(params)) {
        AppLogger.d(
          'OAuth validation failed: type=recovery parameter takes priority',
        );
        return false;
      }

      // Check for OAuth-specific parameters
      if (!params.hasOAuthParameters()) {
        AppLogger.d('OAuth validation failed: no OAuth parameters found');
        return false;
      }

      // Validate OAuth parameter formats and lengths
      if (!validateOAuthParameters(params)) {
        AppLogger.d(
          'OAuth validation failed: parameter format validation failed',
        );
        return false;
      }

      AppLogger.d('OAuth callback validation successful');
      return true;
    } catch (e) {
      AppLogger.e('Error validating OAuth callback: $e', criticalError: false);
      return false;
    }
  }

  /// Validates OAuth parameters for format, length, and security requirements
  static bool validateOAuthParameters(URLParameters params) {
    try {
      AppLogger.d('Validating OAuth parameters for security and format');

      // Validate access_token if present
      if (params.accessToken != null) {
        if (params.accessToken!.isEmpty || params.accessToken!.length < 5) {
          AppLogger.d(
            'OAuth validation failed: access_token too short or empty',
          );
          return false;
        }

        // Check for security issues in access_token
        if (_containsSecurityThreats(params.accessToken!)) {
          AppLogger.e(
            'Security threat detected in access_token parameter',
            criticalError: true,
          );
          return false;
        }
      }

      // Validate authorization code if present
      if (params.code != null) {
        if (params.code!.isEmpty || params.code!.length < 5) {
          AppLogger.d(
            'OAuth validation failed: authorization code too short or empty',
          );
          return false;
        }

        // Check for security issues in code
        if (_containsSecurityThreats(params.code!)) {
          AppLogger.e(
            'Security threat detected in code parameter',
            criticalError: true,
          );
          return false;
        }
      }

      AppLogger.d('OAuth parameter validation successful');
      return true;
    } catch (e) {
      AppLogger.e(
        'Error during OAuth parameter validation: $e',
        criticalError: false,
      );
      return false;
    }
  }

  /// Validates password reset parameters for format and security
  static bool validatePasswordResetParameters(URLParameters params) {
    try {
      AppLogger.d('Validating password reset parameters');

      // Must have type=recovery
      if (params.type != 'recovery') {
        AppLogger.d(
          'Password reset validation failed: type parameter is not "recovery"',
        );
        return false;
      }

      // Check for security threats in type parameter
      if (_containsSecurityThreats(params.type!)) {
        AppLogger.e(
          'Security threat detected in type parameter',
          criticalError: true,
        );
        return false;
      }

      // Validate access_token (reset token) if present
      if (params.accessToken != null) {
        if (params.accessToken!.isEmpty || params.accessToken!.length < 10) {
          AppLogger.d(
            'Password reset validation failed: reset token too short or empty',
          );
          return false;
        }

        // Check for security issues in reset token
        if (_containsSecurityThreats(params.accessToken!)) {
          AppLogger.e(
            'Security threat detected in reset token',
            criticalError: true,
          );
          return false;
        }
      }

      AppLogger.d('Password reset parameter validation successful');
      return true;
    } catch (e) {
      AppLogger.e(
        'Error during password reset parameter validation: $e',
        criticalError: false,
      );
      return false;
    }
  }

  /// Checks for potential security threats in parameter values
  static bool _containsSecurityThreats(String value) {
    // Check for XSS patterns, script injection, and other malicious content
    final dangerousPatterns = [
      RegExp(r'<script', caseSensitive: false),
      RegExp(r'javascript:', caseSensitive: false),
      RegExp(r'on\w+\s*=', caseSensitive: false), // onclick, onload, etc.
      RegExp(r'<iframe', caseSensitive: false),
      RegExp(r'<object', caseSensitive: false),
      RegExp(r'<embed', caseSensitive: false),
      RegExp(r'vbscript:', caseSensitive: false),
      RegExp(r'data:text/html', caseSensitive: false),
    ];

    for (final pattern in dangerousPatterns) {
      if (pattern.hasMatch(value)) {
        return true;
      }
    }

    return false;
  }

  /// Validates if a reset token appears to be in valid format
  static bool hasValidResetToken([URLParameters? params]) {
    params ??= URLParameters.fromUri(Uri.base);

    // Only relevant for password reset flows
    if (!isDefinitivePasswordReset(params)) {
      AppLogger.d('Reset token validation skipped: not a password reset flow');
      return false;
    }

    final token = params.accessToken;
    if (token == null || token.isEmpty) {
      AppLogger.d('Reset token validation failed: token is null or empty');
      return false;
    }

    // Basic validation - token should be reasonably long
    final isValid = token.length >= 10;
    AppLogger.d(
      'Reset token validation result: $isValid (length: ${token.length})',
    );
    return isValid;
  }

  /// Determines the initial route based on URL parameter analysis with fallback
  static String determineInitialRouteWithFallback() {
    try {
      final routeType = analyzeParametersWithErrorHandling();

      AppLogger.d('Determining initial route for route type: $routeType');

      switch (routeType) {
        case RouteType.passwordReset:
          AppLogger.d('Initial route determined: $passwordResetRoute');
          return passwordResetRoute;
        case RouteType.oauthCallback:
          AppLogger.d(
            'Initial route determined: $landingRoute (OAuth callback)',
          );
          return landingRoute;
        case RouteType.emailVerification:
          AppLogger.d(
            'Initial route determined: $landingRoute (email verification)',
          );
          return landingRoute;
        case RouteType.normal:
          AppLogger.d('Initial route determined: $landingRoute (normal)');
          return landingRoute;
      }
    } catch (e) {
      AppLogger.e('Error determining initial route: $e', criticalError: false);
      AppLogger.d('Falling back to landing route: $landingRoute');
      return landingRoute; // Safe fallback
    }
  }

  /// Determines fallback route for error scenarios
  static String determineFallbackRoute() {
    AppLogger.d('Using fallback route due to error or malformed parameters');
    return landingRoute;
  }

  /// Legacy method for backward compatibility
  static String determineInitialRoute() {
    return determineInitialRouteWithFallback();
  }

  /// Detects conflicts between OAuth and password reset parameters
  static bool hasConflictingParameters([URLParameters? params]) {
    try {
      params ??= URLParameters.fromUri(Uri.base);

      // Check if we have both OAuth parameters and password reset indicators
      final hasOAuth = params.hasOAuthParameters();
      final hasPasswordReset = params.type == 'recovery';
      final hasConflict = hasOAuth && hasPasswordReset;

      if (hasConflict) {
        AppLogger.d(
          'Parameter conflict detected: OAuth parameters ($hasOAuth) and type=recovery ($hasPasswordReset)',
        );
      }

      return hasConflict;
    } catch (e) {
      AppLogger.e(
        'Error checking parameter conflicts: $e',
        criticalError: false,
      );
      return false;
    }
  }

  /// Validates parameter integrity and format with enhanced security checks
  static bool validateParameters(URLParameters params) {
    try {
      AppLogger.d('Validating parameter integrity and security');

      // Enhanced security validation for type parameter
      if (params.type != null) {
        if (_containsSecurityThreats(params.type!) ||
            params.type!.contains(
              RegExp(
                r'[<>"'
                "'"
                r']',
              ),
            )) {
          AppLogger.e(
            'Security threat detected in type parameter',
            criticalError: true,
          );
          return false;
        }
      }

      // Enhanced security validation for access_token
      if (params.accessToken != null) {
        if (_containsSecurityThreats(params.accessToken!) ||
            params.accessToken!.contains(
              RegExp(
                r'[<>"'
                "'"
                r']',
              ),
            )) {
          AppLogger.e(
            'Security threat detected in access_token parameter',
            criticalError: true,
          );
          return false;
        }
      }

      // Enhanced security validation for code parameter
      if (params.code != null) {
        if (_containsSecurityThreats(params.code!) ||
            params.code!.contains(
              RegExp(
                r'[<>"'
                "'"
                r']',
              ),
            )) {
          AppLogger.e(
            'Security threat detected in code parameter',
            criticalError: true,
          );
          return false;
        }
      }

      AppLogger.d('Parameter validation successful');
      return true;
    } catch (e) {
      AppLogger.e('Error validating parameters: $e', criticalError: false);
      return false;
    }
  }
}

/// Enum representing different types of routes
enum RouteType { passwordReset, oauthCallback, emailVerification, normal }

/// Data class representing parsed URL parameters
class URLParameters {
  final String? type;
  final String? accessToken;
  final String? code;
  final String? fragment;
  final Map<String, String> queryParams;
  final Map<String, String> fragmentParams;

  const URLParameters({
    this.type,
    this.accessToken,
    this.code,
    this.fragment,
    required this.queryParams,
    required this.fragmentParams,
  });

  /// Creates URLParameters from a URI with enhanced error handling
  factory URLParameters.fromUri(Uri uri) {
    try {
      final queryParams = Map<String, String>.from(uri.queryParameters);
      final fragmentParams = <String, String>{};

      AppLogger.d('Parsing URI parameters from: ${uri.toString()}');

      // Parse fragment parameters with error handling
      final fragment = uri.fragment;
      if (fragment.isNotEmpty) {
        try {
          final parsed = Uri.splitQueryString(fragment);
          fragmentParams.addAll(parsed);
          AppLogger.d(
            'Successfully parsed ${fragmentParams.length} fragment parameters',
          );
        } catch (e) {
          // Handle malformed fragment gracefully
          AppLogger.e(
            'Failed to parse fragment parameters: $e',
            criticalError: false,
          );
        }
      }

      // Extract key parameters from both query and fragment with validation
      final type = _sanitizeParameter(
        queryParams['type'] ?? fragmentParams['type'],
      );
      final accessToken = _sanitizeParameter(
        queryParams['access_token'] ?? fragmentParams['access_token'],
      );
      final code = _sanitizeParameter(
        queryParams['code'] ?? fragmentParams['code'],
      );

      AppLogger.d(
        'Extracted parameters - type: $type, accessToken: ${accessToken != null ? '[PRESENT]' : '[NULL]'}, code: ${code != null ? '[PRESENT]' : '[NULL]'}',
      );

      return URLParameters(
        type: type,
        accessToken: accessToken,
        code: code,
        fragment: fragment,
        queryParams: queryParams,
        fragmentParams: fragmentParams,
      );
    } catch (e) {
      AppLogger.e('Error parsing URI parameters: $e', criticalError: false);
      // Return empty parameters on error
      return URLParameters(
        type: null,
        accessToken: null,
        code: null,
        fragment: '',
        queryParams: {},
        fragmentParams: {},
      );
    }
  }

  /// Sanitizes parameter values to prevent potential security issues
  static String? _sanitizeParameter(String? value) {
    if (value == null || value.isEmpty) {
      return value;
    }

    // Basic sanitization - remove potentially dangerous characters
    if (value.contains(
      RegExp(
        r'[<>"'
        "'"
        r'\n\r\t]',
      ),
    )) {
      AppLogger.e(
        'Potentially unsafe parameter value detected and sanitized',
        criticalError: true,
      );
      return value.replaceAll(
        RegExp(
          r'[<>"'
          "'"
          r'\n\r\t]',
        ),
        '',
      );
    }

    return value;
  }

  /// Checks if the parameters contain OAuth-specific indicators
  bool hasOAuthParameters() {
    // OAuth flows typically include access_token or code parameters
    return accessToken != null || code != null;
  }

  /// Checks if this represents a password reset flow
  bool isPasswordReset() {
    return type == 'recovery';
  }

  /// Checks if this represents an OAuth callback
  bool isOAuth() {
    return hasOAuthParameters() && !isPasswordReset();
  }

  @override
  String toString() {
    return 'URLParameters(type: $type, accessToken: ${accessToken?.substring(0, 10)}..., code: ${code?.substring(0, 10)}..., queryParams: $queryParams, fragmentParams: $fragmentParams)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is URLParameters &&
        other.type == type &&
        other.accessToken == accessToken &&
        other.code == code &&
        other.fragment == fragment &&
        _mapEquals(other.queryParams, queryParams) &&
        _mapEquals(other.fragmentParams, fragmentParams);
  }

  @override
  int get hashCode {
    return Object.hash(
      type,
      accessToken,
      code,
      fragment,
      Object.hashAll(
        queryParams.entries.map((e) => Object.hash(e.key, e.value)),
      ),
      Object.hashAll(
        fragmentParams.entries.map((e) => Object.hash(e.key, e.value)),
      ),
    );
  }

  /// Helper method to compare maps
  bool _mapEquals(Map<String, String> a, Map<String, String> b) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (a[key] != b[key]) return false;
    }
    return true;
  }
}
