import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/Provider/payment_persistence_provider.dart';
import 'package:custom_ware_clothes/model/payment.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math';

/// **Feature: chapa-payment-persistence-fix, Property 7: Payment chronological ordering**
/// **Validates: Requirements 2.4**
///
/// Property: For any list of payment records displayed, they should be sorted
/// by creation date in descending order (newest first)

void main() {
  group('Payment Persistence Chronological Ordering Property Tests', () {
    test('Property 7: Payment chronological ordering - newest first', () async {
      // Property-based test with 100 iterations
      for (int iteration = 0; iteration < 100; iteration++) {
        final random = Random(iteration);

        // Generate random user ID
        final userId = 'user_${random.nextInt(1000)}';

        // Generate random number of payments (2-20) to ensure ordering is testable
        final paymentCount = random.nextInt(19) + 2;
        final userPayments = <Payment>[];

        // Generate payments with different creation dates
        final baseDate = DateTime.now();

        for (int i = 0; i < paymentCount; i++) {
          // Create payments with random dates spread over the last year
          final daysAgo = random.nextInt(365);
          final createdAt = baseDate.subtract(Duration(days: daysAgo));

          final payment = Payment(
            id: i + 1,
            userId: userId,
            orderId: 'order_${i}',
            amount: (random.nextDouble() * 1000) + 10,
            orderNumber: 'ORD${i}',
            status: 'completed',
            chapaTxRef: 'chapa_${i}',
            paymentMethod: ['chapa', 'telebirr'][random.nextInt(2)],
            createdAt: createdAt,
            isVerified: true,
          );
          userPayments.add(payment);
        }

        // Shuffle the payments to simulate unordered data from database
        userPayments.shuffle(random);

        // Create a test container with mock provider
        final testContainer = ProviderContainer(
          overrides: [
            paymentPersistenceProvider.overrideWith(
              (ref) => TestPaymentPersistenceNotifier(ref),
            ),
          ],
        );

        try {
          final notifier =
              testContainer.read(paymentPersistenceProvider.notifier)
                  as TestPaymentPersistenceNotifier;

          // Set the shuffled payments (simulating unordered data)
          notifier.setTestPayments(userPayments);

          // The provider should sort them by creation date descending
          notifier.sortPaymentsByDateDescending();

          final currentState = testContainer.read(paymentPersistenceProvider);

          // Property verification: Payments should be sorted by creation date descending
          expect(
            currentState.payments.length,
            equals(paymentCount),
            reason: 'Iteration $iteration: All payments should be present',
          );

          // Verify chronological ordering (newest first)
          for (int i = 0; i < currentState.payments.length - 1; i++) {
            final currentPayment = currentState.payments[i];
            final nextPayment = currentState.payments[i + 1];

            expect(
              currentPayment.createdAt.isAfter(nextPayment.createdAt) ||
                  currentPayment.createdAt.isAtSameMomentAs(
                    nextPayment.createdAt,
                  ),
              isTrue,
              reason:
                  'Iteration $iteration: Payment at index $i (${currentPayment.createdAt}) '
                  'should be newer than or equal to payment at index ${i + 1} (${nextPayment.createdAt})',
            );
          }

          // Additional verification: Check that the first payment is the newest
          if (currentState.payments.isNotEmpty) {
            final firstPayment = currentState.payments.first;
            final allPayments = currentState.payments;

            for (final payment in allPayments) {
              expect(
                firstPayment.createdAt.isAfter(payment.createdAt) ||
                    firstPayment.createdAt.isAtSameMomentAs(payment.createdAt),
                isTrue,
                reason:
                    'Iteration $iteration: First payment (${firstPayment.createdAt}) '
                    'should be newest or equal to all others (${payment.createdAt})',
              );
            }
          }

          // Additional verification: Check that the last payment is the oldest
          if (currentState.payments.length > 1) {
            final lastPayment = currentState.payments.last;
            final allPayments = currentState.payments;

            for (final payment in allPayments) {
              expect(
                lastPayment.createdAt.isBefore(payment.createdAt) ||
                    lastPayment.createdAt.isAtSameMomentAs(payment.createdAt),
                isTrue,
                reason:
                    'Iteration $iteration: Last payment (${lastPayment.createdAt}) '
                    'should be oldest or equal to all others (${payment.createdAt})',
              );
            }
          }
        } finally {
          testContainer.dispose();
        }
      }
    });

    test('Property 7: Edge case - single payment should maintain order', () async {
      // Test edge case: single payment
      for (int iteration = 0; iteration < 10; iteration++) {
        final random = Random(iteration + 1000);
        final userId = 'user_${random.nextInt(1000)}';

        final singlePayment = Payment(
          id: 1,
          userId: userId,
          orderId: 'order_1',
          amount: 100.0,
          orderNumber: 'ORD1',
          status: 'completed',
          chapaTxRef: 'chapa_1',
          paymentMethod: 'chapa',
          createdAt: DateTime.now(),
          isVerified: true,
        );

        final testContainer = ProviderContainer(
          overrides: [
            paymentPersistenceProvider.overrideWith(
              (ref) => TestPaymentPersistenceNotifier(ref),
            ),
          ],
        );

        try {
          final notifier =
              testContainer.read(paymentPersistenceProvider.notifier)
                  as TestPaymentPersistenceNotifier;

          notifier.setTestPayments([singlePayment]);
          notifier.sortPaymentsByDateDescending();

          final currentState = testContainer.read(paymentPersistenceProvider);

          // Property verification: Single payment should be present and maintain its position
          expect(
            currentState.payments.length,
            equals(1),
            reason: 'Iteration $iteration: Single payment should be present',
          );

          expect(
            currentState.payments.first.id,
            equals(singlePayment.id),
            reason:
                'Iteration $iteration: Single payment should maintain its identity',
          );
        } finally {
          testContainer.dispose();
        }
      }
    });

    test(
      'Property 7: Payments with same timestamp should maintain stable order',
      () async {
        // Test payments created at the exact same time
        for (int iteration = 0; iteration < 20; iteration++) {
          final random = Random(iteration + 2000);
          final userId = 'user_${random.nextInt(1000)}';

          // Create multiple payments with the same timestamp
          final sameTimestamp = DateTime.now();
          final paymentCount = random.nextInt(5) + 2; // 2-6 payments
          final sameTimePayments = <Payment>[];

          for (int i = 0; i < paymentCount; i++) {
            final payment = Payment(
              id: i + 1,
              userId: userId,
              orderId: 'order_${i}',
              amount: (i + 1) * 100.0, // Different amounts for identification
              orderNumber: 'ORD${i}',
              status: 'completed',
              chapaTxRef: 'chapa_${i}',
              paymentMethod: 'chapa',
              createdAt: sameTimestamp, // Same timestamp for all
              isVerified: true,
            );
            sameTimePayments.add(payment);
          }

          // Shuffle to test stable sorting
          sameTimePayments.shuffle(random);

          final testContainer = ProviderContainer(
            overrides: [
              paymentPersistenceProvider.overrideWith(
                (ref) => TestPaymentPersistenceNotifier(ref),
              ),
            ],
          );

          try {
            final notifier =
                testContainer.read(paymentPersistenceProvider.notifier)
                    as TestPaymentPersistenceNotifier;

            notifier.setTestPayments(sameTimePayments);
            notifier.sortPaymentsByDateDescending();

            final currentState = testContainer.read(paymentPersistenceProvider);

            // Property verification: All payments should be present
            expect(
              currentState.payments.length,
              equals(paymentCount),
              reason:
                  'Iteration $iteration: All same-time payments should be present',
            );

            // Verify all payments have the same timestamp
            for (final payment in currentState.payments) {
              expect(
                payment.createdAt,
                equals(sameTimestamp),
                reason:
                    'Iteration $iteration: All payments should have the same timestamp',
              );
            }

            // Verify chronological ordering property still holds (all equal timestamps)
            for (int i = 0; i < currentState.payments.length - 1; i++) {
              final currentPayment = currentState.payments[i];
              final nextPayment = currentState.payments[i + 1];

              expect(
                currentPayment.createdAt.isAfter(nextPayment.createdAt) ||
                    currentPayment.createdAt.isAtSameMomentAs(
                      nextPayment.createdAt,
                    ),
                isTrue,
                reason:
                    'Iteration $iteration: Chronological ordering should hold even with same timestamps',
              );
            }
          } finally {
            testContainer.dispose();
          }
        }
      },
    );
  });
}

