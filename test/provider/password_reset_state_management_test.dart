import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';

void main() {
  group('ForgotPasswordFormNotifier Unit Tests', () {
    late ProviderContainer container;
    late ForgotPasswordFormNotifier notifier;

    setUp(() {
      container = ProviderContainer();
      notifier = container.read(forgotPasswordFormProvider.notifier);
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state should have default values', () {
      final state = container.read(forgotPasswordFormProvider);

      expect(state.email, equals(''));
      expect(state.isLoading, isFalse);
      expect(state.error, isNull);
      expect(state.isSuccess, isFalse);
      expect(state.cooldownTime, equals(0));
    });

    test('setEmail should update email and clear error', () {
      // Set an initial error
      notifier.state = notifier.state.copyWith(error: 'Some error');

      // Set email
      notifier.setEmail('test@example.com');

      final state = container.read(forgotPasswordFormProvider);
      expect(state.email, equals('test@example.com'));
      expect(state.error, isNull);
    });

    test('clearError should clear error state', () {
      // Set an initial error
      notifier.state = notifier.state.copyWith(error: 'Some error');

      // Clear error
      notifier.clearError();

      final state = container.read(forgotPasswordFormProvider);
      expect(state.error, isNull);
    });

    test('startCooldown should set cooldown time to 60 seconds', () {
      notifier.startCooldown();

      final state = container.read(forgotPasswordFormProvider);
      expect(state.cooldownTime, equals(60));
    });

    test('sendResetEmail should return false for empty email', () async {
      notifier.setEmail('');

      final result = await notifier.sendResetEmail();

      expect(result, isFalse);
      final state = container.read(forgotPasswordFormProvider);
      expect(state.error, equals('Please enter a valid email address'));
      expect(state.isLoading, isFalse);
    });

    test(
      'sendResetEmail should return false for invalid email format',
      () async {
        notifier.setEmail('invalid-email');

        final result = await notifier.sendResetEmail();

        expect(result, isFalse);
        final state = container.read(forgotPasswordFormProvider);
        expect(state.error, equals('Please enter a valid email address'));
        expect(state.isLoading, isFalse);
      },
    );

    test('sendResetEmail should validate email format correctly', () async {
      // Test various invalid email formats
      final invalidEmails = [
        'test',
        'test@',
        '@example.com',
        'test.example.com',
        'test@.com',
        'test@com',
        '',
        ' ',
      ];

      for (final email in invalidEmails) {
        notifier.setEmail(email);
        final result = await notifier.sendResetEmail();

        expect(result, isFalse, reason: 'Email "$email" should be invalid');
        final state = container.read(forgotPasswordFormProvider);
        expect(state.error, equals('Please enter a valid email address'));
      }
    });

    test('sendResetEmail should accept valid email formats', () async {
      // Test various valid email formats
      final validEmails = [
        'test@example.com',
        'user.name@domain.co.uk',
        'test123@test-domain.org',
        'a@b.co',
      ];

      for (final email in validEmails) {
        // Reset state
        container.dispose();
        container = ProviderContainer();
        notifier = container.read(forgotPasswordFormProvider.notifier);

        notifier.setEmail(email);

        // Since we can't mock Supabase easily, we expect this to fail with network error
        // but the email validation should pass
        try {
          await notifier.sendResetEmail();
        } catch (e) {
          // Expected to fail due to no Supabase setup, but email validation passed
        }

        final state = container.read(forgotPasswordFormProvider);
        // Error should not be about email format
        expect(
          state.error?.contains('valid email address'),
          isFalse,
          reason: 'Email "$email" should be considered valid',
        );
      }
    });

    test('state transitions during sendResetEmail', () async {
      notifier.setEmail('test@example.com');

      // Initial state
      var state = container.read(forgotPasswordFormProvider);
      expect(state.isLoading, isFalse);
      expect(state.error, isNull);

      // Start the async operation (will fail due to no Supabase setup)
      final future = notifier.sendResetEmail();

      // Wait for completion
      await future;

      // Should not be loading after completion and should have an error
      state = container.read(forgotPasswordFormProvider);
      expect(state.isLoading, isFalse);
      // We expect an error since Supabase is not initialized
      expect(state.error, isNotNull);
    });
  });

  group('ResetPasswordFormNotifier Unit Tests', () {
    late ProviderContainer container;
    late ResetPasswordFormNotifier notifier;

    setUp(() {
      container = ProviderContainer();
      notifier = container.read(resetPasswordFormProvider.notifier);
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state should have default values', () {
      final state = container.read(resetPasswordFormProvider);

      expect(state.newPassword, equals(''));
      expect(state.confirmPassword, equals(''));
      expect(state.isLoading, isFalse);
      expect(state.error, isNull);
      expect(state.isSuccess, isFalse);
      expect(state.isTokenValid, isTrue);
    });

    test('setNewPassword should update password and clear error', () {
      // Set an initial error
      notifier.state = notifier.state.copyWith(error: 'Some error');

      // Set password
      notifier.setNewPassword('newpassword123');

      final state = container.read(resetPasswordFormProvider);
      expect(state.newPassword, equals('newpassword123'));
      expect(state.error, isNull);
    });

    test(
      'setConfirmPassword should update confirm password and clear error',
      () {
        // Set an initial error
        notifier.state = notifier.state.copyWith(error: 'Some error');

        // Set confirm password
        notifier.setConfirmPassword('confirmpassword123');

        final state = container.read(resetPasswordFormProvider);
        expect(state.confirmPassword, equals('confirmpassword123'));
        expect(state.error, isNull);
      },
    );

    test('clearError should clear error state', () {
      // Set an initial error
      notifier.state = notifier.state.copyWith(error: 'Some error');

      // Clear error
      notifier.clearError();

      final state = container.read(resetPasswordFormProvider);
      expect(state.error, isNull);
    });

    test('validateToken should set isTokenValid to false for null token', () {
      notifier.validateToken(null);

      final state = container.read(resetPasswordFormProvider);
      expect(state.isTokenValid, isFalse);
      expect(
        state.error,
        equals(
          'No reset token found in URL. Please request a new password reset link.',
        ),
      );
    });

    test('validateToken should set isTokenValid to false for empty token', () {
      notifier.validateToken('');

      final state = container.read(resetPasswordFormProvider);
      expect(state.isTokenValid, isFalse);
      expect(
        state.error,
        equals(
          'No reset token found in URL. Please request a new password reset link.',
        ),
      );
    });

    test('validateToken should set isTokenValid to true for valid token', () {
      // Set initial invalid state
      notifier.state = notifier.state.copyWith(
        isTokenValid: false,
        error: 'Some error',
      );

      notifier.validateToken('valid-token-123');

      final state = container.read(resetPasswordFormProvider);
      expect(state.isTokenValid, isTrue);
      expect(state.error, isNull);
    });

    test('resetPassword should return false for null token', () async {
      notifier.setNewPassword('password123');
      notifier.setConfirmPassword('password123');

      final result = await notifier.resetPassword(null);

      expect(result, isFalse);
      final state = container.read(resetPasswordFormProvider);
      expect(
        state.error,
        equals('Invalid reset token. Please request a new reset link.'),
      );
    });

    test('resetPassword should return false for empty token', () async {
      notifier.setNewPassword('password123');
      notifier.setConfirmPassword('password123');

      final result = await notifier.resetPassword('');

      expect(result, isFalse);
      final state = container.read(resetPasswordFormProvider);
      expect(
        state.error,
        equals('Invalid reset token. Please request a new reset link.'),
      );
    });

    test('resetPassword should return false for short password', () async {
      notifier.setNewPassword('123');
      notifier.setConfirmPassword('123');

      final result = await notifier.resetPassword('valid-token');

      expect(result, isFalse);
      final state = container.read(resetPasswordFormProvider);
      expect(state.error, equals('Password must be at least 6 characters'));
    });

    test('resetPassword should return false for empty password', () async {
      notifier.setNewPassword('');
      notifier.setConfirmPassword('');

      final result = await notifier.resetPassword('valid-token');

      expect(result, isFalse);
      final state = container.read(resetPasswordFormProvider);
      expect(state.error, equals('Password must be at least 6 characters'));
    });

    test(
      'resetPassword should return false for mismatched passwords',
      () async {
        notifier.setNewPassword('password123');
        notifier.setConfirmPassword('different123');

        final result = await notifier.resetPassword('valid-token');

        expect(result, isFalse);
        final state = container.read(resetPasswordFormProvider);
        expect(state.error, equals('Passwords do not match'));
      },
    );

    test('password validation should work correctly', () async {
      final testCases = [
        // [newPassword, confirmPassword, expectedError]
        ['', '', 'Password must be at least 6 characters'],
        ['123', '123', 'Password must be at least 6 characters'],
        ['12345', '12345', 'Password must be at least 6 characters'],
        ['password123', 'different123', 'Passwords do not match'],
        ['password123', 'password124', 'Passwords do not match'],
      ];

      for (final testCase in testCases) {
        // Reset state
        container.dispose();
        container = ProviderContainer();
        notifier = container.read(resetPasswordFormProvider.notifier);

        notifier.setNewPassword(testCase[0]);
        notifier.setConfirmPassword(testCase[1]);

        final result = await notifier.resetPassword('valid-token');

        expect(
          result,
          isFalse,
          reason:
              'Should fail for passwords: "${testCase[0]}" and "${testCase[1]}"',
        );
        final state = container.read(resetPasswordFormProvider);
        expect(state.error, equals(testCase[2]));
      }
    });

    test('state transitions during resetPassword', () async {
      notifier.setNewPassword('password123');
      notifier.setConfirmPassword('password123');

      // Initial state
      var state = container.read(resetPasswordFormProvider);
      expect(state.isLoading, isFalse);
      expect(state.error, isNull);

      // Start the async operation (will fail due to no Supabase setup)
      final future = notifier.resetPassword('valid-token');

      // Wait for completion
      await future;

      // Should not be loading after completion and should have an error
      state = container.read(resetPasswordFormProvider);
      expect(state.isLoading, isFalse);
      // We expect an error since Supabase is not initialized
      expect(state.error, isNotNull);
    });

    test('copyWith should work correctly for all state properties', () {
      final initialState = ResetPasswordFormState();

      final updatedState = initialState.copyWith(
        newPassword: 'newpass',
        confirmPassword: 'confirmpass',
        isLoading: true,
        error: 'test error',
        isSuccess: true,
        isTokenValid: false,
      );

      expect(updatedState.newPassword, equals('newpass'));
      expect(updatedState.confirmPassword, equals('confirmpass'));
      expect(updatedState.isLoading, isTrue);
      expect(updatedState.error, equals('test error'));
      expect(updatedState.isSuccess, isTrue);
      expect(updatedState.isTokenValid, isFalse);
    });

    test('copyWith with clearError should clear error', () {
      final stateWithError = ResetPasswordFormState(error: 'test error');

      final clearedState = stateWithError.copyWith(clearError: true);

      expect(clearedState.error, isNull);
    });
  });

  group('ForgotPasswordFormState Unit Tests', () {
    test('copyWith should work correctly for all state properties', () {
      final initialState = ForgotPasswordFormState();

      final updatedState = initialState.copyWith(
        email: 'test@example.com',
        isLoading: true,
        error: 'test error',
        isSuccess: true,
        cooldownTime: 30,
      );

      expect(updatedState.email, equals('test@example.com'));
      expect(updatedState.isLoading, isTrue);
      expect(updatedState.error, equals('test error'));
      expect(updatedState.isSuccess, isTrue);
      expect(updatedState.cooldownTime, equals(30));
    });

    test('copyWith with clearError should clear error', () {
      final stateWithError = ForgotPasswordFormState(error: 'test error');

      final clearedState = stateWithError.copyWith(clearError: true);

      expect(clearedState.error, isNull);
    });

    test('default constructor should set correct default values', () {
      final state = ForgotPasswordFormState();

      expect(state.email, equals(''));
      expect(state.isLoading, isFalse);
      expect(state.error, isNull);
      expect(state.isSuccess, isFalse);
      expect(state.cooldownTime, equals(0));
    });
  });

  group('Error Handling Scenarios', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test(
      'ForgotPasswordFormNotifier should handle state transitions correctly',
      () {
        final notifier = container.read(forgotPasswordFormProvider.notifier);

        // Test multiple state changes
        notifier.setEmail('test@example.com');
        expect(
          container.read(forgotPasswordFormProvider).email,
          equals('test@example.com'),
        );

        notifier.state = notifier.state.copyWith(error: 'Some error');
        expect(
          container.read(forgotPasswordFormProvider).error,
          equals('Some error'),
        );

        notifier.setEmail('new@example.com');
        final state = container.read(forgotPasswordFormProvider);
        expect(state.email, equals('new@example.com'));
        expect(state.error, isNull); // Should be cleared
      },
    );

    test(
      'ResetPasswordFormNotifier should handle state transitions correctly',
      () {
        final notifier = container.read(resetPasswordFormProvider.notifier);

        // Test multiple state changes
        notifier.setNewPassword('password123');
        expect(
          container.read(resetPasswordFormProvider).newPassword,
          equals('password123'),
        );

        notifier.setConfirmPassword('password123');
        expect(
          container.read(resetPasswordFormProvider).confirmPassword,
          equals('password123'),
        );

        notifier.state = notifier.state.copyWith(error: 'Some error');
        expect(
          container.read(resetPasswordFormProvider).error,
          equals('Some error'),
        );

        notifier.setNewPassword('newpassword123');
        final state = container.read(resetPasswordFormProvider);
        expect(state.newPassword, equals('newpassword123'));
        expect(state.error, isNull); // Should be cleared
      },
    );

    test('Token validation should handle edge cases', () {
      final notifier = container.read(resetPasswordFormProvider.notifier);

      // Test whitespace token (current implementation treats this as valid)
      notifier.validateToken('   ');
      var state = container.read(resetPasswordFormProvider);
      expect(state.isTokenValid, isTrue); // Current implementation doesn't trim

      // Test valid token after invalid
      notifier.validateToken('valid-token');
      state = container.read(resetPasswordFormProvider);
      expect(state.isTokenValid, isTrue);
      expect(state.error, isNull);
    });
  });
}
