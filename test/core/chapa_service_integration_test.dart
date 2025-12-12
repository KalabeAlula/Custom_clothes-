import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/Core/chapa_service.dart';
import 'package:custom_ware_clothes/Core/config_validator.dart';

/// Integration test to verify Chapa service functionality
void main() {
  group('Chapa Service Integration Tests', () {
    test(
      'Should handle payment initialization with detailed error information',
      () async {
        // Set environment to development for testing
        ConfigValidator.setEnvironment(Environment.development);

        // Test payment initialization with sample data
        final result = await ChapaService.initializePayment(
          amount: '100.00',
          email: 'user@gmail.com',
          firstName: 'Test',
          lastName: 'User',
          txRef: 'test_tx_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Test Payment',
          description: 'Integration test payment',
        );

        print('Payment initialization result: $result');

        // The result should contain detailed error information if it fails
        expect(result, isA<Map<String, dynamic>>());
        expect(result.containsKey('success'), isTrue);

        if (!result['success']) {
          // If payment fails, we should have detailed error information
          expect(result.containsKey('message'), isTrue);
          expect(result['message'], isNotEmpty);

          if (result.containsKey('error_category')) {
            print('Error category: ${result['error_category']}');
          }

          if (result.containsKey('attempt_count')) {
            print('Retry attempts: ${result['attempt_count']}');
          }

          // Print the error message for debugging
          print('Error message: ${result['message']}');
        } else {
          // If successful, should have checkout URL
          expect(result.containsKey('data'), isTrue);
          print('Success! Checkout URL: ${result['data']['checkout_url']}');
        }
      },
    );

    test('Should validate configuration properly', () {
      final validationResult = ConfigValidator.validateStartupConfiguration();
      print('Configuration validation result: $validationResult');

      // Print detailed validation information
      if (!validationResult.isValid) {
        print('Missing keys: ${validationResult.missingKeys}');
        print('Errors: ${validationResult.errors}');
        print('Warnings: ${validationResult.warnings}');
      }

      // Check if payments should be allowed
      final paymentsAllowed = ConfigValidator.shouldAllowPayments();
      print('Payments allowed: $paymentsAllowed');
    });
  });
}
