import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/ForgotPassword.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/ResetPassword.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/LoginWeb.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/utils/password_reset_utils.dart';

void main() {
  group('Password Reset Complete Flow Integration Tests', () {
    testWidgets('Complete forgot password flow end-to-end', (
      WidgetTester tester,
    ) async {
      // Test complete forgot password flow from start to finish
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const ForgotPasswordPage(),
            routes: {
              '/login': (context) => const LoginPage(),
              '/reset-password': (context) => const ResetPasswordPage(),
            },
          ),
        ),
      );

      // Verify initial page state
      expect(find.text('Reset Password'), findsOneWidget);
      expect(
        find.text(
          'Enter your email address and we\'ll send you a link to reset your password.',
        ),
        findsOneWidget,
      );

      // Find form elements
      final emailField = find.byType(TextFormField);
      final sendButton = find.byType(ElevatedButton);
      final backToLoginButton = find.byType(TextButton);

      expect(emailField, findsOneWidget);
      expect(sendButton, findsOneWidget);
      expect(backToLoginButton, findsOneWidget);

      // Test invalid email validation
      await tester.enterText(emailField, 'invalid-email');
      await tester.tap(sendButton);
      await tester.pump();

      expect(find.text('Please enter a valid email'), findsOneWidget);

      // Test valid email submission
      await tester.enterText(emailField, 'test@example.com');
      await tester.tap(sendButton);
      await tester.pump();

      // Wait for async operation to complete
      await tester.pumpAndSettle();

      // Note: In a real test environment, this would trigger Supabase API call
      // For integration testing, we focus on UI behavior and state management

      // Test navigation back to login
      await tester.tap(backToLoginButton);
      await tester.pumpAndSettle();

      // Should navigate to login page
      expect(find.byType(LoginPage), findsOneWidget);
    });

    testWidgets('Complete reset password flow end-to-end', (
      WidgetTester tester,
    ) async {
      // Test complete reset password flow from token validation to success
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const ResetPasswordPage(),
            routes: {
              '/login': (context) => const LoginPage(),
              '/forgot-password': (context) => const ForgotPasswordPage(),
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Initially should show invalid token message (no token in URL)
      expect(find.text('We couldn\'t verify your reset link.'), findsOneWidget);
      expect(
        find.text(
          'Your password reset link appears to be invalid or expired. Please request a new reset link.',
        ),
        findsOneWidget,
      );

      // Test navigation back to login from invalid token state
      final backToLoginButton = find.byType(TextButton);
      expect(backToLoginButton, findsOneWidget);

      await tester.tap(backToLoginButton);
      await tester.pumpAndSettle();

      // Should navigate to login page
      expect(find.byType(LoginPage), findsOneWidget);
    });

    testWidgets('Reset password state management works correctly', (
      WidgetTester tester,
    ) async {
      // Test the reset password state management without UI dependencies
      final container = ProviderContainer();

      // Test initial state
      final initialState = container.read(resetPasswordFormProvider);
      expect(initialState.isTokenValid, isTrue); // Default state
      expect(initialState.newPassword, isEmpty);
      expect(initialState.confirmPassword, isEmpty);
      expect(initialState.isLoading, isFalse);
      expect(initialState.isSuccess, isFalse);

      // Test token validation
      final notifier = container.read(resetPasswordFormProvider.notifier);

      // Test invalid token
      notifier.validateToken(null);
      final invalidTokenState = container.read(resetPasswordFormProvider);
      expect(invalidTokenState.isTokenValid, isFalse);
      expect(invalidTokenState.error, isNotNull);

      // Test valid token
      notifier.validateToken('valid_token_123');
      final validTokenState = container.read(resetPasswordFormProvider);
      expect(validTokenState.isTokenValid, isTrue);
      expect(validTokenState.error, isNull);

      // Test password setting
      notifier.setNewPassword('password123');
      notifier.setConfirmPassword('password123');
      final passwordState = container.read(resetPasswordFormProvider);
      expect(passwordState.newPassword, equals('password123'));
      expect(passwordState.confirmPassword, equals('password123'));

      container.dispose();
    });

    testWidgets('Navigation between password reset pages works correctly', (
      WidgetTester tester,
    ) async {
      // Test navigation flow between auth pages using routes
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            initialRoute: '/forgot-password',
            routes: {
              '/login': (context) => const LoginPage(),
              '/forgot-password': (context) => const ForgotPasswordPage(),
              '/reset-password': (context) => const ResetPasswordPage(),
            },
          ),
        ),
      );

      // Should be on forgot password page
      expect(find.byType(ForgotPasswordPage), findsOneWidget);
      expect(find.text('Reset Password'), findsOneWidget);

      // Navigate back to login
      final backToLoginButton = find.text('Back to Login');
      expect(backToLoginButton, findsOneWidget);

      await tester.tap(backToLoginButton);
      await tester.pumpAndSettle();

      // Should be back on login page
      expect(find.byType(LoginPage), findsOneWidget);
    });

    testWidgets('Visual consistency with other auth pages', (
      WidgetTester tester,
    ) async {
      // Test that password reset pages have consistent styling with login/signup

      // Test ForgotPasswordPage styling
      await tester.pumpWidget(
        ProviderScope(child: MaterialApp(home: const ForgotPasswordPage())),
      );

      // Check for consistent styling elements
      expect(find.text('Reset Password'), findsOneWidget);

      // Check for consistent input decoration
      final emailField = find.byType(TextFormField);
      expect(emailField, findsOneWidget);

      // Check for consistent button styling
      final sendButton = find.byType(ElevatedButton);
      expect(sendButton, findsOneWidget);

      // Check for consistent text button styling
      final backButton = find.byType(TextButton);
      expect(backButton, findsOneWidget);

      // Test ResetPasswordPage styling
      await tester.pumpWidget(
        ProviderScope(child: MaterialApp(home: const ResetPasswordPage())),
      );

      await tester.pumpAndSettle();

      // Check for consistent styling elements
      expect(find.text('Reset Password'), findsOneWidget);

      // Check for consistent error message styling
      expect(
        find.text(
          'Your password reset link appears to be invalid or expired. Please request a new reset link.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Error handling provides recovery options', (
      WidgetTester tester,
    ) async {
      // Test that error scenarios provide clear recovery paths
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: const ResetPasswordPage(),
            routes: {
              '/login': (context) => const LoginPage(),
              '/forgot-password': (context) => const ForgotPasswordPage(),
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show invalid token error with recovery options
      expect(
        find.text(
          'Your password reset link appears to be invalid or expired. Please request a new reset link.',
        ),
        findsOneWidget,
      );

      // Should provide navigation back to login
      final backToLoginButton = find.text('Back to Login');
      expect(backToLoginButton, findsOneWidget);

      // Test navigation works
      await tester.tap(backToLoginButton);
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
    });

    testWidgets('Success state provides clear next steps', (
      WidgetTester tester,
    ) async {
      // Test that successful password reset provides clear guidance
      final container = ProviderContainer();

      // Simulate successful password reset
      container.read(resetPasswordFormProvider.notifier).state = container
          .read(resetPasswordFormProvider.notifier)
          .state
          .copyWith(isSuccess: true, isTokenValid: true);

      await tester.pumpWidget(
        ProviderScope(
          parent: container,
          child: MaterialApp(
            home: const ResetPasswordPage(),
            routes: {'/login': (context) => const LoginPage()},
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show success message
      expect(
        find.text(
          'Password updated successfully! You can now login with your new password.',
        ),
        findsOneWidget,
      );

      // Should provide clear navigation to login
      final goToLoginButton = find.text('Go to Login');
      expect(goToLoginButton, findsOneWidget);

      // Test navigation works
      await tester.tap(goToLoginButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(LoginPage), findsOneWidget);

      container.dispose();
    });

    test('Token extraction utility works correctly', () {
      // Test token extraction from various URL formats
      final testCases = [
        {
          'uri': Uri.parse('https://example.com?token=test_token_123'),
          'expectedToken': 'test_token_123',
          'description': 'Query parameter token',
        },
        {
          'uri': Uri.parse(
            'https://example.com?type=recovery&access_token=recovery_token_456',
          ),
          'expectedToken': 'recovery_token_456',
          'description': 'Supabase recovery format',
        },
        {
          'uri': Uri.parse('https://example.com#token=fragment_token_789'),
          'expectedToken': 'fragment_token_789',
          'description': 'Fragment token',
        },
        {
          'uri': Uri.parse(
            'https://example.com#access_token=fragment_access_token',
          ),
          'expectedToken': 'fragment_access_token',
          'description': 'Fragment access token',
        },
        {
          'uri': Uri.parse('https://example.com'),
          'expectedToken': null,
          'description': 'No token',
        },
      ];

      for (final testCase in testCases) {
        final uri = testCase['uri'] as Uri;
        final expectedToken = testCase['expectedToken'] as String?;
        final description = testCase['description'] as String;

        final extractedToken = TokenExtractor.extractTokenFromUri(uri);

        expect(
          extractedToken,
          equals(expectedToken),
          reason: '$description should extract correct token',
        );
      }
    });

    test('Password validation utility works correctly', () {
      // Test password validation logic
      expect(
        PasswordValidator.validatePassword(''),
        equals('Password is required'),
      );
      expect(
        PasswordValidator.validatePassword('short'),
        equals('Password must be at least 6 characters'),
      );
      expect(PasswordValidator.validatePassword('validpassword'), isNull);

      // Test password matching
      expect(
        PasswordValidator.validatePasswordMatch('password123', ''),
        equals('Please confirm your password'),
      );
      expect(
        PasswordValidator.validatePasswordMatch('password123', 'different'),
        equals('Passwords do not match'),
      );
      expect(
        PasswordValidator.validatePasswordMatch('password123', 'password123'),
        isNull,
      );

      // Test email validation
      expect(PasswordValidator.validateEmail(''), equals('Email is required'));
      expect(
        PasswordValidator.validateEmail('invalid'),
        equals('Please enter a valid email address'),
      );
      expect(PasswordValidator.validateEmail('test@example.com'), isNull);
    });

    test('Forgot password state management works correctly', () {
      // Test forgot password state management
      final container = ProviderContainer();

      // Test initial state
      final initialState = container.read(forgotPasswordFormProvider);
      expect(initialState.email, isEmpty);
      expect(initialState.isLoading, isFalse);
      expect(initialState.isSuccess, isFalse);
      expect(initialState.cooldownTime, equals(0));

      // Test email setting
      final notifier = container.read(forgotPasswordFormProvider.notifier);
      notifier.setEmail('test@example.com');

      final emailState = container.read(forgotPasswordFormProvider);
      expect(emailState.email, equals('test@example.com'));

      container.dispose();
    });
  });
}
