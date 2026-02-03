import 'package:custom_ware_clothes/Provider/view_model_provider.dart'
    show userViewModelProvider;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:custom_ware_clothes/model/user.dart' as custom;
import 'package:custom_ware_clothes/utils/error_recovery_manager.dart';
import 'package:custom_ware_clothes/utils/logger.dart';
import 'package:custom_ware_clothes/config.dart';

// Current User Provider
final currentUserProvider = FutureProvider<custom.User?>((ref) async {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) return null;
  final userViewModel = ref.read(userViewModelProvider);
  return await userViewModel.getUser(authUser.id);
});

// Auth State Provider with comprehensive error handling
final authStateProvider = StreamProvider<User?>((ref) {
  try {
    return Supabase.instance.client.auth.onAuthStateChange
        .map((event) {
          // Handle auth state change synchronously to avoid async issues
          final user = event.session?.user;

          // Schedule async operations for next frame to avoid blocking
          if (user != null && event.event == AuthChangeEvent.signedIn) {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              try {
                final userViewModel = ref.read(userViewModelProvider);
                var userProfile = await userViewModel.getUser(user.id);

                // If profile doesn't exist, create it (for OAuth users)
                if (userProfile == null) {
                  userProfile = custom.User(
                    id: user.id,
                    email: user.email ?? '',
                    fullName:
                        user.userMetadata?['full_name']?.toString() ??
                        user.userMetadata?['name']?.toString() ??
                        'User',
                    phone: user.userMetadata?['phone']?.toString() ?? '',
                    address: user.userMetadata?['address']?.toString() ?? '',
                    createdAt: DateTime.now(),
                    role: 'customer',
                    lastLogin: DateTime.now(),
                  );
                  await userViewModel.createUser(userProfile);
                } else {
                  // Update last login for existing users
                  final updatedUser = userProfile.copyWith(
                    lastLogin: DateTime.now(),
                  );
                  await userViewModel.updateUser(updatedUser);
                }
              } catch (e) {
                // Enhanced error handling with proper logging
                _handleAuthStateError(
                  'user_profile_creation',
                  e,
                  additionalContext: {
                    'user_id': user.id,
                    'event': event.event.name,
                  },
                );
              }
            });
          }

          return user;
        })
        .handleError((error, stackTrace) {
          // Comprehensive error handling for auth state changes
          _handleAuthStateError(
            'auth_state_change',
            error,
            additionalContext: {'stack_trace': stackTrace.toString()},
          );

          // Return null user to maintain app stability
          return null;
        });
  } catch (e, stackTrace) {
    // Handle any potential errors during stream creation
    _handleAuthStateError(
      'auth_stream_creation',
      e,
      additionalContext: {'stack_trace': stackTrace.toString()},
    );

    // Return a stream with null user for graceful degradation
    return Stream.value(null);
  }
});

// Login Providers
class LoginFormState {
  final String email;
  final String password;
  final bool isLoading;
  final String? error;

  LoginFormState({
    this.email = '',
    this.password = '',
    this.isLoading = false,
    this.error,
  });

