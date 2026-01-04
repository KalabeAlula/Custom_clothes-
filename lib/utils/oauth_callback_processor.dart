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

      // Check if we have a code parameter (PKCE flow)
      if (params.containsKey('code')) {
        AppLogger.d('PKCE code detected, exchanging for session...');

        try {
          // For PKCE flow, use exchangeCodeForSession which handles the code verifier
          final code = params['code']!;
          await supabase.auth.exchangeCodeForSession(code);
          AppLogger.d('PKCE code exchange successful');
        } catch (pkceError) {
          AppLogger.e('PKCE code exchange failed: $pkceError');

          // If PKCE fails, the code verifier may have been lost
          // This can happen if the user refreshed the page or opened in a new tab
          ErrorRecoveryManager.logAuthenticationError(
            'pkce_code_exchange_failed',
            pkceError,
            additionalContext: {
              'uri': uri.toString(),
              'hint':
                  'PKCE code verifier may have been lost. User should try signing in again.',
            },
          );

          // Don't rethrow - let the user know they need to sign in again
          return false;
        }
      } else if (params.containsKey('access_token')) {
        // Implicit flow (access token in fragment) or email verification callback
        final callbackType = params['type'];
        if (callbackType == 'signup') {
          AppLogger.d(
            'Email verification callback detected, processing session from URL...',
          );
        } else {
          AppLogger.d('Access token detected, processing session from URL...');
        }
        await supabase.auth.getSessionFromUrl(uri);
        AppLogger.d('Session from URL processed successfully');
      } else {
        AppLogger.d('No valid OAuth tokens found in callback');
        return false;
      }

      // URL cleanup is now handled in main.dart after navigation completes
      // to ensure the sensitive tokens are removed from the browser URL bar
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

  /// Check if the current URL is an OAuth callback or email verification callback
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
      // Check for email verification callback (type=signup with access_token)
      if (fragmentParams['type'] == 'signup' &&
          fragmentParams.containsKey('access_token')) {
        AppLogger.d('Email verification callback detected (type=signup)');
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
      // Check for email verification callback (type=signup with access_token)
      if (queryParams['type'] == 'signup' &&
          queryParams.containsKey('access_token')) {
        AppLogger.d('Email verification callback detected (type=signup)');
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

  /// Check if we should process OAuth callback on app start
  static bool shouldProcessOnStart() {
    return _isOAuthCallback(Uri.base);
  }
}
