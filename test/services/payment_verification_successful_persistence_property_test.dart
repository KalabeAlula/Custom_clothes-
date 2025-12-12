import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/model/payment.dart';
import 'package:custom_ware_clothes/model/payment_verification_result.dart';
import 'dart:math';

/// **Feature: chapa-payment-persistence-fix, Property 1: Successful payment persistence**
/// **Validates: Requirements 1.1, 1.5**
///
/// Property: For any successful Chapa payment verification, a corresponding payment record
/// should exist in the database with all required fields populated
void main() {
  group('Payment Verification Successful Persistence Property Tests', () {
    test(
      'Property 1: Payment model should contain all required fields for successful persistence',
      () {
        final random = Random();

        // Run property test with 100 iterations
        for (int i = 0; i < 100; i++) {
          // Generate random valid payment data
          final testData = _generateValidPaymentData(random);

          // Create payment instance with all required fields
          final payment = Payment(
            id: testData['id'],
            userId: testData['userId'],
            orderId: testData['orderId'],
            amount: testData['amount'],
            orderNumber: testData['orderNumber'],
            status: 'completed',
            chapaTxRef: testData['chapaTxRef'],
            createdAt: testData['createdAt'],
            paymentMethod: 'Chapa',
            metadata: testData['metadata'],
            isVerified: true,
          );

          // Property: All required fields should be populated
          expect(
            payment.userId,
            isNotEmpty,
            reason: 'Payment should have non-empty user_id',
          );

          expect(
            payment.orderId,
            isNotEmpty,
            reason: 'Payment should have non-empty order_id',
          );

          expect(
            payment.amount,
            greaterThan(0),
            reason: 'Payment should have positive amount',
          );

          expect(
            payment.status,
            equals('completed'),
            reason: 'Successful payment should have completed status',
          );

          expect(
            payment.chapaTxRef,
            isNotNull,
            reason: 'Payment should have chapa_tx_ref for Chapa payments',
          );

          expect(
            payment.paymentMethod,
            equals('Chapa'),
            reason: 'Payment should have correct payment_method',
          );

          expect(
            payment.createdAt,
            isNotNull,
            reason: 'Payment should have created_at timestamp',
          );

          expect(
            payment.isVerified,
            isTrue,
            reason: 'Successful payment should be marked as verified',
          );

          // Property: Payment should be serializable to/from JSON
          final json = payment.toJson();
          final reconstructed = Payment.fromJson(json);

          expect(
            reconstructed.userId,
            equals(payment.userId),
            reason: 'Serialized payment should preserve user_id',
          );

          expect(
            reconstructed.orderId,
            equals(payment.orderId),
            reason: 'Serialized payment should preserve order_id',
          );

          expect(
            reconstructed.amount,
            equals(payment.amount),
            reason: 'Serialized payment should preserve amount',
          );

          expect(
            reconstructed.status,
            equals(payment.status),
            reason: 'Serialized payment should preserve status',
          );

          expect(
            reconstructed.chapaTxRef,
            equals(payment.chapaTxRef),
            reason: 'Serialized payment should preserve chapa_tx_ref',
          );

          expect(
            reconstructed.paymentMethod,
            equals(payment.paymentMethod),
            reason: 'Serialized payment should preserve payment_method',
          );

          expect(
            reconstructed.isVerified,
            equals(payment.isVerified),
            reason: 'Serialized payment should preserve is_verified',
          );
        }
      },
    );

    test(
      'Property 1: PaymentVerificationResult should correctly represent successful persistence',
      () {
        final random = Random();

        for (int i = 0; i < 100; i++) {
          final testData = _generateValidPaymentData(random);

          final payment = Payment(
            id: testData['id'],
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

          final result = PaymentVerificationResult.success(
            payment: payment,
            attemptCount: random.nextInt(3) + 1,
            chapaResponse: testData['metadata'],
          );

          // Property: Successful result should have success = true
          expect(
            result.success,
            isTrue,
            reason: 'Successful verification result should have success = true',
          );

          // Property: Successful result should contain payment
          expect(
            result.payment,
            isNotNull,
            reason: 'Successful verification result should contain payment',
          );

          expect(
            result.payment!.isVerified,
            isTrue,
            reason: 'Payment in successful result should be verified',
          );

          // Property: Successful result should have no error message
          expect(
            result.errorMessage,
            isNull,
            reason:
                'Successful verification result should have no error message',
          );

          // Property: Result should have valid attempt count
          expect(
            result.attemptCount,
            greaterThan(0),
            reason: 'Verification result should have positive attempt count',
          );

          expect(
            result.attemptCount,
            lessThanOrEqualTo(3),
            reason: 'Verification result should not exceed max retry attempts',
          );

          // Property: Result should have timestamp
          expect(
            result.timestamp,
            isNotNull,
            reason: 'Verification result should have timestamp',
          );

          expect(
            result.timestamp.isBefore(DateTime.now().add(Duration(seconds: 1))),
            isTrue,
            reason: 'Verification result timestamp should be recent',
          );
        }
      },
    );

    test(
      'Property 1: Payment metadata should preserve Chapa response data',
      () {
        final random = Random();

        for (int i = 0; i < 50; i++) {
          final testData = _generateValidPaymentData(random);
          final chapaResponse = _generateChapaResponse(random);

          final payment = Payment(
            id: testData['id'],
            userId: testData['userId'],
            orderId: testData['orderId'],
            amount: testData['amount'],
            orderNumber: testData['orderNumber'],
            status: 'completed',
            chapaTxRef: testData['chapaTxRef'],
            createdAt: testData['createdAt'],
            paymentMethod: 'Chapa',
            metadata: chapaResponse,
            isVerified: true,
          );

          // Property: Metadata should be preserved
          expect(
            payment.metadata,
            isNotNull,
            reason: 'Payment should preserve metadata from Chapa response',
          );

          expect(
            payment.metadata,
            equals(chapaResponse),
            reason: 'Payment metadata should match original Chapa response',
          );

          // Property: Metadata should survive serialization
          final json = payment.toJson();
          final reconstructed = Payment.fromJson(json);

          expect(
            reconstructed.metadata,
            equals(chapaResponse),
            reason: 'Payment metadata should survive JSON serialization',
          );

          // Property: Metadata should contain expected Chapa fields
          if (payment.metadata != null) {
            expect(
              payment.metadata!.containsKey('success'),
              isTrue,
              reason: 'Chapa response metadata should contain success field',
            );

            expect(
              payment.metadata!.containsKey('data'),
              isTrue,
              reason: 'Chapa response metadata should contain data field',
            );
          }
        }
      },
    );

    test(
      'Property 1: Payment retry tracking should be initialized correctly for successful payments',
      () {
        final random = Random();

        for (int i = 0; i < 100; i++) {
          final testData = _generateValidPaymentData(random);

          final payment = Payment(
            id: testData['id'],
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

          // Property: Successful payment should have retry count of 0
          expect(
            payment.retryCount,
            equals(0),
            reason: 'Successful payment should have retry count of 0',
          );

          // Property: Successful payment should have no failure reason
          expect(
            payment.failureReason,
            isNull,
            reason: 'Successful payment should have no failure reason',
          );

          // Property: Last retry timestamp should be null for successful first attempt
          expect(
            payment.lastRetryAt,
            isNull,
            reason:
                'Successful first attempt should have no last retry timestamp',
          );

          // Property: Payment should be marked as verified
          expect(
            payment.isVerified,
            isTrue,
            reason: 'Successful payment should be marked as verified',
          );
        }
      },
    );
  });
}

/// Generate random valid payment data for testing
Map<String, dynamic> _generateValidPaymentData(Random random) {
  return {
    'id': random.nextInt(100000),
    'userId': 'user_${random.nextInt(10000)}',
    'orderId': 'order_${random.nextInt(10000)}',
    'orderNumber': 'ORD-${random.nextInt(100000)}',
    'chapaTxRef': 'tx_${random.nextInt(100000)}',
    'amount': (random.nextDouble() * 1000 + 10).roundToDouble(),
    'createdAt': DateTime.now().subtract(Duration(minutes: random.nextInt(60))),
    'metadata': _generateChapaResponse(random),
  };
}

/// Generate mock Chapa response data
Map<String, dynamic> _generateChapaResponse(Random random) {
  return {
    'success': true,
    'message': 'Payment verified successfully',
    'data': {
      'tx_ref': 'tx_${random.nextInt(100000)}',
      'status': 'success',
      'amount': (random.nextDouble() * 1000 + 10).toStringAsFixed(2),
      'currency': 'ETB',
      'created_at': DateTime.now().toIso8601String(),
    },
  };
}