  LoginFormState copyWith({
    String? email,
    String? password,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return LoginFormState(
      email: email ?? this.email,
      password: password ?? this.password,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class LoginFormNotifier extends StateNotifier<LoginFormState> {
  final Ref ref;

  LoginFormNotifier(this.ref) : super(LoginFormState());

  void setEmail(String email) {
    state = state.copyWith(email: email, clearError: true);
  }

  void setPassword(String password) {
    state = state.copyWith(password: password, clearError: true);
  }

  Future<bool> login() async {
    if (state.email.isEmpty || !state.email.contains('@')) {
      state = state.copyWith(error: 'Please enter a valid email address.');
      return false;
    }
    if (state.password.isEmpty) {
      state = state.copyWith(error: 'Please enter your password.');
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);
    try {
      final supabase = Supabase.instance.client;
      final authResponse = await supabase.auth.signInWithPassword(
        email: state.email,
        password: state.password,
      );

      if (authResponse.user != null) {
        if (authResponse.user?.emailConfirmedAt == null) {
          final errorMessage = 'Please verify your email before logging in.';
          state = state.copyWith(isLoading: false, error: errorMessage);

          // Log authentication failure for monitoring
          _handleAuthStateError(
            'email_verification_required',
            'Email not verified for user: ${authResponse.user!.id}',
            additionalContext: {
              'email': state.email,
              'user_id': authResponse.user!.id,
            },
          );
          return false;
        }

        final userId = authResponse.user!.id;
        final userViewModel = ref.read(userViewModelProvider);
        var userProfile = await userViewModel.getUser(userId);

        if (userProfile == null) {
          final errorMessage = 'User profile not found. Please register again.';
          state = state.copyWith(isLoading: false, error: errorMessage);

          // Log missing profile error
          _handleAuthStateError(
            'user_profile_not_found',
            'Profile missing for authenticated user',
            additionalContext: {'email': state.email, 'user_id': userId},
          );
          return false;
        }

        final updatedUser = userProfile.copyWith(lastLogin: DateTime.now());
        await userViewModel.updateUser(updatedUser);
        state = state.copyWith(isLoading: false);
        return true;
      } else {
        final errorMessage =
            'Login failed. Please check your credentials and try again.';
        state = state.copyWith(isLoading: false, error: errorMessage);

        // Log authentication failure
        _handleAuthStateError(
          'login_no_user_returned',
          'Authentication succeeded but no user returned',
          additionalContext: {'email': state.email},
        );
        return false;
      }
    } on AuthException catch (e) {
      final errorMessage = _getLoginErrorMessage(e);
      state = state.copyWith(isLoading: false, error: errorMessage);

      // Log authentication exception with context
      _handleAuthStateError(
        'login_auth_exception',
        e,
        additionalContext: {'email': state.email, 'error_message': e.message},
      );
      return false;
    } catch (e, stackTrace) {
      final errorMessage = 'An unexpected error occurred. Please try again.';
      state = state.copyWith(isLoading: false, error: errorMessage);

      // Log unexpected error with full context
      _handleAuthStateError(
        'login_unexpected_error',
        e,
        additionalContext: {
          'email': state.email,
          'stack_trace': stackTrace.toString(),
          'error_type': e.runtimeType.toString(),
        },
      );
      return false;
    }
  }

  /// Get user-friendly error message for login failures
  String _getLoginErrorMessage(AuthException exception) {
    final message = exception.message.toLowerCase();

    if (message.contains('invalid_grant') ||
        message.contains('invalid_credentials') ||
        message.contains('invalid login credentials')) {
      return 'Invalid email or password. Please check your credentials and try again.';
    } else if (message.contains('too_many_requests') ||
        message.contains('rate_limit')) {
      return 'Too many login attempts. Please wait a few minutes and try again.';
    } else if (message.contains('network') || message.contains('timeout')) {
      return 'Network error. Please check your connection and try again.';
    } else if (message.contains('email_not_confirmed')) {
      return 'Please verify your email before logging in.';
    } else if (message.contains('user_not_found')) {
      return 'No account found with this email. Please check your email or register.';
    } else {
      return 'Login failed. Please try again or contact support if the problem persists.';
    }
  }
}

final loginFormProvider =
    StateNotifierProvider<LoginFormNotifier, LoginFormState>(
      (ref) => LoginFormNotifier(ref),
    );

// Registration Providers
class RegistrationFormState {
  final String email;
  final String password;
  final String fullName;
  final String phone;
  final String address;
  final String confirmPassword;
  final bool isLoading;
  final String? error;

  RegistrationFormState({
    this.email = '',
    this.fullName = '',
    this.phone = '',
    this.address = '',
    this.password = '',
    this.confirmPassword = '',
    this.isLoading = false,
    this.error,
  });

  RegistrationFormState copyWith({
    String? fullName,
    String? phone,
    String? address,
    String? email,
    String? password,
    String? confirmPassword,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return RegistrationFormState(
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      email: email ?? this.email,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class RegistrationFormNotifier extends StateNotifier<RegistrationFormState> {
  final Ref ref;

  RegistrationFormNotifier(this.ref) : super(RegistrationFormState());

  void setEmail(String email) {
    state = state.copyWith(email: email, clearError: true);
  }

  void setPassword(String password) {
    state = state.copyWith(password: password, clearError: true);
  }

  void setConfirmPassword(String confirmPassword) {
    state = state.copyWith(confirmPassword: confirmPassword, clearError: true);
  }

  void setFullName(String fullName) {
    state = state.copyWith(fullName: fullName, clearError: true);
  }

  void setPhone(String phone) {
    state = state.copyWith(phone: phone, clearError: true);
  }

  void setAddress(String address) {
    state = state.copyWith(address: address, clearError: true);
  }

  Future<bool> register() async {
    if (state.password != state.confirmPassword) {
      state = state.copyWith(error: 'Passwords do not match');
      return false;
    }
    if (state.password.length < 6) {
      state = state.copyWith(error: 'Password must be at least 6 characters');
      return false;
    }
    if (state.fullName.isEmpty) {
      state = state.copyWith(error: 'Full name is required');
      return false;
    }
    if (state.phone.isEmpty) {
      state = state.copyWith(error: 'Phone number is required');
      return false;
    }
    if (state.address.isEmpty) {
      state = state.copyWith(error: 'Address is required');
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);
    try {
      final supabase = Supabase.instance.client;

      final authResponse = await supabase.auth.signUp(
        email: state.email,
        password: state.password,
        data: {
          'full_name': state.fullName,
          'phone': state.phone,
          'address': state.address,
        },
      );

      if (authResponse.user == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Registration failed. Please try again.',
        );
        return false;
      }

      state = state.copyWith(isLoading: false);
      return true;
    } on AuthException catch (e) {
      final errorMessage = _getRegistrationErrorMessage(e);
      state = state.copyWith(isLoading: false, error: errorMessage);

      // Log registration exception with context
      _handleAuthStateError(
        'registration_auth_exception',
        e,
        additionalContext: {
          'email': state.email,
          'full_name': state.fullName,
          'error_message': e.message,
          'status_code': e.statusCode,
        },
      );
      return false;
    } catch (e, stackTrace) {
      final errorMessage = 'Registration failed. Please try again.';
      state = state.copyWith(isLoading: false, error: errorMessage);

      // Log unexpected registration error with full context
      _handleAuthStateError(
        'registration_unexpected_error',
        e,
        additionalContext: {
          'email': state.email,
          'full_name': state.fullName,
          'stack_trace': stackTrace.toString(),
          'error_type': e.runtimeType.toString(),
        },
      );
      return false;
    }
  }

  /// Get user-friendly error message for registration failures
  String _getRegistrationErrorMessage(AuthException exception) {
    final message = exception.message.toLowerCase();

    if (message.contains('email_already_exists') ||
        message.contains('user_already_registered')) {
      return 'An account with this email already exists. Please try signing in instead.';
    } else if (message.contains('weak_password') ||
        message.contains('password')) {
      return 'Password is too weak. Please choose a stronger password with at least 6 characters.';
    } else if (message.contains('invalid_email') || message.contains('email')) {
      return 'Please enter a valid email address.';
    } else if (message.contains('signup_disabled') ||
        message.contains('registration_disabled')) {
      return 'Account registration is currently disabled. Please try again later.';
    } else if (message.contains('rate_limit') ||
        message.contains('too_many_requests')) {
      return 'Too many registration attempts. Please wait a few minutes and try again.';
    } else if (message.contains('network') || message.contains('timeout')) {
      return 'Network error. Please check your connection and try again.';
    } else {
      return 'Registration failed. Please check your information and try again.';
    }
  }
}

final registrationFormProvider =
    StateNotifierProvider<RegistrationFormNotifier, RegistrationFormState>(
      (ref) => RegistrationFormNotifier(ref),
    );

// Google OAuth Providers
class GoogleAuthState {
  final bool isLoading;
  final String? error;
  final int retryCount;
  final bool isRetrying;
  final DateTime? lastErrorTime;

  GoogleAuthState({
    this.isLoading = false,
    this.error,
    this.retryCount = 0,
    this.isRetrying = false,
    this.lastErrorTime,
  });

  GoogleAuthState copyWith({
    bool? isLoading,
    String? error,
    int? retryCount,
    bool? isRetrying,
    DateTime? lastErrorTime,
    bool clearError = false,
  }) {
    return GoogleAuthState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      retryCount: retryCount ?? this.retryCount,
      isRetrying: isRetrying ?? this.isRetrying,
      lastErrorTime: lastErrorTime ?? this.lastErrorTime,
    );
  }

  bool get canRetry => retryCount < 3 && !isRetrying;
}

class GoogleAuthNotifier extends StateNotifier<GoogleAuthState> {
  final Ref ref;
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  GoogleAuthNotifier(this.ref) : super(GoogleAuthState());

  Future<bool> signInWithGoogle() async {
    return _signInWithGoogleInternal();
  }

  Future<bool> _signInWithGoogleInternal({bool isRetry = false}) async {
    if (isRetry) {
      state = state.copyWith(isRetrying: true, clearError: true);
    } else {
      state = state.copyWith(
        isLoading: true,
        clearError: true,
        retryCount: 0,
        isRetrying: false,
      );
    }

    try {
      final supabase = Supabase.instance.client;

      // Use different approaches for web vs mobile
      if (kIsWeb) {
        // Web: Use OAuth redirect flow
        return await _signInWithGoogleWeb(supabase, isRetry);
      } else {
        // Mobile: Use native Google Sign-In package
        return await _signInWithGoogleMobile(supabase, isRetry);
      }
    } on AuthException catch (e) {
      return await _handleAuthException(e, isRetry);
    } catch (e, stackTrace) {
      return await _handleGenericError(e, stackTrace, isRetry);
    }
  }

  /// Web-specific Google Sign-In using OAuth redirect
  Future<bool> _signInWithGoogleWeb(
    SupabaseClient supabase,
    bool isRetry,
  ) async {
    // Get the current origin for redirect URL (web-only API)
    final currentOrigin = Uri.base.origin;
    final redirectUrl = currentOrigin;

    AppLogger.d('Google OAuth redirect URL: $redirectUrl');

    // Initiate Google OAuth flow for web
    final response = await supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: redirectUrl,
      authScreenLaunchMode: LaunchMode.platformDefault,
      scopes: 'email profile',
      queryParams: {'access_type': 'offline', 'prompt': 'consent'},
    );

    if (!response) {
      return await _handleOAuthInitiationFailure(redirectUrl, isRetry);
    }

    state = state.copyWith(isLoading: false, isRetrying: false);
    return true;
  }

  /// Mobile-specific Google Sign-In using native google_sign_in package (v6.x API)
  Future<bool> _signInWithGoogleMobile(
    SupabaseClient supabase,
    bool isRetry,
  ) async {
    try {
      // NOTE: You need to configure your Google Cloud Console project with:
      // - Android: Add your SHA-1 fingerprint and package name to Firebase/Google Cloud
      // - iOS: Add your iOS bundle ID and configure Info.plist
      // The serverClientId should be your OAuth 2.0 Web Client ID from Google Cloud Console
      // This is needed to get the idToken for Supabase signInWithIdToken

      // Get Web Client ID from config
      const serverClientId = GoogleAuthConfig.webClientId;

      // Create GoogleSignIn instance with v6.x API
      final googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
        // serverClientId is required to get the idToken
        serverClientId: serverClientId.isNotEmpty ? serverClientId : null,
      );

      // Trigger the Google Sign-In flow
      final googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        // User cancelled the sign-in
        state = state.copyWith(
          isLoading: false,
          isRetrying: false,
          error: 'Sign-in cancelled. Please try again when ready.',
          lastErrorTime: DateTime.now(),
        );
        return false;
      }

      // Get authentication tokens
      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;

      if (idToken == null) {
        AppLogger.e('Google Sign-In: No ID token received');

        // Log error for debugging
        ErrorRecoveryManager.logAuthenticationError(
          'google_mobile_no_id_token',
          'Google Sign-In succeeded but no ID token was returned. '
              'Make sure serverClientId (Web Client ID) is configured correctly.',
          additionalContext: {
            'has_access_token': accessToken != null,
            'user_email': googleUser.email,
            'server_client_id_set': serverClientId.isNotEmpty,
          },
        );

        state = state.copyWith(
          isLoading: false,
          isRetrying: false,
          error: 'Google authentication incomplete. Please try again.',
          lastErrorTime: DateTime.now(),
        );
        return false;
      }

      AppLogger.d('Google Sign-In: Got ID token, signing in with Supabase');

      // Sign in to Supabase with the Google ID token
      final response = await supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      if (response.user != null) {
        // Successfully signed in - create/update user profile
        await _createOrUpdateGoogleUser(response.user!);

        state = state.copyWith(
          isLoading: false,
          isRetrying: false,
          clearError: true,
          retryCount: 0,
        );

        AppLogger.d(
          'Google Sign-In: Successfully signed in user ${response.user!.id}',
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          isRetrying: false,
          error: 'Failed to complete sign-in. Please try again.',
          lastErrorTime: DateTime.now(),
        );

        ErrorRecoveryManager.logAuthenticationError(
          'google_mobile_supabase_no_user',
          'Supabase signInWithIdToken succeeded but no user returned',
          additionalContext: {'user_email': googleUser.email},
        );
        return false;
      }
    } on AuthException catch (e) {
      return await _handleAuthException(e, isRetry);
    } catch (e, stackTrace) {
      // Handle Google Sign-In specific errors
      final errorString = e.toString().toLowerCase();

      if (errorString.contains('sign_in_canceled') ||
          errorString.contains('canceled') ||
          errorString.contains('cancelled')) {
        state = state.copyWith(
          isLoading: false,
          isRetrying: false,
          error: 'Sign-in cancelled. Please try again when ready.',
          lastErrorTime: DateTime.now(),
        );
        return false;
      }

      if (errorString.contains('network') ||
          errorString.contains('connection')) {
        state = state.copyWith(
          isLoading: false,
          isRetrying: false,
          error: 'Network error. Please check your connection and try again.',
          lastErrorTime: DateTime.now(),
        );
        return false;
      }

      if (errorString.contains('apiexception') ||
          errorString.contains('api exception') ||
          errorString.contains('10:')) {
        // Error code 10 usually means developer error (wrong SHA-1 or package name)
        AppLogger.e('Google Sign-In API Exception: $e');

        ErrorRecoveryManager.logAuthenticationError(
          'google_mobile_api_exception',
          e,
          additionalContext: {
            'stack_trace': stackTrace.toString(),
            'error_type': e.runtimeType.toString(),
          },
        );

        state = state.copyWith(
          isLoading: false,
          isRetrying: false,
          error: 'Google Sign-In configuration error. Please contact support.',
          lastErrorTime: DateTime.now(),
        );
        return false;
      }

      // Fall through to generic error handler
      return await _handleGenericError(e, stackTrace, isRetry);
    }
  }

  /// Handle OAuth initiation failure with retry logic
  Future<bool> _handleOAuthInitiationFailure(
    String redirectUrl,
    bool isRetry,
  ) async {
    final errorMessage = 'Failed to initiate Google sign-in. Please try again.';

    // Log OAuth initiation failure
    ErrorRecoveryManager.logAuthenticationError(
      'google_oauth_initiation_failed',
      'OAuth initiation returned false',
      additionalContext: {
        'redirect_url': redirectUrl,
        'retry_count': state.retryCount,
        'is_retry': isRetry,
      },
    );

    // Check if we should retry
    if (state.canRetry && _isRetriableError('oauth_initiation_failed')) {
      return await _attemptRetry();
    }

    state = state.copyWith(
      isLoading: false,
      isRetrying: false,
      error: errorMessage,
      lastErrorTime: DateTime.now(),
    );
    return false;
  }

  /// Handle AuthException with enhanced error messages and retry logic
  Future<bool> _handleAuthException(AuthException e, bool isRetry) async {
    final errorMessage = _getEnhancedGoogleAuthErrorMessage(e);

    // Log Google OAuth exception with context
    ErrorRecoveryManager.logAuthenticationError(
      'google_oauth_auth_exception',
      e,
      additionalContext: {
        'error_message': e.message,
        'status_code': e.statusCode,
        'redirect_url': Uri.base.origin,
        'retry_count': state.retryCount,
        'is_retry': isRetry,
      },
    );

    // Check if we should retry for transient failures
    if (state.canRetry && _isRetriableAuthException(e)) {
      return await _attemptRetry();
    }

    state = state.copyWith(
      isLoading: false,
      isRetrying: false,
      error: errorMessage,
      lastErrorTime: DateTime.now(),
    );
    return false;
  }

  /// Handle generic errors including JavaScript errors
  Future<bool> _handleGenericError(
    dynamic e,
    StackTrace stackTrace,
    bool isRetry,
  ) async {
    // Check if this is a JavaScript error
    if (_isJavaScriptError(e)) {
      ErrorRecoveryManager.handleJavaScriptError(
        e,
        context: 'google_oauth_flow',
      );
    }

    final errorMessage = _getEnhancedGenericErrorMessage(e);

    // Log unexpected Google OAuth error with full context
    ErrorRecoveryManager.logAuthenticationError(
      'google_oauth_unexpected_error',
      e,
      additionalContext: {
        'stack_trace': stackTrace.toString(),
        'error_type': e.runtimeType.toString(),
        'error_string': e.toString(),
        'redirect_url': Uri.base.origin,
        'retry_count': state.retryCount,
        'is_retry': isRetry,
        'is_javascript_error': _isJavaScriptError(e),
      },
    );

    // Check if we should retry for transient failures
    if (state.canRetry && _isRetriableGenericError(e)) {
      return await _attemptRetry();
    }

    state = state.copyWith(
      isLoading: false,
      isRetrying: false,
      error: errorMessage,
      lastErrorTime: DateTime.now(),
    );
    return false;
  }

  /// Attempt retry with exponential backoff
  Future<bool> _attemptRetry() async {
    final newRetryCount = state.retryCount + 1;
    state = state.copyWith(retryCount: newRetryCount);

    // Exponential backoff: 2s, 4s, 8s
    final delay = Duration(seconds: retryDelay.inSeconds * newRetryCount);
    await Future.delayed(delay);

    return await _signInWithGoogleInternal(isRetry: true);
  }

  /// Check if an error is retriable
  bool _isRetriableError(String errorType) {
    const retriableErrors = [
      'oauth_initiation_failed',
      'network_error',
      'timeout_error',
      'javascript_error',
    ];
    return retriableErrors.contains(errorType);
  }

  /// Check if an AuthException is retriable
  bool _isRetriableAuthException(AuthException e) {
    final message = e.message.toLowerCase();
    return message.contains('network') ||
        message.contains('timeout') ||
        message.contains('temporary') ||
        message.contains('unavailable') ||
        e.statusCode == null || // Network issues often have no status code
        (e.statusCode != null &&
            _isServerError(e.statusCode!)); // Server errors
  }

  /// Check if a generic error is retriable
  bool _isRetriableGenericError(dynamic e) {
    final errorString = e.toString().toLowerCase();
    return errorString.contains('network') ||
        errorString.contains('timeout') ||
        errorString.contains('temporary') ||
        errorString.contains('unavailable') ||
        _isJavaScriptError(e);
  }

  /// Check if an error is a JavaScript error
  bool _isJavaScriptError(dynamic e) {
    final errorString = e.toString().toLowerCase();
    return errorString.contains('javascript') ||
        errorString.contains('script') ||
        errorString.contains('xmlhttprequest') ||
        errorString.contains('cors') ||
        errorString.contains('popup') ||
        errorString.contains('blocked') ||
        e.runtimeType.toString().contains('JS') ||
        e.runtimeType.toString().contains('JavaScript');
  }

  /// Get enhanced user-friendly error message for Google OAuth failures
  String _getEnhancedGoogleAuthErrorMessage(AuthException exception) {
    final message = exception.message.toLowerCase();
    final retryInfo = state.canRetry ? ' We\'ll retry automatically.' : '';

    if (message.contains('user cancelled') || message.contains('cancelled')) {
      return 'Sign-in cancelled. Please try again when ready.';
    } else if (message.contains('network') || message.contains('timeout')) {
      return 'Network connection issue. Please check your internet connection.$retryInfo';
    } else if (message.contains('redirect') || message.contains('uri')) {
      return 'OAuth configuration error. Please contact support if this persists.';
    } else if (message.contains('invalid_client') ||
        message.contains('client')) {
      return 'Google OAuth configuration error. Please contact support.';
    } else if (message.contains('popup') || message.contains('blocked')) {
      return 'Popup was blocked by your browser. Please allow popups for this site and try again.';
    } else if (message.contains('cors')) {
      return 'Browser security restriction. Please refresh the page and try again.';
    } else if (message.contains('access_denied')) {
      return 'Access denied by Google. Please try again or check your Google account permissions.';
    } else if (message.contains('invalid_request')) {
      return 'Invalid OAuth request. Please refresh the page and try again.';
    } else if (message.contains('temporarily_unavailable') ||
        message.contains('server_error')) {
      return 'Google\'s servers are temporarily unavailable. Please try again in a moment.$retryInfo';
    } else if (exception.statusCode != null &&
        _isServerError(exception.statusCode!)) {
      return 'Server error occurred. Please try again in a moment.$retryInfo';
    } else {
      return 'Google sign-in failed. Please try again or use email login.$retryInfo';
    }
  }

  /// Get enhanced user-friendly error message for generic Google OAuth errors
  String _getEnhancedGenericErrorMessage(dynamic error) {
    final errorString = error.toString().toLowerCase();
    final retryInfo = state.canRetry ? ' We\'ll retry automatically.' : '';

    if (errorString.contains('xmlhttprequest') ||
        errorString.contains('cors')) {
      return 'Browser security restriction. Please refresh the page and try again.';
    } else if (errorString.contains('popup') ||
        errorString.contains('blocked')) {
      return 'Popup was blocked. Please allow popups for this site and try again.';
    } else if (errorString.contains('network') ||
        errorString.contains('timeout')) {
      return 'Network connection issue. Please check your internet connection.$retryInfo';
    } else if (errorString.contains('javascript') ||
        errorString.contains('script')) {
      return 'Browser compatibility issue. Please refresh the page or try a different browser.$retryInfo';
    } else if (errorString.contains('memory') ||
        errorString.contains('resources')) {
      return 'Browser resource issue. Please close other tabs and try again.';
    } else if (errorString.contains('permission') ||
        errorString.contains('denied')) {
      return 'Permission denied. Please check your browser settings and try again.';
    } else {
      return 'An unexpected error occurred. Please refresh the page and try again.$retryInfo';
    }
  }

  Future<void> handleOAuthCallback() async {
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      if (user != null) {
        // Create or update user profile for Google sign-in
        await _createOrUpdateGoogleUser(user);

        // Clear any previous errors on successful callback
        state = state.copyWith(
          clearError: true,
          retryCount: 0,
          isRetrying: false,
        );
      } else {
        final errorMessage =
            'Authentication incomplete. Please try signing in again.';
        state = state.copyWith(
          error: errorMessage,
          lastErrorTime: DateTime.now(),
        );

        // Log OAuth callback with no user
        ErrorRecoveryManager.logAuthenticationError(
          'oauth_callback_no_user',
          'OAuth callback processed but no current user found',
          additionalContext: {
            'callback_time': DateTime.now().toIso8601String(),
            'retry_count': state.retryCount,
          },
        );
      }
    } catch (e, stackTrace) {
      // Check if this is a JavaScript error during callback processing
      if (_isJavaScriptError(e)) {
        ErrorRecoveryManager.handleJavaScriptError(
          e,
          context: 'oauth_callback_processing',
        );
      }

      final errorMessage = _getCallbackErrorMessage(e);
      state = state.copyWith(
        error: errorMessage,
        lastErrorTime: DateTime.now(),
      );

      // Log OAuth callback error with full context
      ErrorRecoveryManager.logAuthenticationError(
        'oauth_callback_error',
        e,
        additionalContext: {
          'stack_trace': stackTrace.toString(),
          'error_type': e.runtimeType.toString(),
          'callback_time': DateTime.now().toIso8601String(),
          'is_javascript_error': _isJavaScriptError(e),
          'retry_count': state.retryCount,
        },
      );
    }
  }

  /// Get user-friendly error message for OAuth callback errors
  String _getCallbackErrorMessage(dynamic error) {
    if (_isJavaScriptError(error)) {
      return 'Browser compatibility issue during sign-in. Please refresh the page and try again.';
    }

    final errorString = error.toString().toLowerCase();
    if (errorString.contains('network') || errorString.contains('timeout')) {
      return 'Network error during sign-in completion. Please try again.';
    } else if (errorString.contains('permission') ||
        errorString.contains('denied')) {
      return 'Permission error during sign-in. Please check your browser settings.';
    } else {
      return 'Failed to complete sign-in. Please try again.';
    }
  }

  Future<void> _createOrUpdateGoogleUser(User supabaseUser) async {
    try {
      final userViewModel = ref.read(userViewModelProvider);
      var userProfile = await userViewModel.getUser(supabaseUser.id);

      if (userProfile == null) {
        // New Google user - create profile
        userProfile = custom.User(
          id: supabaseUser.id,
          email: supabaseUser.email ?? '',
          fullName:
              supabaseUser.userMetadata?['full_name']?.toString() ??
              supabaseUser.userMetadata?['name']?.toString() ??
              'Google User',
          phone: '', // Default empty for Google users
          address: '', // Default empty for Google users
          createdAt: DateTime.now(),
          role: 'customer',
          lastLogin: DateTime.now(),
        );
        await userViewModel.createUser(userProfile);

        // Log successful user creation
        ErrorRecoveryManager.logAuthenticationError(
          'google_user_profile_created',
          'New Google user profile created successfully',
          additionalContext: {
            'user_id': supabaseUser.id,
            'email': supabaseUser.email ?? 'no_email',
            'full_name': userProfile.fullName,
          },
        );
      } else {
        // Existing user - update last login
        final updatedUser = userProfile.copyWith(lastLogin: DateTime.now());
        await userViewModel.updateUser(updatedUser);

        // Log successful user update
        ErrorRecoveryManager.logAuthenticationError(
          'google_user_profile_updated',
          'Existing Google user profile updated successfully',
          additionalContext: {
            'user_id': supabaseUser.id,
            'email': supabaseUser.email ?? 'no_email',
            'last_login': DateTime.now().toIso8601String(),
          },
        );
      }
    } catch (e, stackTrace) {
      // Log user profile creation/update error
      ErrorRecoveryManager.logAuthenticationError(
        'google_user_profile_error',
        e,
        additionalContext: {
          'user_id': supabaseUser.id,
          'email': supabaseUser.email ?? 'no_email',
          'stack_trace': stackTrace.toString(),
          'error_type': e.runtimeType.toString(),
        },
      );

      // Re-throw to let caller handle the error appropriately
      rethrow;
    }
  }

  /// Manually retry the Google OAuth sign-in process
  Future<bool> retrySignIn() async {
    if (!state.canRetry) {
      return false;
    }
    return await _signInWithGoogleInternal(isRetry: true);
  }

  /// Clear the current error state
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Reset the retry count (useful after successful operations)
  void resetRetryCount() {
    state = state.copyWith(retryCount: 0, isRetrying: false);
  }

  /// Helper method to check if a status code represents a server error
  bool _isServerError(dynamic statusCode) {
    if (statusCode is int) {
      return statusCode >= 500;
    } else if (statusCode is String) {
      final code = int.tryParse(statusCode);
      return code != null && code >= 500;
    }
    return false;
  }
}

final googleAuthProvider =
    StateNotifierProvider<GoogleAuthNotifier, GoogleAuthState>(
      (ref) => GoogleAuthNotifier(ref),
    );

// Email Verification Handler
class EmailVerificationHandler {
  final Ref ref;

  EmailVerificationHandler(this.ref);

  Future<void> handleEmailVerification() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user != null && user.emailConfirmedAt != null) {
      final userViewModel = ref.read(userViewModelProvider);
      var userProfile = await userViewModel.getUser(user.id);

      if (userProfile == null) {
        userProfile = custom.User(
          id: user.id,
          email: user.email ?? '',
          fullName: user.userMetadata?['full_name']?.toString() ?? '',
          phone: user.userMetadata?['phone']?.toString() ?? '',
          address: user.userMetadata?['address']?.toString() ?? '',
          createdAt: DateTime.now(),
          role: 'customer',
          lastLogin: DateTime.now(),
        );
        await userViewModel.createUser(userProfile);
        // Remove: ref.read(currentUserProvider.notifier).state = userProfile;
      }
    }
  }
}