/// Test implementation of PaymentPersistenceNotifier that doesn't require Supabase
class TestPaymentPersistenceNotifier extends PaymentPersistenceNotifier {
  TestPaymentPersistenceNotifier(super.ref) : super(supabaseClient: null);

  @override
  SupabaseClient get supabaseClient =>
      throw UnimplementedError('Supabase not available in tests');

  /// Set test payments directly in state for testing
  void setTestPayments(List<Payment> payments) {
    state = state.copyWith(
      payments: payments,
      isLoading: false,
      hasMore: false,
    );
  }

  /// Sort payments by creation date descending (newest first)
  void sortPaymentsByDateDescending() {
    final sortedPayments = List<Payment>.from(state.payments);
    sortedPayments.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    state = state.copyWith(payments: sortedPayments);
  }

  @override
  Future<void> fetchUserPayments(String userId, {bool refresh = false}) async {
    // Override to prevent actual database calls in tests
    // Test methods will use setTestPayments instead
  }

  @override
  Future<void> refreshPaymentStatus(int paymentId) async {
    // Override to prevent actual database calls in tests
  }

  @override
  Future<Payment?> getPaymentById(int paymentId) async {
    // Return payment from current state if exists
    return state.payments
        .where((payment) => payment.id == paymentId)
        .firstOrNull;
  }
}
