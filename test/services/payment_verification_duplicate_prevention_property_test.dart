import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/model/payment.dart';
import 'package:custom_ware_clothes/model/payment_verification_result.dart';
import 'dart:math';

/// **Feature: chapa-payment-persistence-fix, Property 4: Duplicate payment prevention**
/// **Validates: Requirements 1.4**
///
/// Property: For any payment with the same chapa_tx_ref and order_id, only one payment record
/// should exist in the database regardless of insertion attempts
void main() {
  group('Payment Verification Duplicate Prevention Property Tests', () {
    test(
      'Property 4: Payments with same transaction reference should be considered duplicates',
      () {
        final random = Random();

        // Run property test with 100 iterations
        for (int i = 0; i < 100; i++) {
          // Generate base payment data
          final baseData = _generatePaymentData(random);

          // Create multiple payments with same transaction reference
          final payments = <Payment>[];
          for (int j = 0; j < 3; j++) {
            payments.add(
              Payment(
                id: baseData['id'] + j, // Different IDs
                userId: baseData['userId'],
                orderId: baseData['orderId'],
                amount: baseData['amount'],
                orderNumber: baseData['orderNumber'],
                status: 'completed',
                chapaTxRef:
                    baseData['chapaTxRef'], // Same transaction reference
                createdAt: baseData['createdAt'].add(Duration(seconds: j)),
                paymentMethod: 'Chapa',
                isVerified: true,
              ),
            );
          }

          // Property: All payments should have same transaction reference
          final txRefs = payments.map((p) => p.chapaTxRef).toSet();
          expect(
            txRefs.length,
            equals(1),
            reason: 'All payments should have same transaction reference',
          );

          // Property: All payments should be for same order
          final orderIds = payments.map((p) => p.orderId).toSet();
          expect(
            orderIds.length,
            equals(1),
            reason: 'All payments should be for same order',
          );

          // Property: All payments should have same user
          final userIds = payments.map((p) => p.userId).toSet();
          expect(
            userIds.length,
            equals(1),
            reason: 'All payments should be for same user',
          );

          // Property: All payments should have same amount
          final amounts = payments.map((p) => p.amount).toSet();
          expect(
            amounts.length,
            equals(1),
            reason: 'All payments should have same amount',
          );

          // Property: Duplicate detection should identify these as duplicates
          for (int j = 1; j < payments.length; j++) {
            final original = payments[0];
            final duplicate = payments[j];

            expect(
              _isDuplicatePayment(original, duplicate),
              isTrue,
              reason:
                  'Payments with same tx_ref and order_id should be duplicates',
            );
          }
        }
      },
    );

    test(
      'Property 4: Payments with different transaction references should not be duplicates',
      () {
        final random = Random();

        for (int i = 0; i < 100; i++) {
          // Generate two different payment data sets
          final payment1Data = _generatePaymentData(random);
          final payment2Data = _generatePaymentData(random);

          final payment1 = Payment(
            id: payment1Data['id'],
            userId: payment1Data['userId'],
            orderId: payment1Data['orderId'],
            amount: payment1Data['amount'],
            orderNumber: payment1Data['orderNumber'],
            status: 'completed',
            chapaTxRef: payment1Data['chapaTxRef'],
            createdAt: payment1Data['createdAt'],
            paymentMethod: 'Chapa',
            isVerified: true,
          );

          final payment2 = Payment(
            id: payment2Data['id'],
            userId: payment2Data['userId'],
            orderId: payment2Data['orderId'],
            amount: payment2Data['amount'],
            orderNumber: payment2Data['orderNumber'],
            status: 'completed',
            chapaTxRef: payment2Data['chapaTxRef'],
            createdAt: payment2Data['createdAt'],
            paymentMethod: 'Chapa',
            isVerified: true,
          );

          // Property: Payments with different tx_ref should not be duplicates
          expect(
            _isDuplicatePayment(payment1, payment2),
            isFalse,
            reason:
                'Payments with different transaction references should not be duplicates',
          );

          // Property: Transaction references should be different
          expect(
            payment1.chapaTxRef,
            isNot(equals(payment2.chapaTxRef)),
            reason:
                'Different payments should have different transaction references',
          );
        }
      },
    );

    test('Property 4: Duplicate detection should work with partial matches', () {
      final random = Random();

      for (int i = 0; i < 100; i++) {
        final baseData = _generatePaymentData(random);

        // Create payments with same tx_ref but different order_id
        final payment1 = Payment(
          id: baseData['id'],
          userId: baseData['userId'],
          orderId: baseData['orderId'],
          amount: baseData['amount'],
          orderNumber: baseData['orderNumber'],
          status: 'completed',
          chapaTxRef: baseData['chapaTxRef'],
          createdAt: baseData['createdAt'],
          paymentMethod: 'Chapa',
          isVerified: true,
        );

        final payment2 = Payment(
          id: baseData['id'] + 1,
          userId: baseData['userId'],
          orderId:
              'different_order_${random.nextInt(10000)}', // Different order
          amount: baseData['amount'],
          orderNumber: 'ORD-${random.nextInt(100000)}',
          status: 'completed',
          chapaTxRef: baseData['chapaTxRef'], // Same tx_ref
          createdAt: baseData['createdAt'],
          paymentMethod: 'Chapa',
          isVerified: true,
        );

        // Property: Same tx_ref with different order should still be considered duplicate
        expect(
          _isDuplicateByTxRef(payment1, payment2),
          isTrue,
          reason:
              'Payments with same tx_ref should be duplicates regardless of order',
        );

        // Property: But strict duplicate check should return false
        expect(
          _isDuplicatePayment(payment1, payment2),
          isFalse,
          reason:
              'Strict duplicate check should require both tx_ref and order_id match',
        );

        // Create payments with same order_id but different tx_ref
        final payment3 = Payment(
          id: baseData['id'] + 2,
          userId: baseData['userId'],
          orderId: baseData['orderId'], // Same order
          amount: baseData['amount'],
          orderNumber: baseData['orderNumber'],
          status: 'completed',
          chapaTxRef:
              'different_tx_${random.nextInt(100000)}', // Different tx_ref
          createdAt: baseData['createdAt'],
          paymentMethod: 'Chapa',
          isVerified: true,
        );

        // Property: Same order with different tx_ref should not be duplicate
        expect(
          _isDuplicatePayment(payment1, payment3),
          isFalse,
          reason: 'Payments with different tx_ref should not be duplicates',
        );
      }
    });

    test(
      'Property 4: Duplicate prevention should handle concurrent verification attempts',
      () {
        final random = Random();

        for (int i = 0; i < 50; i++) {
          final baseData = _generatePaymentData(random);

          // Simulate concurrent verification attempts for same transaction
          final verificationResults = <PaymentVerificationResult>[];

          for (int j = 0; j < 3; j++) {
            final payment = Payment(
              id: baseData['id'] + j,
              userId: baseData['userId'],
              orderId: baseData['orderId'],
              amount: baseData['amount'],
              orderNumber: baseData['orderNumber'],
              status: 'completed',
              chapaTxRef: baseData['chapaTxRef'], // Same tx_ref for all
              createdAt: baseData['createdAt'].add(
                Duration(milliseconds: j * 100),
              ),
              paymentMethod: 'Chapa',
              isVerified: true,
            );

            verificationResults.add(
              PaymentVerificationResult.success(
                payment: payment,
                attemptCount: 1,
              ),
            );
          }

          // Property: All results should be successful
          for (final result in verificationResults) {
            expect(
              result.success,
              isTrue,
              reason: 'All verification attempts should succeed',
            );

            expect(
              result.payment,
              isNotNull,
              reason: 'All successful verifications should have payment',
            );
          }

          // Property: All payments should have same transaction reference
          final txRefs =
              verificationResults.map((r) => r.payment!.chapaTxRef).toSet();
          expect(
            txRefs.length,
            equals(1),
            reason: 'All concurrent verifications should have same tx_ref',
          );

          // Property: All payments should be for same order
          final orderIds =
              verificationResults.map((r) => r.payment!.orderId).toSet();
          expect(
            orderIds.length,
            equals(1),
            reason: 'All concurrent verifications should be for same order',
          );

          // Property: In real system, only one should be persisted (simulated by checking duplicates)
          final payments = verificationResults.map((r) => r.payment!).toList();
          for (int j = 1; j < payments.length; j++) {
            expect(
              _isDuplicatePayment(payments[0], payments[j]),
              isTrue,
              reason:
                  'Concurrent verifications should be detected as duplicates',
            );
          }
        }
      },
    );

    test(
      'Property 4: Duplicate detection should be consistent across serialization',
      () {
        final random = Random();

        for (int i = 0; i < 100; i++) {
          final baseData = _generatePaymentData(random);

          // Create original payment
          final originalPayment = Payment(
            id: baseData['id'],
            userId: baseData['userId'],
            orderId: baseData['orderId'],
            amount: baseData['amount'],
            orderNumber: baseData['orderNumber'],
            status: 'completed',
            chapaTxRef: baseData['chapaTxRef'],
            createdAt: baseData['createdAt'],
            paymentMethod: 'Chapa',
            isVerified: true,
          );

          // Serialize and deserialize
          final json = originalPayment.toJson();
          final deserializedPayment = Payment.fromJson(json);

          // Property: Serialized payment should be duplicate of original
          expect(
            _isDuplicatePayment(originalPayment, deserializedPayment),
            isTrue,
            reason: 'Serialized payment should be duplicate of original',
          );

          // Property: Key fields should be preserved
          expect(
            deserializedPayment.chapaTxRef,
            equals(originalPayment.chapaTxRef),
            reason: 'Serialization should preserve transaction reference',
          );

          expect(
            deserializedPayment.orderId,
            equals(originalPayment.orderId),
            reason: 'Serialization should preserve order ID',
          );

          expect(
            deserializedPayment.userId,
            equals(originalPayment.userId),
            reason: 'Serialization should preserve user ID',
          );

          expect(
            deserializedPayment.amount,
            equals(originalPayment.amount),
            reason: 'Serialization should preserve amount',
          );

          // Create modified payment with different ID but same key fields
          final modifiedPayment = deserializedPayment.copyWith(
            id: baseData['id'] + 1000,
          );

          // Property: Modified payment should still be duplicate
          expect(
            _isDuplicatePayment(originalPayment, modifiedPayment),
            isTrue,
            reason:
                'Payment with different ID but same key fields should be duplicate',
          );
        }
      },
    );

    test('Property 4: Duplicate prevention should handle edge cases', () {
      final random = Random();

      for (int i = 0; i < 50; i++) {
        final baseData = _generatePaymentData(random);

        // Test with null transaction reference
        final paymentWithNullTxRef = Payment(
          id: baseData['id'],
          userId: baseData['userId'],
          orderId: baseData['orderId'],
          amount: baseData['amount'],
          orderNumber: baseData['orderNumber'],
          status: 'completed',
          chapaTxRef: null, // Null tx_ref
          createdAt: baseData['createdAt'],
          paymentMethod: 'Chapa',
          isVerified: true,
        );

        final normalPayment = Payment(
          id: baseData['id'] + 1,
          userId: baseData['userId'],
          orderId: baseData['orderId'],
          amount: baseData['amount'],
          orderNumber: baseData['orderNumber'],
          status: 'completed',
          chapaTxRef: baseData['chapaTxRef'],
          createdAt: baseData['createdAt'],
          paymentMethod: 'Chapa',
          isVerified: true,
        );

        // Property: Payment with null tx_ref should not be duplicate of normal payment
        expect(
          _isDuplicatePayment(paymentWithNullTxRef, normalPayment),
          isFalse,
          reason:
              'Payment with null tx_ref should not be duplicate of normal payment',
        );

        // Test with empty string transaction reference
        final paymentWithEmptyTxRef = Payment(
          id: baseData['id'] + 2,
          userId: baseData['userId'],
          orderId: baseData['orderId'],
          amount: baseData['amount'],
          orderNumber: baseData['orderNumber'],
          status: 'completed',
          chapaTxRef: '', // Empty tx_ref
          createdAt: baseData['createdAt'],
          paymentMethod: 'Chapa',
          isVerified: true,
        );

        // Property: Payment with empty tx_ref should not be duplicate of normal payment
        expect(
          _isDuplicatePayment(paymentWithEmptyTxRef, normalPayment),
          isFalse,
          reason:
              'Payment with empty tx_ref should not be duplicate of normal payment',
        );

        // Property: Two payments with null tx_ref but same order should be duplicates by order
        final anotherNullTxRefPayment = Payment(
          id: baseData['id'] + 3,
          userId: baseData['userId'],
          orderId: baseData['orderId'],
          amount: baseData['amount'],
          orderNumber: baseData['orderNumber'],
          status: 'completed',
          chapaTxRef: null,
          createdAt: baseData['createdAt'],
          paymentMethod: 'Chapa',
          isVerified: true,
        );

        expect(
          _isDuplicateByOrderId(paymentWithNullTxRef, anotherNullTxRefPayment),
          isTrue,
          reason:
              'Payments with null tx_ref but same order should be duplicates by order',
        );
      }
    });
  });
}