final logoutProvider = Provider(
  (ref) => () async {
    await Supabase.instance.client.auth.signOut();
    // Remove: ref.read(currentUserProvider.notifier).state = null;
    // authStateProvider will trigger currentUserProvider to update to null
  },
);

final emailVerificationHandlerProvider = Provider((ref) {
  return EmailVerificationHandler(ref);
});

// Forgot Password Providers
class ForgotPasswordFormState {
  final String email;
  final bool isLoading;
  final String? error;
  final bool isSuccess;
  final int cooldownTime;

  ForgotPasswordFormState({
    this.email = '',
    this.isLoading = false,
    this.error,
    this.isSuccess = false,
    this.cooldownTime = 0,
  });

  ForgotPasswordFormState copyWith({
    String? email,
    bool? isLoading,
    String? error,
    bool? isSuccess,
    int? cooldownTime,
    bool clearError = false,
  }) {
    return ForgotPasswordFormState(
      email: email ?? this.email,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      isSuccess: isSuccess ?? this.isSuccess,
      cooldownTime: cooldownTime ?? this.cooldownTime,
    );
  }
}

class ForgotPasswordFormNotifier
    extends StateNotifier<ForgotPasswordFormState> {
  final Ref ref;

  ForgotPasswordFormNotifier(this.ref) : super(ForgotPasswordFormState());

  void setEmail(String email) {
    state = state.copyWith(email: email, clearError: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void startCooldown() {
    state = state.copyWith(cooldownTime: 60); // 60 seconds cooldown
    _startCooldownTimer();
  }

  void _startCooldownTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && state.cooldownTime > 0) {
        state = state.copyWith(cooldownTime: state.cooldownTime - 1);
        _startCooldownTimer();
      }
    });
  }

  Future<bool> sendResetEmail() async {
    final email = state.email.trim();

    // Email validation
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (email.isEmpty || !emailRegex.hasMatch(email)) {
      state = state.copyWith(error: 'Please enter a valid email address');
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final supabase = Supabase.instance.client;
      final baseUrl =
          Uri.base.origin.endsWith('/')
              ? Uri.base.origin.substring(0, Uri.base.origin.length - 1)
              : Uri.base.origin;
      final redirectUrl = '$baseUrl/reset-password';

      await supabase.auth.resetPasswordForEmail(email, redirectTo: redirectUrl);

      state = state.copyWith(isLoading: false, isSuccess: true);
      startCooldown();
      return true;
    } on AuthException catch (e) {
      final errorMessage = _getForgotPasswordErrorMessage(e);

      // Start cooldown for rate limit errors
      if (e.message.toLowerCase().contains('over_email_send_rate_limit') ||
          e.message.toLowerCase().contains('429')) {
        startCooldown();
      }

      state = state.copyWith(isLoading: false, error: errorMessage);

      // Log forgot password exception with context
      _handleAuthStateError(
        'forgot_password_auth_exception',
        e,
        additionalContext: {
          'email': email,
          'error_message': e.message,
          'status_code': e.statusCode,
        },
      );
      return false;
    } catch (e, stackTrace) {
      final errorMessage = 'An unexpected error occurred. Please try again.';
      state = state.copyWith(isLoading: false, error: errorMessage);

      // Log unexpected forgot password error with full context
      _handleAuthStateError(
        'forgot_password_unexpected_error',
        e,
        additionalContext: {
          'email': email,
          'stack_trace': stackTrace.toString(),
          'error_type': e.runtimeType.toString(),
        },
      );
      return false;
    }
  }

  /// Get user-friendly error message for forgot password failures
  String _getForgotPasswordErrorMessage(AuthException exception) {
    final message = exception.message.toLowerCase();

    if (message.contains('over_email_send_rate_limit') ||
        message.contains('429') ||
        message.contains('rate_limit')) {
      return 'Too many requests. Please wait a moment before trying again.';
    } else if (message.contains('user not found') ||
        message.contains('email not found')) {
      return 'No account found with this email address. Please check your email or create a new account.';
    } else if (message.contains('invalid email') ||
        message.contains('invalid_email')) {
      return 'Please enter a valid email address.';
    } else if (message.contains('network') || message.contains('timeout')) {
      return 'Network connection issue. Please check your internet connection and try again.';
    } else if (message.contains('service_unavailable') ||
        message.contains('temporarily_unavailable')) {
      return 'Email service is temporarily unavailable. Please try again in a few minutes.';
    } else if (message.contains('smtp') || message.contains('mail')) {
      return 'Email delivery issue. Please verify your email address and try again.';
    } else {
      return 'Unable to send reset email. Please check your email address and try again.';
    }
  }
}

