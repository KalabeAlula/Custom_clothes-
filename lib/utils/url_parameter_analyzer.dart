/// Utility class for analyzing URL parameters to distinguish between
/// OAuth callbacks and password reset flows
class URLParameterAnalyzer {
  /// Enum representing different types of routes based on URL parameters
  static const String passwordResetRoute = '/reset-password';
  static const String landingRoute = '/';

  /// Analyzes the current URL parameters and determines the appropriate route type
  static RouteType analyzeParameters() {
    try {
      final uri = Uri.base;
      final params = URLParameters.fromUri(uri);

      // Priority 1: Password reset flow (type=recovery is the definitive indicator)
      if (isPasswordResetFlow(params)) {
        return RouteType.passwordReset;
      }

      // Priority 2: OAuth callback (has OAuth params but no type=recovery)
      if (isOAuthCallback(params)) {
        return RouteType.oauthCallback;
      }

      // Priority 3: Default routing
      return RouteType.normal;
    } catch (e) {
      // Handle malformed URLs gracefully - default to normal routing
      return RouteType.normal;
    }
  }

  /// Determines if the URL parameters indicate a password reset flow
  /// The definitive indicator is type=recovery parameter
  static bool isPasswordResetFlow([URLParameters? params]) {
    params ??= URLParameters.fromUri(Uri.base);

    // Check for type=recovery in both query parameters and fragment
    return params.type == 'recovery';
  }

  /// Determines if the URL parameters indicate an OAuth callback
  /// OAuth callbacks have access_token or code but no type=recovery
  static bool isOAuthCallback([URLParameters? params]) {
    params ??= URLParameters.fromUri(Uri.base);

    // Must not be a password reset flow
    if (isPasswordResetFlow(params)) {
      return false;
    }

    // Check for OAuth-specific parameters
    return params.hasOAuthParameters();
  }

  /// Validates if a reset token appears to be in valid format
  static bool hasValidResetToken([URLParameters? params]) {
    params ??= URLParameters.fromUri(Uri.base);

    // Only relevant for password reset flows
    if (!isPasswordResetFlow(params)) {
      return false;
    }

    final token = params.accessToken;
    if (token == null || token.isEmpty) {
      return false;
    }

    // Basic validation - token should be reasonably long
    return token.length >= 10;
  }

  /// Determines the initial route based on URL parameter analysis
  static String determineInitialRoute() {
    final routeType = analyzeParameters();

    switch (routeType) {
      case RouteType.passwordReset:
        return passwordResetRoute;
      case RouteType.oauthCallback:
      case RouteType.normal:
        return landingRoute;
    }
  }
}

/// Enum representing different types of routes
enum RouteType { passwordReset, oauthCallback, normal }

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

  /// Creates URLParameters from a URI
  factory URLParameters.fromUri(Uri uri) {
    final queryParams = Map<String, String>.from(uri.queryParameters);
    final fragmentParams = <String, String>{};

    // Parse fragment parameters
    final fragment = uri.fragment;
    if (fragment.isNotEmpty) {
      try {
        final parsed = Uri.splitQueryString(fragment);
        fragmentParams.addAll(parsed);
      } catch (e) {
        // Handle malformed fragment gracefully
      }
    }

    // Extract key parameters from both query and fragment
    final type = queryParams['type'] ?? fragmentParams['type'];
    final accessToken =
        queryParams['access_token'] ?? fragmentParams['access_token'];
    final code = queryParams['code'] ?? fragmentParams['code'];

    return URLParameters(
      type: type,
      accessToken: accessToken,
      code: code,
      fragment: fragment,
      queryParams: queryParams,
      fragmentParams: fragmentParams,
    );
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