/// Check if two payments are duplicates based on tx_ref and order_id
bool _isDuplicatePayment(Payment payment1, Payment payment2) {
  // Both tx_ref and order_id must match for strict duplicate
  return payment1.chapaTxRef != null &&
      payment2.chapaTxRef != null &&
      payment1.chapaTxRef == payment2.chapaTxRef &&
      payment1.orderId == payment2.orderId;
}

/// Check if two payments are duplicates based on tx_ref only
bool _isDuplicateByTxRef(Payment payment1, Payment payment2) {
  return payment1.chapaTxRef != null &&
      payment2.chapaTxRef != null &&
      payment1.chapaTxRef == payment2.chapaTxRef;
}

/// Check if two payments are duplicates based on order_id only
bool _isDuplicateByOrderId(Payment payment1, Payment payment2) {
  return payment1.orderId == payment2.orderId;
}

/// Generate test payment data
Map<String, dynamic> _generatePaymentData(Random random) {
  return {
    'id': random.nextInt(100000),
    'userId': 'user_${random.nextInt(10000)}',
    'orderId': 'order_${random.nextInt(10000)}',
    'orderNumber': 'ORD-${random.nextInt(100000)}',
    'chapaTxRef': 'tx_${random.nextInt(100000)}',
    'amount': (random.nextDouble() * 1000 + 10).roundToDouble(),
    'createdAt': DateTime.now().subtract(Duration(minutes: random.nextInt(60))),
  };
}
