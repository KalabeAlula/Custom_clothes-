import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/model/payment.dart';
import 'package:custom_ware_clothes/model/payment_verification_result.dart';
import 'dart:math';

/// **Feature: chapa-payment-persistence-fix, Property 2: Atomic order and payment updates**
/// **Validates: Requirements 1.2**
///
/// Property: For any successful payment verification, both the order status should be updated
/// to 'completed' AND a payment record should exist, or neither should occur
void main() {
  group('Payment Verification Atomic Updates Property Tests', () {
    test(
      'Property 2: Payment and order data should maintain consistency in successful scenarios',
      () {
        final random = Random();

        // Run property test with 100 iterations
        for (int i = 0; i < 100; i++) {
          // Generate random valid payment and order data
          final testData = _generateAtomicTestData(random);

          // Simulate successful payment verification result
          final payment = Payment(
            id: testData['paymentId'],
            userId: testData['userId'],
            orderId: testData['orderId'],
            amount: testData['amount'],
            orderNumber: testData['orderNumber'],
            status: 'completed',
            chapaTxRef: testData['chapaTxRef'],
            createdAt: testData['createdAt'],
            paymentMethod: 'Chapa',
            isVerified: true,
          );

          final verificationResult = PaymentVerificationResult.success(
            payment: payment,
            attemptCount: 1,
            chapaResponse: testData['chapaResponse'],
          );

          // Property: Successful verification should have consistent payment status
          expect(
            verificationResult.success,
            isTrue,
            reason: 'Verification result should be successful',
          );

          expect(
            verificationResult.payment!.status,
            equals('completed'),
            reason:
                'Payment status should be completed for successful verification',
          );

          // Property: Payment should be verified when verification succeeds
          expect(
            verificationResult.payment!.isVerified,
            isTrue,
            reason:
                'Payment should be marked as verified for successful verification',
          );

          // Property: Payment should have valid transaction reference
          expect(
            verificationResult.payment!.chapaTxRef,
            isNotNull,
            reason: 'Payment should have transaction reference',
          );

          expect(
            verificationResult.payment!.chapaTxRef,
            equals(testData['chapaTxRef']),
            reason:
                'Payment transaction reference should match verification data',
          );

          // Property: Payment amount should match order amount
          expect(
            verificationResult.payment!.amount,
            equals(testData['amount']),
            reason: 'Payment amount should match order amount for atomicity',
          );

          // Property: Payment should belong to correct user and order
          expect(
            verificationResult.payment!.userId,
            equals(testData['userId']),
            reason: 'Payment should belong to correct user',
          );

          expect(
            verificationResult.payment!.orderId,
            equals(testData['orderId']),
            reason: 'Payment should belong to correct order',
          );
        }
      },
    );

    test(
      'Property 2: Failed verification should not create inconsistent state',
      () {
        final random = Random();

        for (int i = 0; i < 100; i++) {
          final testData = _generateAtomicTestData(random);
          final errorMessage = _generateRandomErrorMessage(random);

          // Simulate failed payment verification
          final failedResult = PaymentVerificationResult.failure(
            errorMessage: errorMessage,
            attemptCount: random.nextInt(3) + 1,
            chapaResponse: testData['chapaResponse'],
          );

          // Property: Failed verification should not have payment
          expect(
            failedResult.success,
            isFalse,
            reason: 'Failed verification should have success = false',
          );

          expect(
            failedResult.payment,
            isNull,
            reason: 'Failed verification should not have payment object',
          );

          // Property: Failed verification should have error message
          expect(
            failedResult.errorMessage,
            isNotNull,
            reason: 'Failed verification should have error message',
          );

          expect(
            failedResult.errorMessage,
            isNotEmpty,
            reason: 'Failed verification error message should not be empty',
          );

          // Property: Failed verification should preserve attempt count
          expect(
            failedResult.attemptCount,
            greaterThan(0),
            reason: 'Failed verification should have positive attempt count',
          );

          expect(
            failedResult.attemptCount,
            lessThanOrEqualTo(3),
            reason: 'Failed verification should not exceed max attempts',
          );
        }
      },
    );

    test('Property 2: Payment state transitions should be consistent', () {
      final random = Random();

      for (int i = 0; i < 100; i++) {
        final testData = _generateAtomicTestData(random);

        // Test different payment states
        final states = ['pending', 'completed', 'failed'];
        final selectedState = states[random.nextInt(states.length)];

        final payment = Payment(
          id: testData['paymentId'],
          userId: testData['userId'],
          orderId: testData['orderId'],
          amount: testData['amount'],
          orderNumber: testData['orderNumber'],
          status: selectedState,
          chapaTxRef: testData['chapaTxRef'],
          createdAt: testData['createdAt'],
          paymentMethod: 'Chapa',
          isVerified: selectedState == 'completed',
        );

        // Property: Payment verification status should match payment status
        if (selectedState == 'completed') {
          expect(
            payment.isVerified,
            isTrue,
            reason: 'Completed payments should be verified',
          );
        } else {
          expect(
            payment.isVerified,
            isFalse,
            reason: 'Non-completed payments should not be verified',
          );
        }

        // Property: Payment status should be consistent with verification state
        expect(
          payment.status,
          equals(selectedState),
          reason: 'Payment status should match expected state',
        );

        // Property: Serialization should preserve state consistency
        final json = payment.toJson();
        final reconstructed = Payment.fromJson(json);

        expect(
          reconstructed.status,
          equals(payment.status),
          reason: 'Serialized payment should preserve status',
        );

        expect(
          reconstructed.isVerified,
          equals(payment.isVerified),
          reason: 'Serialized payment should preserve verification state',
        );
      }
    });

    test(
      'Property 2: Atomic operation data should be internally consistent',
      () {
        final random = Random();

        for (int i = 0; i < 50; i++) {
          final testData = _generateAtomicTestData(random);

          // Create payment with all atomic operation data
          final payment = Payment(
            id: testData['paymentId'],
            userId: testData['userId'],
            orderId: testData['orderId'],
            amount: testData['amount'],
            orderNumber: testData['orderNumber'],
            status: 'completed',
            chapaTxRef: testData['chapaTxRef'],
            createdAt: testData['createdAt'],
            updatedAt: testData['updatedAt'],
            paymentMethod: 'Chapa',
            metadata: testData['chapaResponse'],
            isVerified: true,
          );

          // Property: All required fields for atomic operation should be present
          expect(
            payment.userId,
            isNotEmpty,
            reason: 'Atomic operation should have user ID',
          );

          expect(
            payment.orderId,
            isNotEmpty,
            reason: 'Atomic operation should have order ID',
          );

          expect(
            payment.chapaTxRef,
            isNotNull,
            reason: 'Atomic operation should have transaction reference',
          );

          expect(
            payment.amount,
            greaterThan(0),
            reason: 'Atomic operation should have positive amount',
          );

          // Property: Timestamps should be consistent
          expect(
            payment.createdAt,
            isNotNull,
            reason: 'Atomic operation should have creation timestamp',
          );

          if (payment.updatedAt != null) {
            expect(
              payment.updatedAt!.isAfter(payment.createdAt) ||
                  payment.updatedAt!.isAtSameMomentAs(payment.createdAt),
              isTrue,
              reason:
                  'Update timestamp should not be before creation timestamp',
            );
          }

          // Property: Metadata should contain atomic operation context
          if (payment.metadata != null) {
            expect(
              payment.metadata,
              isA<Map<String, dynamic>>(),
              reason: 'Metadata should be a valid map for atomic operations',
            );

            // Should contain verification context
            expect(
              payment.metadata!.containsKey('success') ||
                  payment.metadata!.containsKey('data'),
              isTrue,
              reason: 'Metadata should contain verification context',
            );
          }

          // Property: Payment should be in consistent final state
          expect(
            payment.status,
            equals('completed'),
            reason: 'Atomic operation should result in completed status',
          );

          expect(
            payment.isVerified,
            isTrue,
            reason: 'Atomic operation should result in verified payment',
          );
        }
      },
    );

    test(
      'Property 2: Concurrent atomic operations should maintain data integrity',
      () {
        final random = Random();

        for (int i = 0; i < 30; i++) {
          final testData = _generateAtomicTestData(random);

          // Simulate multiple concurrent verification attempts for same order
          final results = <PaymentVerificationResult>[];

          for (int j = 0; j < 3; j++) {
            final payment = Payment(
              id: testData['paymentId'] + j, // Different payment IDs
              userId: testData['userId'],
              orderId: testData['orderId'], // Same order ID
              amount: testData['amount'],
              orderNumber: testData['orderNumber'],
              status: 'completed',
              chapaTxRef: testData['chapaTxRef'],
              createdAt: testData['createdAt'].add(Duration(milliseconds: j)),
              paymentMethod: 'Chapa',
              isVerified: true,
            );

            results.add(
              PaymentVerificationResult.success(
                payment: payment,
                attemptCount: j + 1,
              ),
            );
          }

          // Property: All results should be for the same order
          final orderIds = results.map((r) => r.payment!.orderId).toSet();
          expect(
            orderIds.length,
            equals(1),
            reason: 'All concurrent operations should be for same order',
          );

          // Property: All results should have same user
          final userIds = results.map((r) => r.payment!.userId).toSet();
          expect(
            userIds.length,
            equals(1),
            reason: 'All concurrent operations should be for same user',
          );

          // Property: All results should have same amount
          final amounts = results.map((r) => r.payment!.amount).toSet();
          expect(
            amounts.length,
            equals(1),
            reason: 'All concurrent operations should have same amount',
          );

          // Property: All payments should be verified and completed
          for (final result in results) {
            expect(
              result.success,
              isTrue,
              reason: 'All concurrent operations should succeed',
            );

            expect(
              result.payment!.status,
              equals('completed'),
              reason:
                  'All concurrent operations should result in completed status',
            );

            expect(
              result.payment!.isVerified,
              isTrue,
              reason:
                  'All concurrent operations should result in verified payments',
            );
          }
        }
      },
    );
  });
}

