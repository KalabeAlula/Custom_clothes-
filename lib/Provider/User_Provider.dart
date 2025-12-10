import 'package:custom_ware_clothes/Provider/view_model_provider.dart'
    show userViewModelProvider;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:custom_ware_clothes/model/user.dart' as custom;

// Current User Provider
final currentUserProvider = FutureProvider<custom.User?>((ref) async {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) return null;
  final userViewModel = ref.read(userViewModelProvider);
  return await userViewModel.getUser(authUser.id);
});

// Auth State Provider
final authStateProvider = StreamProvider<User?>((ref) {
  try {
    return Supabase.instance.client.auth.onAuthStateChange.map((event) {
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
            print('Error handling OAuth user profile: $e');
          }
        });
      }

      return user;
    });
  } catch (e) {
    // Handle any potential errors during stream creation
    print('Error in authStateProvider: $e');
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
          state = state.copyWith(
            isLoading: false,
            error: 'Please verify your email before logging in.',
          );
          return false;
        }

        final userId = authResponse.user!.id;
        final userViewModel = ref.read(userViewModelProvider);
        var userProfile = await userViewModel.getUser(userId);

        if (userProfile == null) {
          state = state.copyWith(
            isLoading: false,
            error: 'User profile not found. Please register again.',
          );
          return false;
        }

        final updatedUser = userProfile.copyWith(lastLogin: DateTime.now());
        await userViewModel.updateUser(updatedUser);
        // Remove: ref.read(currentUserProvider.notifier).state = updatedUser;
        // FutureProvider updates automatically via authStateProvider
        state = state.copyWith(isLoading: false);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Login failed: Unknown error',
        );
        return false;
      }
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'An unexpected error occurred.',
      );
      return false;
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
      print('Starting registration for: ${state.email}');
      final supabase = Supabase.instance.client;

      print('Supabase client auth available: ${supabase.auth}');
      print('Calling signUp...');

      final authResponse = await supabase.auth.signUp(
        email: state.email,
        password: state.password,
        data: {
          'full_name': state.fullName,
          'phone': state.phone,
          'address': state.address,
        },
      );

      print('SignUp response received');
      print('User: ${authResponse.user?.id}');
      print('Session: ${authResponse.session?.accessToken != null}');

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
      print('AuthException during registration:');
      print('Message: ${e.message}');
      print('Status Code: ${e.statusCode}');
      state = state.copyWith(
        isLoading: false,
        error: 'Auth Error: ${e.message}',
      );
      return false;
    } catch (e, stackTrace) {
      print('Unexpected error during registration:');
      print('Error: $e');
      print('Stack trace: $stackTrace');
      state = state.copyWith(
        isLoading: false,
        error: 'An unexpected error occurred: $e',
      );
      return false;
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

  GoogleAuthState({this.isLoading = false, this.error});

  GoogleAuthState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return GoogleAuthState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class GoogleAuthNotifier extends StateNotifier<GoogleAuthState> {
  final Ref ref;

  GoogleAuthNotifier(this.ref) : super(GoogleAuthState());

  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      print('DEBUG: Starting Google OAuth flow');
      final supabase = Supabase.instance.client;

      print('DEBUG: Supabase client initialized: ${supabase.auth}');
      print('DEBUG: Current user: ${supabase.auth.currentUser?.email}');

      // Get the current origin for redirect URL
      final currentOrigin = Uri.base.origin;
      final redirectUrl =
          currentOrigin.endsWith('/') ? '${currentOrigin}' : '$currentOrigin/';

      print('DEBUG: Using redirect URL: $redirectUrl');

      // Initiate Google OAuth flow with current origin as redirect URL
      final response = await supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: redirectUrl,
      );

      print('DEBUG: OAuth response: $response');

      if (!response) {
        print('DEBUG: OAuth initiation failed');
        state = state.copyWith(
          isLoading: false,
          error:
              'Failed to initiate Google sign-in. Check console for details.',
        );
        return false;
      }

      print('DEBUG: OAuth flow initiated successfully');
      // OAuth flow initiated successfully
      // The actual authentication happens in the browser
      // authStateProvider will detect the change when user returns
      state = state.copyWith(isLoading: false);
      return true;
    } on AuthException catch (e) {
      print('DEBUG: AuthException: ${e.message}');
      print('DEBUG: AuthException statusCode: ${e.statusCode}');

      String errorMessage;

      // Map Supabase errors to user-friendly messages with debugging info
      if (e.message.toLowerCase().contains('user cancelled')) {
        errorMessage = 'Sign-in cancelled. Please try again.';
      } else if (e.message.toLowerCase().contains('network')) {
        errorMessage =
            'Network error. Please check your connection and try again.';
      } else if (e.message.toLowerCase().contains('redirect')) {
        errorMessage =
            'OAuth configuration error. Check redirect URI settings.';
      } else if (e.message.toLowerCase().contains('invalid_client')) {
        errorMessage =
            'Google OAuth client configuration error. Check Client ID/Secret.';
      } else {
        errorMessage = 'Authentication failed: ${e.message}';
      }

      state = state.copyWith(isLoading: false, error: errorMessage);
      return false;
    } catch (e, stackTrace) {
      print('DEBUG: Unexpected error: $e');
      print('DEBUG: Stack trace: $stackTrace');

      String errorMessage = 'An unexpected error occurred. ';

      // Provide specific guidance based on error type
      if (e.toString().contains('XMLHttpRequest')) {
        errorMessage +=
            'This might be a CORS or network issue. Check browser console.';
      } else if (e.toString().contains('popup')) {
        errorMessage += 'Popup blocked. Please allow popups for this site.';
      } else {
        errorMessage += 'Check browser console for details.';
      }

      state = state.copyWith(isLoading: false, error: errorMessage);
      return false;
    }
  }

  Future<void> handleOAuthCallback() async {
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      if (user != null) {
        // Create or update user profile for Google sign-in
        await _createOrUpdateGoogleUser(user);
      }
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to complete sign-in. Please try again.',
      );
    }
  }

  Future<void> _createOrUpdateGoogleUser(User supabaseUser) async {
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
    } else {
      // Existing user - update last login
      final updatedUser = userProfile.copyWith(lastLogin: DateTime.now());
      await userViewModel.updateUser(updatedUser);
    }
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
      String errorMessage;
      final errorMsg = e.message.toLowerCase();

      if (errorMsg.contains('over_email_send_rate_limit') ||
          errorMsg.contains('429')) {
        errorMessage =
            'Please wait a few seconds before requesting another email.';
        startCooldown();
      } else if (errorMsg.contains('user not found')) {
        errorMessage = 'Email address not found. Please check and try again.';
      } else if (errorMsg.contains('invalid email')) {
        errorMessage = 'Please enter a valid email address.';
      } else {
        errorMessage = 'An error occurred. Please try again later.';
      }

      state = state.copyWith(isLoading: false, error: errorMessage);
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'An unexpected error occurred.',
      );
      return false;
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

  void validateToken(String? token) {
    if (token == null || token.isEmpty) {
      state = state.copyWith(
        isTokenValid: false,
        error:
            'No reset token found in URL. Please request a new password reset link.',
      );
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
      String errorMessage;
      if (e.message.toLowerCase().contains('unauthorized') ||
          e.message.toLowerCase().contains('expired') ||
          e.message.toLowerCase().contains('invalid token')) {
        errorMessage = 'Your reset link has expired. Please request a new one.';
      } else {
        errorMessage =
            'An error occurred. Please try again or request a new reset link.';
      }

      state = state.copyWith(isLoading: false, error: errorMessage);
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'An unexpected error occurred.',
      );
      return false;
    }
  }
}

final resetPasswordFormProvider =
    StateNotifierProvider<ResetPasswordFormNotifier, ResetPasswordFormState>(
      (ref) => ResetPasswordFormNotifier(ref),
    );
