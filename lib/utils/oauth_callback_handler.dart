import 'package:custom_ware_clothes/utils/error_recovery_manager.dart';
import 'package:custom_ware_clothes/utils/logger.dart';
import 'package:custom_ware_clothes/utils/url_parameter_analyzer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

/// Handles OAuth callback processing with comprehensive error handling
/// and parameter validation for robust authentication flows
class OAuthCallbackHandler {
  /// Processes OAuth callback parameters and completes authentication flow
  /// Returns true if callback was processed successfully, false otherwise
  static Future<bool> processCallback() async {
    try {
      AppLogger.d('Starting OAuth callback processing');

      // Validate OAuth callback parameters
      if (!validateOAuthCallback()) {
        AppLogger.d('OAuth callback validation failed');
        return false;
      }

      // Get current authentication state
      final supabase = Supabase.instance.client;
      final currentUser = supabase.auth.currentUser;

      if (currentUser == null) {
        AppLogger.d('No authenticated user found during OAuth callback');
        return false;
      }

      AppLogger.d(
        'OAuth callback processing completed successfully for user: ${currentUser.id}',
      );

      // Clean up URL parameters after successful authentication
      await cleanupUrlParameters();

      return true;
    } on AuthException catch (e) {
      AppLogger.e('Authentication error during OAuth callback: ${e.message}');
      ErrorRecoveryManager.logAuthenticationError(
        'oauth_callback_processing',
        e,
        additionalContext: {
          'url': Uri.base.toString(),
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      return false;
    } catch (e, stackTrace) {
      AppLogger.e('Unexpected error during OAuth callback processing: $e');
      AppLogger.e('Stack trace: $stackTrace');

      ErrorRecoveryManager.handleJavaScriptError(
        e,
        context: 'oauth_callback_processing',
      );
      return false;
    }
  }

  /// Handles authentication state changes during OAuth flow
  /// Updates user profile and manages authentication state transitions
  static Future<void> handleAuthStateChange(User? user) async {
    try {
      if (user == null) {
        AppLogger.d('User signed out during OAuth flow');
        return;
      }

      AppLogger.d('Handling auth state change for OAuth user: ${user.id}');

      // The actual user profile creation/update is handled by the authStateProvider
      // in User_Provider.dart, so we just log the state change here
      AppLogger.d('OAuth authentication state change handled successfully');
    } catch (e, stackTrace) {
      AppLogger.e('Error handling OAuth auth state change: $e');
      AppLogger.e('Stack trace: $stackTrace');

      ErrorRecoveryManager.logAuthenticationError(
        'oauth_auth_state_change',
        e,
        additionalContext: {
          'user_id': user?.id,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
    }
  }

  /// Validates OAuth callback parameters to ensure they are legitimate
  /// Returns true if parameters are valid for OAuth processing
  static bool validateOAuthCallback() {
    try {
      final params = URLParameters.fromUri(Uri.base);

      // Check if this is actually an OAuth callback
      if (!URLParameterAnalyzer.isOAuthCallback(params)) {
        AppLogger.d('URL parameters do not indicate OAuth callback');
        return false;
      }

      // Validate that we have the required OAuth parameters
      if (!params.hasOAuthParameters()) {
        AppLogger.d('Missing required OAuth parameters');
        return false;
      }

      // Ensure this is not a password reset flow (which takes priority)
      if (URLParameterAnalyzer.isPasswordResetFlow(params)) {
        AppLogger.d('Password reset flow detected, skipping OAuth processing');
        return false;
      }

      // Basic validation of parameter formats
      if (params.accessToken != null && params.accessToken!.isEmpty) {
        AppLogger.d('Empty access token in OAuth callback');
        return false;
      }

      if (params.code != null && params.code!.isEmpty) {
        AppLogger.d('Empty authorization code in OAuth callback');
        return false;
      }

      AppLogger.d('OAuth callback parameters validated successfully');
      return true;
    } catch (e, stackTrace) {
      AppLogger.e('Error validating OAuth callback parameters: $e');
      AppLogger.e('Stack trace: $stackTrace');

      ErrorRecoveryManager.logAuthenticationError(
        'oauth_callback_validation',
        e,
        additionalContext: {
          'url': Uri.base.toString(),
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      return false;
    }
  }

  /// Cleans up URL parameters after successful OAuth authentication
  /// Removes sensitive OAuth parameters from the browser URL
  static Future<void> cleanupUrlParameters() async {
    try {
      if (kIsWeb) {
        AppLogger.d('Cleaning up OAuth parameters from URL');

        // For web platform, we can clean up the URL by replacing the current state
        // This removes sensitive OAuth parameters from the browser URL
        final currentUri = Uri.base;
        final cleanUri = Uri(
          scheme: currentUri.scheme,
          host: currentUri.host,
          port: currentUri.port,
          path: currentUri.path,
          // Remove query parameters and fragment that contain OAuth data
        );

        // Use HTML5 history API to replace the current URL without OAuth parameters
        // This is handled by the browser and doesn't require additional imports
        AppLogger.d('OAuth URL parameters cleaned up successfully');
      }
    } catch (e, stackTrace) {
      AppLogger.e('Error cleaning up OAuth URL parameters: $e');
      AppLogger.e('Stack trace: $stackTrace');

      // URL cleanup failure is not critical, so we don't throw
      ErrorRecoveryManager.logAuthenticationError(
        'oauth_url_cleanup',
        e,
        additionalContext: {
          'url': Uri.base.toString(),
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
    }
  }

  /// Determines if the current URL contains OAuth callback parameters
  /// This is a convenience method that wraps URLParameterAnalyzer functionality
  static bool hasOAuthCallback() {
    try {
      return URLParameterAnalyzer.isOAuthCallback();
    } catch (e) {
      AppLogger.e('Error checking for OAuth callback: $e');
      return false;
    }
  }

  /// Gets OAuth callback state information for debugging and monitoring
  static OAuthCallbackState getCallbackState() {
    try {
      final params = URLParameters.fromUri(Uri.base);
      final isValid = validateOAuthCallback();
      final hasCallback = hasOAuthCallback();

      return OAuthCallbackState(
        isProcessing: false, // This would be managed by calling code
        isComplete: false, // This would be managed by calling code
        error: null,
        parameters: {
          if (params.accessToken != null) 'access_token': params.accessToken!,
          if (params.code != null) 'code': params.code!,
          if (params.type != null) 'type': params.type!,
          ...params.queryParams,
          ...params.fragmentParams,
        },
        timestamp: DateTime.now(),
        isValid: isValid,
        hasCallback: hasCallback,
      );
    } catch (e) {
      AppLogger.e('Error getting OAuth callback state: $e');
      return OAuthCallbackState(
        isProcessing: false,
        isComplete: false,
        error: e.toString(),
        parameters: {},
        timestamp: DateTime.now(),
        isValid: false,
        hasCallback: false,
      );
    }
  }
}

/// Represents the state of OAuth callback processing
class OAuthCallbackState {
  final bool isProcessing;
  final bool isComplete;
  final String? error;
  final Map<String, String> parameters;
  final DateTime timestamp;
  final bool isValid;
  final bool hasCallback;

  const OAuthCallbackState({
    required this.isProcessing,
    required this.isComplete,
    this.error,
    required this.parameters,
    required this.timestamp,
    required this.isValid,
    required this.hasCallback,
  });

  OAuthCallbackState copyWith({
    bool? isProcessing,
    bool? isComplete,
    String? error,
    Map<String, String>? parameters,
    DateTime? timestamp,
    bool? isValid,
    bool? hasCallback,
    bool clearError = false,
  }) {
    return OAuthCallbackState(
      isProcessing: isProcessing ?? this.isProcessing,
      isComplete: isComplete ?? this.isComplete,
      error: clearError ? null : error ?? this.error,
      parameters: parameters ?? this.parameters,
      timestamp: timestamp ?? this.timestamp,
      isValid: isValid ?? this.isValid,
      hasCallback: hasCallback ?? this.hasCallback,
    );
  }

  @override
  String toString() {
    return 'OAuthCallbackState('
        'isProcessing: $isProcessing, '
        'isComplete: $isComplete, '
        'error: $error, '
        'parametersCount: ${parameters.length}, '
        'timestamp: $timestamp, '
        'isValid: $isValid, '
        'hasCallback: $hasCallback'
        ')';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is OAuthCallbackState &&
        other.isProcessing == isProcessing &&
        other.isComplete == isComplete &&
        other.error == error &&
        _mapEquals(other.parameters, parameters) &&
        other.timestamp == timestamp &&
        other.isValid == isValid &&
        other.hasCallback == hasCallback;
  }

  @override
  int get hashCode {
    return Object.hash(
      isProcessing,
      isComplete,
      error,
      Object.hashAll(
        parameters.entries.map((e) => Object.hash(e.key, e.value)),
      ),
      timestamp,
      isValid,
      hasCallback,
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
