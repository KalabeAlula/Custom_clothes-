import 'package:custom_ware_clothes/Provider/view_model_provider.dart'
    show userViewModelProvider;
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
      // More robust handling of the auth state change event
      final user = event.session?.user;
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
      
      print('Supabase client auth available: ${supabase.auth != null}');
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
      state = state.copyWith(isLoading: false, error: 'Auth Error: ${e.message}');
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