final forgotPasswordFormProvider =
    StateNotifierProvider<ForgotPasswordFormNotifier, ForgotPasswordFormState>(
      (ref) => ForgotPasswordFormNotifier(ref),
    );

// Reset Password Providers
class ResetPasswordFormState {
  final String newPassword;
  final String confirmPassword;
  final bool isLoading;
  final String? error;
  final bool isSuccess;
  final bool isTokenValid;

  ResetPasswordFormState({
    this.newPassword = '',
    this.confirmPassword = '',
    this.isLoading = false,
    this.error,
    this.isSuccess = false,
    this.isTokenValid = true,
  });

  ResetPasswordFormState copyWith({
    String? newPassword,
    String? confirmPassword,
    bool? isLoading,
    String? error,
    bool? isSuccess,
    bool? isTokenValid,
    bool clearError = false,
  }) {
    return ResetPasswordFormState(
      newPassword: newPassword ?? this.newPassword,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      isSuccess: isSuccess ?? this.isSuccess,
      isTokenValid: isTokenValid ?? this.isTokenValid,
    );
  }
}

class ResetPasswordFormNotifier extends StateNotifier<ResetPasswordFormState> {
  final Ref ref;

  ResetPasswordFormNotifier(this.ref) : super(ResetPasswordFormState());