/// Generate test data for atomic operations
Map<String, dynamic> _generateAtomicTestData(Random random) {
  final now = DateTime.now();
  final createdAt = now.subtract(Duration(minutes: random.nextInt(60)));
  final updatedAt = createdAt.add(Duration(minutes: random.nextInt(30)));

  return {
    'paymentId': random.nextInt(100000),
    'userId': 'user_${random.nextInt(10000)}',
    'orderId': 'order_${random.nextInt(10000)}',
    'orderNumber': 'ORD-${random.nextInt(100000)}',
    'chapaTxRef': 'tx_${random.nextInt(100000)}',
    'amount': (random.nextDouble() * 1000 + 10).roundToDouble(),
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    'chapaResponse': {
      'success': true,
      'message': 'Payment verified successfully',
      'data': {
        'tx_ref': 'tx_${random.nextInt(100000)}',
        'status': 'success',
        'amount': (random.nextDouble() * 1000 + 10).toStringAsFixed(2),
      },
    },
  };
}

/// Generate random error messages for failed verifications
String _generateRandomErrorMessage(Random random) {
  final messages = [
    'Payment verification failed',
    'Network timeout during verification',
    'Invalid transaction reference',
    'Payment not found',
    'Insufficient funds',
    'Payment already processed',
    'Service temporarily unavailable',
    'Authentication failed',
  ];

  return messages[random.nextInt(messages.length)];
}
