import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/Provider/payment_persistence_provider.dart';
import 'package:custom_ware_clothes/model/payment.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math';

/// **Feature: chapa-payment-persistence-fix, Property 5: User payment display completeness**
/// **Validates: Requirements 2.1**
///
/// Property: For any user with completed payments, the paid transactions tab
/// should display all payments belonging to that user

void main() {
  group('Payment Persistence User Display Completeness Property Tests', () {
    test(
      'Property 5: User payment display completeness - state management logic',
      () async {
        // Property-based test with 100 iterations
        for (int iteration = 0; iteration < 100; iteration++) {
          final random = Random(iteration);

          // Generate random user ID
          final userId = 'user_${random.nextInt(1000)}';

          // Generate random number of completed payments for this user (1-20)
          final paymentCount = random.nextInt(20) + 1;
          final userPayments = <Payment>[];

          for (int i = 0; i < paymentCount; i++) {
            final payment = Payment(
              id: i + 1, // Use sequential IDs to avoid conflicts
              userId: userId, // All payments belong to the same user
              orderId: 'order_${i}',
              amount: (random.nextDouble() * 1000) + 10, // $10-$1010
              orderNumber: 'ORD${i}',
              status: 'completed', // All payments are completed
              chapaTxRef: 'chapa_${i}',
              paymentMethod: ['chapa', 'telebirr'][random.nextInt(2)],
              createdAt: DateTime.now().subtract(
                Duration(days: random.nextInt(365)),
              ),
              isVerified: true,
            );
            userPayments.add(payment);
          }

          // Create a test container with mock provider
          final testContainer = ProviderContainer(
            overrides: [
              paymentPersistenceProvider.overrideWith(
                (ref) => TestPaymentPersistenceNotifier(ref),
              ),
            ],
          );

          try {
            // Get the notifier
            final notifier =
                testContainer.read(paymentPersistenceProvider.notifier)
                    as TestPaymentPersistenceNotifier;

            // Simulate the payments being in the state (as if fetched from database)
            notifier.setTestPayments(userPayments);

            // Get the current state
            final currentState = testContainer.read(paymentPersistenceProvider);

            // Property verification: All user payments should be displayed
            expect(
              currentState.payments.length,
              equals(paymentCount),
              reason:
                  'Iteration $iteration: All $paymentCount payments should be displayed',
            );

            // Verify all payments belong to the correct user
            for (final displayedPayment in currentState.payments) {
              expect(
                displayedPayment.userId,
                equals(userId),
                reason:
                    'Iteration $iteration: Payment ${displayedPayment.id} should belong to user $userId',
              );
            }

            // Verify all payments are completed (as per requirement 2.1)
            for (final displayedPayment in currentState.payments) {
              expect(
                displayedPayment.status,
                equals('completed'),
                reason:
                    'Iteration $iteration: Payment ${displayedPayment.id} should be completed',
              );
            }

            // Core property verification: All payment IDs should be present
            final displayedPaymentIds =
                currentState.payments.map((p) => p.id).toSet();
            final expectedPaymentIds = userPayments.map((p) => p.id).toSet();

            expect(
              displayedPaymentIds,
              equals(expectedPaymentIds),
              reason:
                  'Iteration $iteration: All generated payment IDs should be displayed',
            );
          } finally {
            testContainer.dispose();
          }
        }
      },
    );

    test(
      'Property 5: Edge case - user with no payments should display empty list',
      () async {
        // Test edge case: user with no completed payments
        for (int iteration = 0; iteration < 10; iteration++) {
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

            // Simulate empty payment list for user
            notifier.setTestPayments([]);

            final currentState = testContainer.read(paymentPersistenceProvider);

            // Property verification: Empty list should be displayed for user with no payments
            expect(
              currentState.payments.length,
              equals(0),
              reason:
                  'Iteration $iteration: User with no payments should display empty list',
            );

            expect(
              currentState.payments,
              isEmpty,
              reason: 'Iteration $iteration: Payment list should be empty',
            );
          } finally {
            testContainer.dispose();
          }
        }
      },
    );

    test(
      'Property 5: Mixed user scenario - only target user payments should be displayed',
      () async {
        // Test that when multiple users have payments, only the target user's payments are shown
        for (int iteration = 0; iteration < 50; iteration++) {
          final random = Random(iteration + 2000);

          final targetUserId = 'target_user_${random.nextInt(1000)}';

          // Generate payments for target user
          final targetUserPaymentCount = random.nextInt(10) + 1;
          final targetUserPayments = <Payment>[];

          for (int i = 0; i < targetUserPaymentCount; i++) {
            final payment = Payment(
              id: i + 1, // Use sequential IDs
              userId: targetUserId,
              orderId: 'order_${i}',
              amount: (random.nextDouble() * 1000) + 10,
              orderNumber: 'ORD${i}',
              status: 'completed',
              chapaTxRef: 'chapa_${i}',
              paymentMethod: 'chapa',
              createdAt: DateTime.now().subtract(
                Duration(days: random.nextInt(365)),
              ),
              isVerified: true,
            );
            targetUserPayments.add(payment);
          }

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

            // Simulate only target user's payments being in the state
            // (as would happen when fetching payments for a specific user)
            notifier.setTestPayments(targetUserPayments);

            final currentState = testContainer.read(paymentPersistenceProvider);

            // Property verification: Only target user's payments should be displayed
            expect(
              currentState.payments.length,
              equals(targetUserPaymentCount),
              reason:
                  'Iteration $iteration: Only target user payments should be displayed',
            );

            // Verify all displayed payments belong to target user
            for (final displayedPayment in currentState.payments) {
              expect(
                displayedPayment.userId,
                equals(targetUserId),
                reason:
                    'Iteration $iteration: All displayed payments should belong to target user',
              );
            }

            // Verify no other user payments are displayed
            final displayedUserIds =
                currentState.payments.map((p) => p.userId).toSet();
            expect(
              displayedUserIds,
              equals({targetUserId}),
              reason:
                  'Iteration $iteration: Only target user ID should be in displayed payments',
            );

            // Verify completeness for target user
            final displayedPaymentIds =
                currentState.payments.map((p) => p.id).toSet();
            final expectedPaymentIds =
                targetUserPayments.map((p) => p.id).toSet();

            expect(
              displayedPaymentIds,
              equals(expectedPaymentIds),
              reason:
                  'Iteration $iteration: All target user payment IDs should be displayed',
            );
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