  void setNewPassword(String password) {
    state = state.copyWith(newPassword: password, clearError: true);
  }

  void setConfirmPassword(String password) {
    state = state.copyWith(confirmPassword: password, clearError: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void validateToken(String? token) {
    if (token == null || token.isEmpty) {
      state = state.copyWith(
        isTokenValid: false,
        error:
            'No reset token found in URL. Please request a new password reset link.',
      );
    } else {
      // Reset to valid state for non-empty tokens
      state = state.copyWith(isTokenValid: true, clearError: true);
    }
  }

  Future<bool> resetPassword(String? token) async {
    if (token == null || token.isEmpty) {
      state = state.copyWith(
        error: 'Invalid reset token. Please request a new reset link.',
      );
      return false;
    }

    // Password validation
    if (state.newPassword.isEmpty || state.newPassword.length < 6) {
      state = state.copyWith(error: 'Password must be at least 6 characters');
      return false;
    }

    if (state.newPassword != state.confirmPassword) {
      state = state.copyWith(error: 'Passwords do not match');
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final supabase = Supabase.instance.client;

      // Use Supabase's built-in password reset functionality
      final response = await supabase.auth.updateUser(
        UserAttributes(password: state.newPassword),
      );

      if (response.user != null) {
        state = state.copyWith(isLoading: false, isSuccess: true);
        return true;
      } else {
        throw Exception('Failed to update password');
      }
    } on AuthException catch (e) {
      final errorMessage = _getResetPasswordErrorMessage(e);
      state = state.copyWith(isLoading: false, error: errorMessage);

      // Log reset password exception with context
      _handleAuthStateError(
        'reset_password_auth_exception',
        e,
        additionalContext: {
          'error_message': e.message,
          'status_code': e.statusCode,
          'token_provided': token.isNotEmpty,
        },
      );
      return false;
    } catch (e, stackTrace) {
      final errorMessage = 'An unexpected error occurred. Please try again.';
      state = state.copyWith(isLoading: false, error: errorMessage);

      // Log unexpected reset password error with full context
      _handleAuthStateError(
        'reset_password_unexpected_error',
        e,
        additionalContext: {
          'stack_trace': stackTrace.toString(),
          'error_type': e.runtimeType.toString(),
          'token_provided': token.isNotEmpty,
        },
      );
      return false;
    }
  }

  /// Get user-friendly error message for reset password failures
  String _getResetPasswordErrorMessage(AuthException exception) {
    final message = exception.message.toLowerCase();

    if (message.contains('unauthorized') ||
        message.contains('expired') ||
        message.contains('invalid token') ||
        message.contains('token_expired')) {
      return 'Your reset link has expired or is invalid. Please request a new reset link.';
    } else if (message.contains('weak_password') ||
        message.contains('password_too_weak')) {
      return 'Password is too weak. Please choose a stronger password with at least 6 characters, including letters and numbers.';
    } else if (message.contains('same_password') ||
        message.contains('password_unchanged')) {
      return 'Please choose a different password from your current one.';
    } else if (message.contains('rate_limit') ||
        message.contains('too_many_requests')) {
      return 'Too many password reset attempts. Please wait a few minutes before trying again.';
    } else if (message.contains('network') || message.contains('timeout')) {
      return 'Network connection issue. Please check your internet connection and try again.';
    } else if (message.contains('session') || message.contains('auth')) {
      return 'Authentication session expired. Please request a new reset link.';
    } else {
      return 'Unable to reset password. Please request a new reset link or contact support.';
    }
  }
}

final resetPasswordFormProvider =
    StateNotifierProvider<ResetPasswordFormNotifier, ResetPasswordFormState>(
      (ref) => ResetPasswordFormNotifier(ref),
    );

// Enhanced error handling function for authentication state management
void _handleAuthStateError(
  String operation,
  dynamic error, {
  Map<String, dynamic>? additionalContext,
}) {
  // Use ErrorRecoveryManager for comprehensive error handling
  ErrorRecoveryManager.logAuthenticationError(
    operation,
    error,
    additionalContext: additionalContext,
  );

  // For critical authentication errors, ensure graceful degradation
  if (error is AuthException) {
    final classification = ErrorRecoveryManager.classifyError(error);
    final strategy = ErrorRecoveryManager.getRecoveryStrategy(classification);

    // Execute recovery strategy asynchronously to avoid blocking
    Future.microtask(() async {
      try {
        await ErrorRecoveryManager.executeRecoveryStrategy(
          strategy,
          context: additionalContext,
        );
      } catch (recoveryError) {
        // If recovery fails, log it but don't throw to maintain stability
        ErrorRecoveryManager.logAuthenticationError(
          'recovery_strategy_execution',
          recoveryError,
          additionalContext: {
            'original_operation': operation,
            'original_error': error.toString(),
            'strategy': strategy.toString(),
          },
        );
      }
    });
  }
}
