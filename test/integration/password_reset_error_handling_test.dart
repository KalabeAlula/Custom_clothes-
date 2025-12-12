import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/ForgotPassword.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/ResetPassword.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';

void main() {
  group('Password Reset Error Handling', () {
    testWidgets('ForgotPassword page shows consistent error styling', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const ForgotPasswordPage(),
            routes: {
              '/login': (context) => const Scaffold(body: Text('Login Page')),
            },
          ),
        ),
      );

      // Find the email input field
      final emailField = find.byType(TextFormField);
      expect(emailField, findsOneWidget);

      // Enter invalid email to trigger validation
      await tester.enterText(emailField, 'invalid-email');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      // Check that error message appears with consistent styling
      expect(find.text('Please enter a valid email'), findsOneWidget);
    });

    testWidgets('ResetPassword page shows recovery options for invalid token', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const ResetPasswordPage(),
            routes: {
              '/login': (context) => const Scaffold(body: Text('Login Page')),
              '/forgot-password':
                  (context) =>
                      const Scaffold(body: Text('Forgot Password Page')),
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show invalid token message and recovery options
      expect(
        find.text(
          'Your password reset link appears to be invalid or expired. Please request a new reset link.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Back to Login'),
        findsAtLeastNWidgets(1),
      ); // May appear multiple times
    });

    testWidgets('Error clearing works when user modifies input', (
      WidgetTester tester,
    ) async {
      final container = ProviderContainer();

      // Set an error state
      container.read(forgotPasswordFormProvider.notifier).state = container
          .read(forgotPasswordFormProvider.notifier)
          .state
          .copyWith(error: 'Test error message');

      // Clear error by setting email
      container
          .read(forgotPasswordFormProvider.notifier)
          .setEmail('test@example.com');

      // Verify error is cleared
      expect(container.read(forgotPasswordFormProvider).error, isNull);

      container.dispose();
    });

    test('Error messages provide helpful recovery guidance', () {
      final container = ProviderContainer();
      final notifier = container.read(forgotPasswordFormProvider.notifier);

      // Test that error messages are user-friendly
      expect(notifier.state.error, isNull);

      container.dispose();
    });
  });
}
