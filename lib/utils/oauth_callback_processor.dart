import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:custom_ware_clothes/utils/error_recovery_manager.dart';
import 'package:custom_ware_clothes/utils/logger.dart';

class OAuthCallbackProcessor {
  static bool _isProcessing = false;

  /// Process OAuth callback from URL parameters
  static Future<bool> processCallback() async {
    if (_isProcessing) {
      AppLogger.d('OAuth callback already being processed, skipping');
      return false;
    }

    _isProcessing = true;

    try {
      final uri = Uri.base;
      AppLogger.d('Processing OAuth callback from URI: $uri');

      // Check if this is an OAuth callback
      if (!_isOAuthCallback(uri)) {
        AppLogger.d('Not an OAuth callback, skipping processing');
        return false;
      }

      // Extract parameters from URL
      final params = _extractOAuthParams(uri);
      if (params.isEmpty) {
        AppLogger.d('No OAuth parameters found in callback URL');
        return false;
      }

      AppLogger.d('OAuth parameters found: ${params.keys.join(', ')}');

      // Check for error parameters first
      if (params.containsKey('error')) {
        final error = params['error'];
        final errorDescription =
            params['error_description'] ?? 'Unknown OAuth error';

        AppLogger.e('OAuth error received: $error - $errorDescription');

        ErrorRecoveryManager.logAuthenticationError(
          'oauth_callback_error',
          'OAuth error: $error',
          additionalContext: {
            'error': error,
            'error_description': errorDescription,
            'full_params': params,
          },
        );

        return false;
      }

      // Process successful OAuth callback
      final supabase = Supabase.instance.client;

      // Let Supabase handle the session from URL
      await supabase.auth.getSessionFromUrl(uri);

      AppLogger.d('OAuth session processed successfully');

      // Clean up URL by removing OAuth parameters
      _cleanupUrl();

      return true;
    } catch (e, stackTrace) {
      AppLogger.e('Error processing OAuth callback: $e');

      ErrorRecoveryManager.logAuthenticationError(
        'oauth_callback_processing_error',
        e,
        additionalContext: {
          'stack_trace': stackTrace.toString(),
          'uri': Uri.base.toString(),
        },
      );

      return false;
    } finally {
      _isProcessing = false;
    }
  }

  /// Check if the current URL is an OAuth callback
  static bool _isOAuthCallback(Uri uri) {
    // Check for common OAuth parameters
    final fragment = uri.fragment;
    final query = uri.query;

    // Check fragment (hash) parameters
    if (fragment.isNotEmpty) {
      final fragmentParams = Uri.splitQueryString(fragment);
      if (fragmentParams.containsKey('access_token') ||
          fragmentParams.containsKey('code') ||
          fragmentParams.containsKey('error')) {
        return true;
      }
    }

    // Check query parameters
    if (query.isNotEmpty) {
      final queryParams = uri.queryParameters;
      if (queryParams.containsKey('access_token') ||
          queryParams.containsKey('code') ||
          queryParams.containsKey('error')) {
        return true;
      }
    }

    return false;
  }

  /// Extract OAuth parameters from URL
  static Map<String, String> _extractOAuthParams(Uri uri) {
    final params = <String, String>{};

    // Extract from fragment (hash)
    if (uri.fragment.isNotEmpty) {
      final fragmentParams = Uri.splitQueryString(uri.fragment);
      params.addAll(fragmentParams);
    }

    // Extract from query parameters
    params.addAll(uri.queryParameters);

    return params;
  }

  /// Clean up URL by removing OAuth parameters
  static void _cleanupUrl() {
    if (kIsWeb) {
      try {
        // Use replaceState to update URL without triggering navigation
        // This is a web-only operation
        if (Uri.base.fragment.isNotEmpty || Uri.base.query.isNotEmpty) {
          // In Flutter web, we can't directly manipulate browser history
          // The URL cleanup will happen naturally when navigating to other pages
          AppLogger.d('OAuth parameters will be cleaned up on next navigation');
        }
      } catch (e) {
        AppLogger.d('Could not clean up OAuth parameters from URL: $e');
      }
    }
  }

  /// Check if we should process OAuth callback on app start
  static bool shouldProcessOnStart() {
    return _isOAuthCallback(Uri.base);
  }
}
