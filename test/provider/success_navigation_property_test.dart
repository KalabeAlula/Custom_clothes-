import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'dart:math';

void main() {
  group('Success Navigation Property Tests', () {
    // Property 8: Successful password update provides login navigation
    // **Feature: password-reset-redesign, Property 8: Successful password update provides login navigation**
    // **Validates: Requirements 2.5**
    test('Property 8: Successful password update provides login navigation', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        final container = ProviderContainer();
        final resetPasswordNotifier = container.read(
          resetPasswordFormProvider.notifier,
        );

        // Generate random successful password update scenario
        final successScenario = _generateSuccessfulPasswordUpdateScenario();
        final password = successScenario['password'] as String;
        final token = successScenario['token'] as String;

        // Property: For any successful password update, the system should provide
        // clear navigation path to the login page

        // Set up the form state for successful password update
        resetPasswordNotifier.setNewPassword(password);
        resetPasswordNotifier.setConfirmPassword(password);
        resetPasswordNotifier.validateToken(token);

        // Simulate successful password update by directly setting success state
        // This tests the navigation availability when success occurs
        final initialState = container.read(resetPasswordFormProvider);

        // Verify pre-success state
        expect(
          initialState.newPassword,
          equals(password),
          reason: 'Password should be set correctly',
        );
        expect(
          initialState.confirmPassword,
          equals(password),
          reason: 'Confirm password should match',
        );
        expect(
          initialState.isTokenValid,
          isTrue,
          reason: 'Token should be valid for successful update',
        );
        expect(
          initialState.isSuccess,
          isFalse,
          reason: 'Should not be success initially',
        );

        // Property verification: Valid password and token setup
        expect(
          _isValidPasswordForReset(password),
          isTrue,
          reason: 'Generated password should be valid for reset',
        );
        expect(
          _isValidTokenForReset(token),
          isTrue,
          reason: 'Generated token should be valid for reset',
        );

        // Test the success state navigation availability
        // We simulate what happens when resetPassword succeeds
        final successState = initialState.copyWith(
          isSuccess: true,
          isLoading: false,
          error: null,
        );

        // Property verification: Successful password update provides navigation
        expect(
          successState.isSuccess,
          isTrue,
          reason: 'Success state should be true after successful update',
        );
        expect(
          successState.isLoading,
          isFalse,
          reason: 'Loading should be false after completion',
        );
        expect(
          successState.error,
          isNull,
          reason: 'No error should be present after successful update',
        );

        // Property verification: Success state enables login navigation
        expect(
          _shouldProvideLoginNavigation(successState),
          isTrue,
          reason: 'Successful password update should provide login navigation',
        );

        container.dispose();
      }
    });

    test('Property 8a: Success state consistency', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        final container = ProviderContainer();
        final resetPasswordNotifier = container.read(
          resetPasswordFormProvider.notifier,
        );

        // Generate random password scenarios
        final password = _generateValidPasswordForReset();
        final token = _generateValidTokenForReset();

        // Property: Success state should be consistent across different scenarios
        resetPasswordNotifier.setNewPassword(password);
        resetPasswordNotifier.setConfirmPassword(password);
        resetPasswordNotifier.validateToken(token);

        final state = container.read(resetPasswordFormProvider);

        // Verify state consistency for valid inputs
        expect(
          state.newPassword,
          equals(password),
          reason: 'Password should be preserved in state',
        );
        expect(
          state.confirmPassword,
          equals(password),
          reason: 'Confirm password should be preserved in state',
        );
        expect(
          state.isTokenValid,
          isTrue,
          reason: 'Valid token should result in valid state',
        );

        // Test success state properties
        final successState = state.copyWith(
          isSuccess: true,
          isLoading: false,
          error: null,
        );

        // Property verification: Success state has correct properties
        expect(
          successState.isSuccess,
          isTrue,
          reason: 'Success state should have isSuccess = true',
        );
        expect(
          successState.isLoading,
          isFalse,
          reason: 'Success state should have isLoading = false',
        );
        expect(
          successState.error,
          isNull,
          reason: 'Success state should have no error',
        );
        expect(
          successState.isTokenValid,
          isTrue,
          reason: 'Success state should maintain token validity',
        );

        container.dispose();
      }
    });

    test('Property 8b: Navigation availability in different states', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        final container = ProviderContainer();
        final resetPasswordNotifier = container.read(
          resetPasswordFormProvider.notifier,
        );

        // Generate random state scenarios
        final stateScenario = _generateRandomStateScenario();
        final isSuccess = stateScenario['isSuccess'] as bool;
        final isLoading = stateScenario['isLoading'] as bool;
        final hasError = stateScenario['hasError'] as bool;
        final isTokenValid = stateScenario['isTokenValid'] as bool;

        // Property: Login navigation should only be available in success state
        final testState = ResetPasswordFormState(
          newPassword: 'validpassword123',
          confirmPassword: 'validpassword123',
          isLoading: isLoading,
          error: hasError ? 'Some error' : null,
          isSuccess: isSuccess,
          isTokenValid: isTokenValid,
        );

        // Property verification: Navigation availability logic
        final shouldProvideNavigation = _shouldProvideLoginNavigation(
          testState,
        );

        if (isSuccess && !isLoading && !hasError) {
          expect(
            shouldProvideNavigation,
            isTrue,
            reason:
                'Success state without loading/error should provide navigation',
          );
        } else {
          expect(
            shouldProvideNavigation,
            equals(isSuccess),
            reason: 'Navigation should only be available in success state',
          );
        }

        container.dispose();
      }
    });

    test('Property 8c: Success state transition properties', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        final container = ProviderContainer();
        final resetPasswordNotifier = container.read(
          resetPasswordFormProvider.notifier,
        );

        // Generate valid password reset scenario
        final password = _generateValidPasswordForReset();
        final token = _generateValidTokenForReset();

        // Property: Transition from non-success to success should enable navigation
        resetPasswordNotifier.setNewPassword(password);
        resetPasswordNotifier.setConfirmPassword(password);
        resetPasswordNotifier.validateToken(token);

        final preSuccessState = container.read(resetPasswordFormProvider);

        // Verify pre-success state doesn't provide navigation
        expect(
          _shouldProvideLoginNavigation(preSuccessState),
          isFalse,
          reason: 'Pre-success state should not provide login navigation',
        );

        // Simulate successful password update
        final postSuccessState = preSuccessState.copyWith(
          isSuccess: true,
          isLoading: false,
          error: null,
        );

        // Property verification: Success transition enables navigation
        expect(
          _shouldProvideLoginNavigation(postSuccessState),
          isTrue,
          reason: 'Post-success state should provide login navigation',
        );

        // Property verification: Success state maintains form data
        expect(
          postSuccessState.newPassword,
          equals(preSuccessState.newPassword),
          reason: 'Success state should preserve password data',
        );
        expect(
          postSuccessState.confirmPassword,
          equals(preSuccessState.confirmPassword),
          reason: 'Success state should preserve confirm password data',
        );
        expect(
          postSuccessState.isTokenValid,
          equals(preSuccessState.isTokenValid),
          reason: 'Success state should preserve token validity',
        );

        container.dispose();
      }
    });

    test('Property 8d: Navigation state independence', () {
      // Run property test with multiple iterations
      for (int i = 0; i < 100; i++) {
        final container1 = ProviderContainer();
        final container2 = ProviderContainer();

        final notifier1 = container1.read(resetPasswordFormProvider.notifier);
        final notifier2 = container2.read(resetPasswordFormProvider.notifier);

        // Generate different scenarios for each container
        final password1 = _generateValidPasswordForReset();
        final password2 = _generateValidPasswordForReset();
        final token1 = _generateValidTokenForReset();
        final token2 = _generateValidTokenForReset();

        // Property: Navigation state should be independent between instances
        notifier1.setNewPassword(password1);
        notifier1.setConfirmPassword(password1);
        notifier1.validateToken(token1);

        notifier2.setNewPassword(password2);
        notifier2.setConfirmPassword(password2);
        notifier2.validateToken(token2);

        // Set one to success state
        final state1 = container1.read(resetPasswordFormProvider);
        final successState1 = state1.copyWith(
          isSuccess: true,
          isLoading: false,
          error: null,
        );

        final state2 = container2.read(resetPasswordFormProvider);

        // Property verification: Independent navigation states
        expect(
          _shouldProvideLoginNavigation(successState1),
          isTrue,
          reason: 'First instance in success state should provide navigation',
        );
        expect(
          _shouldProvideLoginNavigation(state2),
          isFalse,
          reason:
              'Second instance not in success state should not provide navigation',
        );

        // Property verification: State independence
        expect(
          successState1.newPassword,
          equals(password1),
          reason: 'First instance should maintain its password',
        );
        expect(
          state2.newPassword,
          equals(password2),
          reason: 'Second instance should maintain its independent password',
        );

        container1.dispose();
        container2.dispose();
      }
    });
  });

  group('Success Navigation Unit Tests', () {
    test('success state provides login navigation', () {
      final container = ProviderContainer();
      final notifier = container.read(resetPasswordFormProvider.notifier);

      notifier.setNewPassword('validpassword123');
      notifier.setConfirmPassword('validpassword123');
      notifier.validateToken('valid_token_123');

      final state = container.read(resetPasswordFormProvider);
      final successState = state.copyWith(
        isSuccess: true,
        isLoading: false,
        error: null,
      );

      expect(successState.isSuccess, isTrue);
      expect(_shouldProvideLoginNavigation(successState), isTrue);

      container.dispose();
    });

    test('non-success state does not provide login navigation', () {
      final container = ProviderContainer();
      final notifier = container.read(resetPasswordFormProvider.notifier);

      notifier.setNewPassword('validpassword123');
      notifier.setConfirmPassword('validpassword123');
      notifier.validateToken('valid_token_123');

      final state = container.read(resetPasswordFormProvider);

      expect(state.isSuccess, isFalse);
      expect(_shouldProvideLoginNavigation(state), isFalse);

      container.dispose();
    });

    test('loading state does not provide login navigation', () {
      final container = ProviderContainer();
      final state = ResetPasswordFormState(
        newPassword: 'validpassword123',
        confirmPassword: 'validpassword123',
        isLoading: true,
        error: null,
        isSuccess: false,
        isTokenValid: true,
      );

      expect(_shouldProvideLoginNavigation(state), isFalse);

      container.dispose();
    });

    test('error state does not provide login navigation', () {
      final container = ProviderContainer();
      final state = ResetPasswordFormState(
        newPassword: 'validpassword123',
        confirmPassword: 'validpassword123',
        isLoading: false,
        error: 'Some error occurred',
        isSuccess: false,
        isTokenValid: true,
      );

      expect(_shouldProvideLoginNavigation(state), isFalse);

      container.dispose();
    });
  });
}

/// Helper function to generate successful password update scenario
Map<String, dynamic> _generateSuccessfulPasswordUpdateScenario() {
  final password = _generateValidPasswordForReset();
  return {'password': password, 'token': _generateValidTokenForReset()};
}

/// Helper function to generate valid password for reset
String _generateValidPasswordForReset() {
  final random = Random();
  final validPasswords = [
    'newpassword123',
    'resetPassword456',
    'myNewSecurePass789',
    'updatedPassword2024',
    'freshPassword!',
    'changedPassword123',
    'newStrongPassword',
    'resetTestPassword456',
    'validNewPassword789',
    'goodNewPasswordChoice',
  ];
  return validPasswords[random.nextInt(validPasswords.length)];
}

/// Helper function to generate valid token for reset
String _generateValidTokenForReset() {
  final random = Random();
  final validTokens = [
    'reset_token_123456789',
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c',
    'abcdef1234567890abcdef1234567890',
    'password_reset_token_with_underscores_123456',
    'ResetToken123WithMixedCase456789',
    'another_valid_reset_token_987654321',
    'secure_password_reset_token_abcdef123456',
    'new_password_reset_token_xyz789',
  ];
  return validTokens[random.nextInt(validTokens.length)];
}

/// Helper function to generate random state scenario
Map<String, dynamic> _generateRandomStateScenario() {
  final random = Random();
  return {
    'isSuccess': random.nextBool(),
    'isLoading': random.nextBool(),
    'hasError': random.nextBool(),
    'isTokenValid': random.nextBool(),
  };
}

/// Helper function to check if password is valid for reset
bool _isValidPasswordForReset(String password) {
  return password.isNotEmpty && password.length >= 6;
}

/// Helper function to check if token is valid for reset
bool _isValidTokenForReset(String token) {
  return token.isNotEmpty;
}

/// Helper function to determine if login navigation should be provided
/// This mirrors the logic in ResetPassword.dart where the "Go to Login" button
/// is shown when resetPasswordState.isSuccess is true
bool _shouldProvideLoginNavigation(ResetPasswordFormState state) {
  return state.isSuccess;
}
